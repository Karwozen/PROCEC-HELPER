USE [Suporte];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
GO

IF COL_LENGTH(N'portal.Feedbacks', N'NavegadorHash') IS NULL
    ALTER TABLE portal.Feedbacks ADD NavegadorHash BINARY(32) NULL;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'portal.Feedbacks') AND name = N'UX_Feedbacks_Artigo_Navegador'
)
    CREATE UNIQUE NONCLUSTERED INDEX UX_Feedbacks_Artigo_Navegador
        ON portal.Feedbacks (ArtigoId, NavegadorHash)
        WHERE NavegadorHash IS NOT NULL;
GO

ALTER PROCEDURE portal.sp_Publico_RegistrarFeedback
    @Slug NVARCHAR(220),
    @Resolvido BIT,
    @NavegadorHash BINARY(32),
    @Origem NVARCHAR(50) = N'PORTAL',
    @Dispositivo NVARCHAR(30) = NULL
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    IF @NavegadorHash IS NULL
        THROW 50001, N'Identificador do navegador obrigatorio.', 1;

    IF @Dispositivo IS NOT NULL
       AND @Dispositivo NOT IN (N'DESKTOP', N'MOBILE', N'TABLET', N'OUTRO')
        THROW 50001, N'Dispositivo invalido.', 1;

    DECLARE @ArtigoId INT;
    SELECT @ArtigoId = ArtigoId FROM portal.Artigos WHERE Slug = @Slug AND Status = 'PUBLICADO';
    IF @ArtigoId IS NULL RETURN;

    INSERT INTO portal.Feedbacks (ArtigoId, Resolvido, Origem, Dispositivo, NavegadorHash)
    SELECT @ArtigoId, @Resolvido, LEFT(NULLIF(LTRIM(RTRIM(@Origem)), N''), 50), @Dispositivo, @NavegadorHash
    WHERE NOT EXISTS (
        SELECT 1 FROM portal.Feedbacks WITH (UPDLOCK, HOLDLOCK)
        WHERE ArtigoId = @ArtigoId AND NavegadorHash = @NavegadorHash
    );

    DECLARE @Criado BIT = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;
    SELECT FeedbackId, Resolvido, @Criado AS Criado
    FROM portal.Feedbacks
    WHERE ArtigoId = @ArtigoId AND NavegadorHash = @NavegadorHash;
END;
GO

IF OBJECT_ID(N'portal.sp_Publico_ConsultarFeedback', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Publico_ConsultarFeedback AS RETURN;');
GO

ALTER PROCEDURE portal.sp_Publico_ConsultarFeedback
    @Slug NVARCHAR(220),
    @NavegadorHash BINARY(32)
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT f.Resolvido
    FROM portal.Artigos AS a
    INNER JOIN portal.Feedbacks AS f ON f.ArtigoId = a.ArtigoId
    WHERE a.Slug = @Slug AND a.Status = 'PUBLICADO' AND f.NavegadorHash = @NavegadorHash;
END;
GO

IF DATABASE_PRINCIPAL_ID(N'portal_publico_execucao') IS NOT NULL
    GRANT EXECUTE ON OBJECT::portal.sp_Publico_ConsultarFeedback TO portal_publico_execucao;
IF DATABASE_PRINCIPAL_ID(N'portal_admin_execucao') IS NOT NULL
    GRANT EXECUTE ON OBJECT::portal.sp_Publico_ConsultarFeedback TO portal_admin_execucao;
GO
