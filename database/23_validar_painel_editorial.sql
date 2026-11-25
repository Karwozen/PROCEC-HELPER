USE [Suporte];
GO

IF OBJECT_ID(N'portal.sp_Admin_ResumoEditorial', N'P') IS NULL
   OR OBJECT_ID(N'portal.sp_Publico_ObterRevisaoArtigo', N'P') IS NULL
    THROW 50001, N'Procedures do painel editorial nao instaladas.', 1;

IF DATABASE_PRINCIPAL_ID(N'portal_admin_execucao') IS NOT NULL
   AND NOT EXISTS (
       SELECT 1 FROM sys.database_permissions
       WHERE major_id = OBJECT_ID(N'portal.sp_Admin_ResumoEditorial')
         AND grantee_principal_id = DATABASE_PRINCIPAL_ID(N'portal_admin_execucao')
         AND permission_name = N'EXECUTE' AND state IN ('G', 'W')
   )
    THROW 50001, N'Permissao de execucao do painel ausente.', 1;

EXEC portal.sp_Admin_ResumoEditorial;

DECLARE @Publicado INT = (SELECT MIN(ArtigoId) FROM portal.Artigos WHERE Status = 'PUBLICADO');
IF @Publicado IS NOT NULL
    EXEC portal.sp_Publico_ObterRevisaoArtigo @ArtigoId = @Publicado;
GO
