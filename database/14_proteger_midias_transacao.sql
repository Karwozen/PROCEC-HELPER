/* Migração 14 — bloqueio transacional de mídias. SQL Server 2014/compatibilidade 120.
   Aplicar somente após conferir as definições instaladas. Executar o arquivo inteiro.
   Altera três procedures de forma atômica e idempotente, sem modificar os artigos na instalação.
   Mantém assinaturas, permissões, auditoria e versões. Validar depois com o script 15. */
USE [Suporte];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

IF DB_NAME() <> N'Suporte'
    THROW 50000, N'Banco incorreto. A migracao requer Suporte.', 1;

IF OBJECT_ID(N'portal.sp_Admin_SalvarMidiaUrl', N'P') IS NULL
   OR OBJECT_ID(N'portal.sp_Admin_DesativarMidia', N'P') IS NULL
   OR OBJECT_ID(N'portal.sp_Admin_SalvarImagemBanco', N'P') IS NULL
   OR OBJECT_ID(N'portal.sp_Admin_ObterEstadoEdicao', N'P') IS NULL
    THROW 50000, N'As procedures esperadas nao foram encontradas. Interrompa e confira as etapas anteriores.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC(N'ALTER PROCEDURE portal.sp_Admin_SalvarMidiaUrl
    @MidiaId INT = NULL,
    @ArtigoId INT,
    @Tipo VARCHAR(20),
    @Url NVARCHAR(2048),
    @TextoAlternativo NVARCHAR(500) = NULL,
    @Legenda NVARCHAR(1000) = NULL,
    @DuracaoSegundos INT = NULL,
    @Ordem INT = 1,
    @UsuarioAdminId INT,
    @VersaoLinha VARBINARY(8) = NULL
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
          AND Perfil IN (''EDITOR'', ''PUBLICADOR'', ''ADMINISTRADOR'')
    )
        THROW 50001, N''Usuario sem permissao para editar midias.'', 1;

    IF @Tipo NOT IN (''IMAGEM'', ''VIDEO'', ''ARQUIVO'')
        THROW 50001, N''Tipo de midia invalido.'', 1;

    IF @Url NOT LIKE N''https://%''
        THROW 50001, N''A URL da midia deve utilizar HTTPS.'', 1;

    IF @Ordem <= 0 OR (@DuracaoSegundos IS NOT NULL AND @DuracaoSegundos < 0)
        THROW 50001, N''Ordem ou duracao invalida.'', 1;

    IF NOT EXISTS (SELECT 1 FROM portal.Artigos WHERE ArtigoId = @ArtigoId)
        THROW 50001, N''Artigo nao encontrado.'', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- MIDIAS_RASCUNHO_TRANSACAO_V14
        -- O bloqueio dura até COMMIT/ROLLBACK e serializa com a mudança de status.
        DECLARE @StatusEdicao VARCHAR(20);
        SELECT @StatusEdicao = Status
        FROM portal.Artigos WITH (UPDLOCK, HOLDLOCK)
        WHERE ArtigoId = @ArtigoId;

        IF @StatusEdicao IS NULL
            THROW 50001, N''Artigo nao encontrado.'', 1;

        IF @StatusEdicao <> ''RASCUNHO''
            THROW 50002, N''Somente artigos em RASCUNHO podem ter midias alteradas. Devolva o artigo para rascunho.'', 1;

        IF @MidiaId IS NULL
        BEGIN
            INSERT INTO portal.Midias
            (
                ArtigoId,
                Tipo,
                Origem,
                Url,
                TextoAlternativo,
                Legenda,
                DuracaoSegundos,
                Ordem,
                CriadaPorId
            )
            VALUES
            (
                @ArtigoId,
                @Tipo,
                ''URL'',
                @Url,
                @TextoAlternativo,
                @Legenda,
                @DuracaoSegundos,
                @Ordem,
                @UsuarioAdminId
            );

            SET @MidiaId = CONVERT(INT, SCOPE_IDENTITY());
        END;
        ELSE
        BEGIN
            IF @VersaoLinha IS NULL
                THROW 50001, N''A versao da midia e obrigatoria para edicao.'', 1;

            UPDATE portal.Midias
            SET
                Tipo = @Tipo,
                Origem = ''URL'',
                Conteudo = NULL,
                Url = @Url,
                TextoAlternativo = @TextoAlternativo,
                Legenda = @Legenda,
                DuracaoSegundos = @DuracaoSegundos,
                Ordem = @Ordem,
                Ativa = 1,
                AtualizadaEm = SYSUTCDATETIME()
            WHERE MidiaId = @MidiaId
              AND ArtigoId = @ArtigoId
              AND VersaoLinha = @VersaoLinha;

            IF @@ROWCOUNT = 0
                THROW 50001, N''A midia nao existe ou foi alterada por outra pessoa.'', 1;
        END;

        EXEC portal.sp_Interno_RegistrarVersaoArtigo
            @ArtigoId = @ArtigoId,
            @Motivo = N''Atualizacao de midia por URL.'',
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
            N''SALVAR_MIDIA'',
            N''MIDIA'',
            CONVERT(NVARCHAR(100), @MidiaId),
            N''ArtigoId='' + CONVERT(NVARCHAR(20), @ArtigoId)
            + N''; Tipo='' + @Tipo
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
END;');
    EXEC(N'ALTER PROCEDURE portal.sp_Admin_DesativarMidia
    @MidiaId INT,
    @UsuarioAdminId INT,
    @VersaoLinha VARBINARY(8)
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
          AND Perfil IN (''EDITOR'', ''PUBLICADOR'', ''ADMINISTRADOR'')
    )
        THROW 50001, N''Usuario sem permissao para desativar midias.'', 1;

    DECLARE @ArtigoId INT;

    SELECT @ArtigoId = ArtigoId
    FROM portal.Midias
    WHERE MidiaId = @MidiaId;

    IF @ArtigoId IS NULL
        THROW 50001, N''Midia de artigo nao encontrada.'', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- MIDIAS_RASCUNHO_TRANSACAO_V14
        -- O bloqueio dura até COMMIT/ROLLBACK e serializa com a mudança de status.
        DECLARE @StatusEdicao VARCHAR(20);
        SELECT @StatusEdicao = Status
        FROM portal.Artigos WITH (UPDLOCK, HOLDLOCK)
        WHERE ArtigoId = @ArtigoId;

        IF @StatusEdicao IS NULL
            THROW 50001, N''Artigo nao encontrado.'', 1;

        IF @StatusEdicao <> ''RASCUNHO''
            THROW 50002, N''Somente artigos em RASCUNHO podem ter midias alteradas. Devolva o artigo para rascunho.'', 1;

        UPDATE portal.Midias
        SET
            Ativa = 0,
            AtualizadaEm = SYSUTCDATETIME()
        WHERE MidiaId = @MidiaId
          AND VersaoLinha = @VersaoLinha;

        IF @@ROWCOUNT = 0
            THROW 50001, N''A midia foi alterada por outra pessoa.'', 1;

        EXEC portal.sp_Interno_RegistrarVersaoArtigo
            @ArtigoId = @ArtigoId,
            @Motivo = N''Desativacao de midia.'',
            @UsuarioAdminId = @UsuarioAdminId;

        INSERT INTO portal.Auditoria
        (
            UsuarioAdminId,
            Acao,
            Entidade,
            RegistroId
        )
        VALUES
        (
            @UsuarioAdminId,
            N''DESATIVAR'',
            N''MIDIA'',
            CONVERT(NVARCHAR(100), @MidiaId)
        );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;');
    EXEC(N'ALTER PROCEDURE portal.sp_Admin_SalvarImagemBanco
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
          AND Perfil IN (''EDITOR'', ''PUBLICADOR'', ''ADMINISTRADOR'')
    )
        THROW 50001, N''Usuario sem permissao para incluir imagens.'', 1;

    IF NOT EXISTS (SELECT 1 FROM portal.Artigos WHERE ArtigoId = @ArtigoId)
        THROW 50001, N''Artigo nao encontrado.'', 1;

    IF NULLIF(LTRIM(RTRIM(@NomeOriginal)), N'''') IS NULL OR LEN(@NomeOriginal) > 260
        THROW 50001, N''Nome original da imagem invalido.'', 1;

    IF @MimeType NOT IN (N''image/jpeg'', N''image/png'', N''image/webp'')
        THROW 50001, N''Formato de imagem nao permitido.'', 1;

    IF @Conteudo IS NULL OR @TamanhoBytes <= 0
       OR @TamanhoBytes > 5242880
       OR DATALENGTH(@Conteudo) <> @TamanhoBytes
        THROW 50001, N''A imagem deve possuir no maximo 5 MB.'', 1;

    IF NULLIF(LTRIM(RTRIM(@TextoAlternativo)), N'''') IS NULL
       OR LEN(@TextoAlternativo) > 500
        THROW 50001, N''O texto alternativo e obrigatorio e deve ter no maximo 500 caracteres.'', 1;

    IF @Legenda IS NOT NULL AND LEN(@Legenda) > 1000
        THROW 50001, N''A legenda deve ter no maximo 1000 caracteres.'', 1;

    IF @Ordem <= 0
        THROW 50001, N''Ordem invalida.'', 1;

    DECLARE @MidiaId INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- MIDIAS_RASCUNHO_TRANSACAO_V14
        -- O bloqueio dura até COMMIT/ROLLBACK e serializa com a mudança de status.
        DECLARE @StatusEdicao VARCHAR(20);
        SELECT @StatusEdicao = Status
        FROM portal.Artigos WITH (UPDLOCK, HOLDLOCK)
        WHERE ArtigoId = @ArtigoId;

        IF @StatusEdicao IS NULL
            THROW 50001, N''Artigo nao encontrado.'', 1;

        IF @StatusEdicao <> ''RASCUNHO''
            THROW 50002, N''Somente artigos em RASCUNHO podem ter midias alteradas. Devolva o artigo para rascunho.'', 1;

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
            ''IMAGEM'',
            ''BANCO'',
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
            @Motivo = N''Inclusao de imagem no SQL Server.'',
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
            N''INCLUIR_IMAGEM'',
            N''MIDIA'',
            CONVERT(NVARCHAR(100), @MidiaId),
            N''ArtigoId='' + CONVERT(NVARCHAR(20), @ArtigoId)
            + N''; Nome='' + @NomeOriginal
            + N''; Bytes='' + CONVERT(NVARCHAR(30), @TamanhoBytes)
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
END;');
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT N'PROTECAO TRANSACIONAL DE MIDIAS INSTALADA' AS ResultadoFinal,
       COUNT(*) AS TotalArtigos
FROM portal.Artigos;
GO