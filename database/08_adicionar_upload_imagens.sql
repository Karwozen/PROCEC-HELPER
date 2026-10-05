/*
    Central de Ajuda COPI - versao de banco 4
    Adiciona upload de imagens no SQL Server e leitura segura do conteudo.

    Compativel com SQL Server 2014 / Express.
    Execute no banco Suporte com o arquivo inteiro selecionado.
*/

USE [Suporte];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID(N'portal.Midias', N'U') IS NULL
   OR OBJECT_ID(N'portal.Artigos', N'U') IS NULL
   OR OBJECT_ID(N'portal.UsuariosAdmin', N'U') IS NULL
BEGIN
    THROW 50001, N'A estrutura portal nao foi localizada. Execute e valide as etapas anteriores.', 1;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_SalvarImagemBanco', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_SalvarImagemBanco AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_SalvarImagemBanco
    @ArtigoId INT,
    @NomeOriginal NVARCHAR(260),
    @MimeType NVARCHAR(100),
    @Conteudo VARBINARY(MAX),
    @TamanhoBytes BIGINT,
    @TextoAlternativo NVARCHAR(500),
    @Legenda NVARCHAR(1000) = NULL,
    @Ordem INT = 1,
    @UsuarioAdminId INT
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM portal.UsuariosAdmin
        WHERE UsuarioAdminId = @UsuarioAdminId
          AND Ativo = 1
          AND Perfil IN ('EDITOR', 'PUBLICADOR', 'ADMINISTRADOR')
    )
        THROW 50001, N'Usuario sem permissao para incluir imagens.', 1;

    IF NOT EXISTS (SELECT 1 FROM portal.Artigos WHERE ArtigoId = @ArtigoId)
        THROW 50001, N'Artigo nao encontrado.', 1;

    IF NULLIF(LTRIM(RTRIM(@NomeOriginal)), N'') IS NULL OR LEN(@NomeOriginal) > 260
        THROW 50001, N'Nome original da imagem invalido.', 1;

    IF @MimeType NOT IN (N'image/jpeg', N'image/png', N'image/webp')
        THROW 50001, N'Formato de imagem nao permitido.', 1;

    IF @Conteudo IS NULL OR @TamanhoBytes <= 0
       OR @TamanhoBytes > 5242880
       OR DATALENGTH(@Conteudo) <> @TamanhoBytes
        THROW 50001, N'A imagem deve possuir no maximo 5 MB.', 1;

    IF NULLIF(LTRIM(RTRIM(@TextoAlternativo)), N'') IS NULL
       OR LEN(@TextoAlternativo) > 500
        THROW 50001, N'O texto alternativo e obrigatorio e deve ter no maximo 500 caracteres.', 1;

    IF @Legenda IS NOT NULL AND LEN(@Legenda) > 1000
        THROW 50001, N'A legenda deve ter no maximo 1000 caracteres.', 1;

    IF @Ordem <= 0
        THROW 50001, N'Ordem invalida.', 1;

    DECLARE @MidiaId INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO portal.Midias
        (
            ArtigoId,
            Tipo,
            Origem,
            NomeOriginal,
            MimeType,
            Conteudo,
            TamanhoBytes,
            TextoAlternativo,
            Legenda,
            Ordem,
            CriadaPorId
        )
        VALUES
        (
            @ArtigoId,
            'IMAGEM',
            'BANCO',
            @NomeOriginal,
            @MimeType,
            @Conteudo,
            @TamanhoBytes,
            @TextoAlternativo,
            @Legenda,
            @Ordem,
            @UsuarioAdminId
        );

        SET @MidiaId = CONVERT(INT, SCOPE_IDENTITY());

        EXEC portal.sp_Interno_RegistrarVersaoArtigo
            @ArtigoId = @ArtigoId,
            @Motivo = N'Inclusao de imagem no SQL Server.',
            @UsuarioAdminId = @UsuarioAdminId;

        INSERT INTO portal.Auditoria
        (
            UsuarioAdminId,
            Acao,
            Entidade,
            RegistroId,
            DadosNovos
        )
        VALUES
        (
            @UsuarioAdminId,
            N'INCLUIR_IMAGEM',
            N'MIDIA',
            CONVERT(NVARCHAR(100), @MidiaId),
            N'ArtigoId=' + CONVERT(NVARCHAR(20), @ArtigoId)
            + N'; Nome=' + @NomeOriginal
            + N'; Bytes=' + CONVERT(NVARCHAR(30), @TamanhoBytes)
        );

        COMMIT TRANSACTION;

        SELECT
            MidiaId,
            ArtigoId,
            Tipo,
            Url,
            Ativa,
            VersaoLinha
        FROM portal.Midias
        WHERE MidiaId = @MidiaId;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

IF OBJECT_ID(N'portal.sp_Publico_ObterConteudoMidia', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Publico_ObterConteudoMidia AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Publico_ObterConteudoMidia
    @MidiaId INT
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        m.NomeOriginal,
        m.MimeType,
        m.Conteudo,
        m.TamanhoBytes,
        m.AtualizadaEm,
        m.VersaoLinha
    FROM portal.Midias AS m
    LEFT JOIN portal.ArtigoSecoes AS secao ON secao.SecaoId = m.SecaoId
    LEFT JOIN portal.ArtigoPassos AS passo ON passo.PassoId = m.PassoId
    INNER JOIN portal.Artigos AS artigo
        ON artigo.ArtigoId = COALESCE(m.ArtigoId, secao.ArtigoId, passo.ArtigoId)
    WHERE m.MidiaId = @MidiaId
      AND m.Tipo = 'IMAGEM'
      AND m.Origem = 'BANCO'
      AND m.Ativa = 1
      AND artigo.Status = 'PUBLICADO';
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_ObterConteudoMidia', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_ObterConteudoMidia AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_ObterConteudoMidia
    @MidiaId INT
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        NomeOriginal,
        MimeType,
        Conteudo,
        TamanhoBytes,
        AtualizadaEm,
        VersaoLinha
    FROM portal.Midias
    WHERE MidiaId = @MidiaId
      AND Tipo = 'IMAGEM'
      AND Origem = 'BANCO'
      AND Ativa = 1;
END;
GO

IF DATABASE_PRINCIPAL_ID(N'portal_publico_execucao') IS NOT NULL
    GRANT EXECUTE ON OBJECT::portal.sp_Publico_ObterConteudoMidia TO portal_publico_execucao;
GO

IF DATABASE_PRINCIPAL_ID(N'portal_admin_execucao') IS NOT NULL
BEGIN
    GRANT EXECUTE ON OBJECT::portal.sp_Publico_ObterConteudoMidia TO portal_admin_execucao;
    GRANT EXECUTE ON OBJECT::portal.sp_Admin_ObterConteudoMidia TO portal_admin_execucao;
    GRANT EXECUTE ON OBJECT::portal.sp_Admin_SalvarImagemBanco TO portal_admin_execucao;
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM portal.VersoesBanco
    WHERE NumeroVersao = 4
)
BEGIN
    INSERT INTO portal.VersoesBanco (NumeroVersao, Descricao)
    VALUES (4, N'Upload e leitura segura de imagens armazenadas no SQL Server.');
END;
GO

PRINT N'UPLOAD DE IMAGENS CONFIGURADO COM SUCESSO.';
GO

SELECT
    NumeroVersao,
    Descricao,
    AplicadaEm
FROM portal.VersoesBanco
ORDER BY NumeroVersao;
GO
