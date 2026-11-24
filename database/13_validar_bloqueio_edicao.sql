/* Validacao da migracao 12. Este script nao altera dados. */

USE [Suporte];
GO

SET NOCOUNT ON;
GO

DECLARE @Problemas TABLE
(
    Item NVARCHAR(200) NOT NULL,
    Detalhe NVARCHAR(1000) NOT NULL
);

IF OBJECT_ID(N'portal.sp_Admin_ObterEstadoEdicao', N'P') IS NULL
    INSERT INTO @Problemas VALUES
        (N'sp_Admin_ObterEstadoEdicao', N'A procedure de consulta do estado nao foi encontrada.');

IF DATABASE_PRINCIPAL_ID(N'portal_admin_execucao') IS NOT NULL
   AND NOT EXISTS
   (
       SELECT 1
       FROM sys.database_permissions AS permissao
       WHERE permissao.class = 1
         AND permissao.major_id = OBJECT_ID(N'portal.sp_Admin_ObterEstadoEdicao')
         AND permissao.grantee_principal_id = DATABASE_PRINCIPAL_ID(N'portal_admin_execucao')
         AND permissao.permission_name = N'EXECUTE'
         AND permissao.state IN ('G', 'W')
   )
    INSERT INTO @Problemas VALUES
        (N'Permissao', N'A funcao administrativa ainda nao possui permissao de execucao.');

IF EXISTS
(
    SELECT 1
    FROM portal.Artigos
    WHERE Status NOT IN ('RASCUNHO', 'EM_REVISAO', 'PUBLICADO', 'ARQUIVADO')
)
    INSERT INTO @Problemas VALUES
        (N'Artigos', N'Foi encontrado um artigo com status inesperado.');

SELECT Item, Detalhe
FROM @Problemas
ORDER BY Item;

IF EXISTS (SELECT 1 FROM @Problemas)
    THROW 50000, N'VALIDACAO REPROVADA. Consulte a lista de problemas.', 1;

DECLARE @ArtigoTesteId INT =
(
    SELECT TOP (1) ArtigoId
    FROM portal.Artigos
    ORDER BY ArtigoId
);

IF @ArtigoTesteId IS NOT NULL
    EXEC portal.sp_Admin_ObterEstadoEdicao @ArtigoId = @ArtigoTesteId;

SELECT
    N'BLOQUEIO DE EDICAO APROVADO' AS ResultadoFinal,
    COUNT(*) AS ArtigosPreservados
FROM portal.Artigos;
GO
