/*
  Central de Ajuda COPI
  Migracao 12 - consulta segura do estado de edicao

  Executar no banco Suporte depois dos scripts 10 e 11.
  Este script nao altera artigos nem historicos existentes.
*/

USE [Suporte];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

IF SCHEMA_ID(N'portal') IS NULL
   OR OBJECT_ID(N'portal.Artigos', N'U') IS NULL
   OR OBJECT_ID(N'portal.Midias', N'U') IS NULL
    THROW 50000, N'A estrutura do portal nao foi encontrada. Execute primeiro as etapas anteriores.', 1;
GO

IF OBJECT_ID(N'portal.sp_Admin_ObterEstadoEdicao', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_ObterEstadoEdicao AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_ObterEstadoEdicao
    @ArtigoId INT = NULL,
    @MidiaId INT = NULL
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    IF (@ArtigoId IS NULL AND @MidiaId IS NULL)
       OR (@ArtigoId IS NOT NULL AND @MidiaId IS NOT NULL)
        THROW 50001, N'Informe o artigo ou a midia que sera validada.', 1;

    DECLARE @ArtigoResolvidoId INT = @ArtigoId;

    IF @ArtigoResolvidoId IS NULL
    BEGIN
        SELECT @ArtigoResolvidoId = COALESCE(m.ArtigoId, secao.ArtigoId, passo.ArtigoId)
        FROM portal.Midias AS m
        LEFT JOIN portal.ArtigoSecoes AS secao ON secao.SecaoId = m.SecaoId
        LEFT JOIN portal.ArtigoPassos AS passo ON passo.PassoId = m.PassoId
        WHERE m.MidiaId = @MidiaId;
    END;

    SELECT
        ArtigoId,
        Status
    FROM portal.Artigos
    WHERE ArtigoId = @ArtigoResolvidoId;
END;
GO

IF DATABASE_PRINCIPAL_ID(N'portal_admin_execucao') IS NOT NULL
    GRANT EXECUTE ON OBJECT::portal.sp_Admin_ObterEstadoEdicao TO portal_admin_execucao;
GO

SELECT
    N'BLOQUEIO DE EDICAO INSTALADO' AS ResultadoFinal,
    N'Nenhum artigo foi alterado por esta migracao.' AS Observacao;
GO
