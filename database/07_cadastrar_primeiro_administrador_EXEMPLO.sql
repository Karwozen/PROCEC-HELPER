/*=============================================================================
  CENTRAL DE AJUDA COPI
  Arquivo 07 - Cadastrar o primeiro administrador da aplicacao

  Banco esperado : Suporte
  Login Windows  : DOMINIO\usuario

  Este script e idempotente: pode ser executado novamente sem duplicar o
  usuario. Ele NAO cria login no SQL Server e NAO altera a conta do Windows.
=============================================================================*/

USE [Suporte];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

DECLARE @Nome NVARCHAR(150) = N'Nome do administrador';
DECLARE @Email NVARCHAR(254) = NULL; -- Pode ser preenchido futuramente.
DECLARE @LoginInstitucional NVARCHAR(150) = N'DOMINIO\usuario';
DECLARE @UsuarioAdminId INT;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'portal.UsuariosAdmin', N'U') IS NULL
        THROW 50001, N'A tabela portal.UsuariosAdmin nao foi encontrada.', 1;

    SELECT @UsuarioAdminId = UsuarioAdminId
    FROM portal.UsuariosAdmin WITH (UPDLOCK, HOLDLOCK)
    WHERE LoginInstitucional = @LoginInstitucional;

    IF @UsuarioAdminId IS NULL
    BEGIN
        INSERT INTO portal.UsuariosAdmin
        (
            Nome,
            Email,
            LoginInstitucional,
            TipoAutenticacao,
            SenhaHash,
            Perfil,
            Ativo
        )
        VALUES
        (
            @Nome,
            @Email,
            @LoginInstitucional,
            'WINDOWS',
            NULL,
            'ADMINISTRADOR',
            1
        );

        SET @UsuarioAdminId = CONVERT(INT, SCOPE_IDENTITY());
    END
    ELSE
    BEGIN
        UPDATE portal.UsuariosAdmin
        SET
            Nome = @Nome,
            Email = COALESCE(@Email, Email),
            TipoAutenticacao = 'WINDOWS',
            SenhaHash = NULL,
            Perfil = 'ADMINISTRADOR',
            Ativo = 1,
            AtualizadoEm = SYSUTCDATETIME()
        WHERE UsuarioAdminId = @UsuarioAdminId;
    END;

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
        N'CONFIGURAR_ADMINISTRADOR',
        N'USUARIO_ADMIN',
        CONVERT(NVARCHAR(100), @UsuarioAdminId),
        N'Login institucional habilitado com perfil ADMINISTRADOR.'
    );

    COMMIT TRANSACTION;

    SELECT
        UsuarioAdminId,
        Nome,
        Email,
        LoginInstitucional,
        TipoAutenticacao,
        Perfil,
        Ativo,
        UltimoAcessoEm,
        CriadoEm,
        AtualizadoEm
    FROM portal.UsuariosAdmin
    WHERE UsuarioAdminId = @UsuarioAdminId;

    IF NOT EXISTS
    (
        SELECT 1
        FROM portal.UsuariosAdmin
        WHERE UsuarioAdminId = @UsuarioAdminId
          AND LoginInstitucional = N'DOMINIO\usuario'
          AND TipoAutenticacao = 'WINDOWS'
          AND Perfil = 'ADMINISTRADOR'
          AND Ativo = 1
          AND SenhaHash IS NULL
    )
        THROW 50001, N'O cadastro administrativo nao foi validado.', 1;

    SELECT
        N'ADMINISTRADOR CADASTRADO E VALIDADO' AS ResultadoFinal,
        N'O login utiliza a identidade institucional do Windows; nenhuma senha foi gravada.' AS Observacao;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS NumeroErro,
        ERROR_LINE() AS LinhaErro,
        ERROR_MESSAGE() AS MensagemErro;

    THROW;
END CATCH;
GO
