/*
  Central de Ajuda COPI
  Migração 10 - fluxo editorial com o estado EM_REVISAO

  Executar no banco Suporte depois dos scripts 01 a 09.
  O script e idempotente e preserva todos os artigos existentes.
*/

USE [Suporte];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

IF SCHEMA_ID(N'portal') IS NULL OR OBJECT_ID(N'portal.Artigos', N'U') IS NULL
    THROW 50000, N'A estrutura portal.Artigos nao foi encontrada. Execute primeiro os scripts 01 a 09.', 1;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS
    (
        SELECT 1
        FROM sys.check_constraints
        WHERE parent_object_id = OBJECT_ID(N'portal.Artigos')
          AND name = N'CK_Artigos_Status'
    )
    BEGIN
        ALTER TABLE portal.Artigos DROP CONSTRAINT CK_Artigos_Status;
    END;

    ALTER TABLE portal.Artigos WITH CHECK ADD CONSTRAINT CK_Artigos_Status
        CHECK (Status IN ('RASCUNHO', 'EM_REVISAO', 'PUBLICADO', 'ARQUIVADO'));

    ALTER TABLE portal.Artigos CHECK CONSTRAINT CK_Artigos_Status;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

IF OBJECT_ID(N'portal.sp_Admin_ListarArtigos', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_ListarArtigos AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_ListarArtigos
    @Status VARCHAR(20) = NULL,
    @SistemaId INT = NULL,
    @CategoriaId INT = NULL,
    @Busca NVARCHAR(400) = NULL,
    @Pagina INT = 1,
    @TamanhoPagina INT = 30
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    IF @Pagina < 1 SET @Pagina = 1;
    IF @TamanhoPagina < 1 SET @TamanhoPagina = 30;
    IF @TamanhoPagina > 100 SET @TamanhoPagina = 100;

    SET @Status = NULLIF(LTRIM(RTRIM(@Status)), '');
    SET @Busca = NULLIF(LTRIM(RTRIM(@Busca)), N'');

    IF @Status IS NOT NULL
       AND @Status NOT IN ('RASCUNHO', 'EM_REVISAO', 'PUBLICADO', 'ARQUIVADO')
        THROW 50001, N'Status invalido.', 1;

    SELECT
        a.ArtigoId,
        a.Titulo,
        a.Slug,
        a.Resumo,
        a.Status,
        a.Destaque,
        a.OrdemExibicao,
        a.NumeroVersaoAtual,
        a.CriadoEm,
        a.AtualizadoEm,
        a.PublicadoEm,
        a.ArquivadoEm,
        a.VersaoLinha,
        s.SistemaId,
        s.Nome AS SistemaNome,
        s.Sigla AS SistemaSigla,
        c.CategoriaId,
        c.Nome AS CategoriaNome,
        c.Slug AS CategoriaSlug,
        COUNT(*) OVER() AS TotalRegistros
    FROM portal.Artigos AS a
    INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
    INNER JOIN portal.Categorias AS c ON c.CategoriaId = a.CategoriaId
    WHERE (@Status IS NULL OR a.Status = @Status)
      AND (@SistemaId IS NULL OR a.SistemaId = @SistemaId)
      AND (@CategoriaId IS NULL OR a.CategoriaId = @CategoriaId)
      AND
      (
          @Busca IS NULL
          OR a.Titulo LIKE N'%' + @Busca + N'%'
          OR a.Resumo LIKE N'%' + @Busca + N'%'
          OR a.PalavrasChave LIKE N'%' + @Busca + N'%'
      )
    ORDER BY a.AtualizadoEm DESC, a.ArtigoId DESC
    OFFSET (@Pagina - 1) * @TamanhoPagina ROWS
    FETCH NEXT @TamanhoPagina ROWS ONLY;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_AlterarStatusArtigo', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_AlterarStatusArtigo AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_AlterarStatusArtigo
    @ArtigoId INT,
    @StatusDestino VARCHAR(20),
    @UsuarioAdminId INT,
    @VersaoLinha VARBINARY(8)
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @StatusDestino NOT IN ('RASCUNHO', 'EM_REVISAO', 'PUBLICADO', 'ARQUIVADO')
        THROW 50001, N'Status de destino invalido.', 1;

    DECLARE @Perfil VARCHAR(20);
    DECLARE @StatusAtual VARCHAR(20);

    SELECT @Perfil = Perfil
    FROM portal.UsuariosAdmin
    WHERE UsuarioAdminId = @UsuarioAdminId
      AND Ativo = 1;

    IF @Perfil IS NULL
        THROW 50001, N'Usuario administrativo inativo ou inexistente.', 1;

    IF @Perfil = 'EDITOR' AND @StatusDestino NOT IN ('RASCUNHO', 'EM_REVISAO')
        THROW 50001, N'O perfil EDITOR pode salvar rascunhos e enviar artigos para revisao.', 1;

    IF @Perfil NOT IN ('EDITOR', 'PUBLICADOR', 'ADMINISTRADOR')
        THROW 50001, N'Usuario sem permissao para alterar o status.', 1;

    SELECT @StatusAtual = Status
    FROM portal.Artigos
    WHERE ArtigoId = @ArtigoId;

    IF @StatusAtual IS NULL
        THROW 50001, N'Artigo nao encontrado.', 1;

    IF @StatusDestino = 'PUBLICADO' AND @StatusAtual <> 'EM_REVISAO'
        THROW 50001, N'O artigo precisa estar EM_REVISAO antes de ser publicado.', 1;

    IF @StatusDestino IN ('EM_REVISAO', 'PUBLICADO')
       AND NOT EXISTS
       (
           SELECT 1
           FROM portal.ArtigoPassos
           WHERE ArtigoId = @ArtigoId
             AND Ativo = 1
       )
        THROW 50001, N'Nao e possivel revisar ou publicar um artigo sem passos ativos.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE portal.Artigos
        SET
            Status = @StatusDestino,
            PublicadoEm = CASE
                WHEN @StatusDestino = 'PUBLICADO' THEN COALESCE(PublicadoEm, SYSUTCDATETIME())
                ELSE PublicadoEm
            END,
            PublicadoPorId = CASE
                WHEN @StatusDestino = 'PUBLICADO' THEN @UsuarioAdminId
                ELSE PublicadoPorId
            END,
            ArquivadoEm = CASE
                WHEN @StatusDestino = 'ARQUIVADO' THEN SYSUTCDATETIME()
                ELSE NULL
            END,
            AtualizadoPorId = @UsuarioAdminId,
            AtualizadoEm = SYSUTCDATETIME()
        WHERE ArtigoId = @ArtigoId
          AND VersaoLinha = @VersaoLinha;

        IF @@ROWCOUNT = 0
            THROW 50001, N'O artigo foi alterado por outra pessoa. Recarregue antes de continuar.', 1;

        DECLARE @Motivo NVARCHAR(500) =
            N'Alteracao de status de ' + @StatusAtual + N' para ' + @StatusDestino + N'.';

        EXEC portal.sp_Interno_RegistrarVersaoArtigo
            @ArtigoId = @ArtigoId,
            @Motivo = @Motivo,
            @UsuarioAdminId = @UsuarioAdminId;

        INSERT INTO portal.Auditoria
        (
            UsuarioAdminId,
            Acao,
            Entidade,
            RegistroId,
            DadosAnteriores,
            DadosNovos
        )
        VALUES
        (
            @UsuarioAdminId,
            N'ALTERAR_STATUS',
            N'ARTIGO',
            CONVERT(NVARCHAR(100), @ArtigoId),
            N'Status=' + @StatusAtual,
            N'Status=' + @StatusDestino
        );

        COMMIT TRANSACTION;

        SELECT
            ArtigoId,
            Status,
            PublicadoEm,
            ArquivadoEm,
            NumeroVersaoAtual,
            VersaoLinha
        FROM portal.Artigos
        WHERE ArtigoId = @ArtigoId;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

PRINT N'Fluxo editorial atualizado com sucesso.';
GO
