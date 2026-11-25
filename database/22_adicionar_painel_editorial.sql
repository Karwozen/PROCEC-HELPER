USE [Suporte];
GO

IF OBJECT_ID(N'portal.sp_Admin_ResumoEditorial', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_ResumoEditorial AS RETURN;');
GO

ALTER PROCEDURE portal.sp_Admin_ResumoEditorial
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Status, COUNT(*) AS Quantidade
    FROM portal.Artigos
    GROUP BY Status;

    SELECT TOP (30)
        a.ArtigoId, a.Titulo, s.Nome AS SistemaNome,
        COUNT_BIG(CASE WHEN f.Resolvido = 1 THEN 1 END) AS Resolveu,
        COUNT_BIG(CASE WHEN f.Resolvido = 0 THEN 1 END) AS NaoResolveu
    FROM portal.Feedbacks AS f
    INNER JOIN portal.Artigos AS a ON a.ArtigoId = f.ArtigoId
    INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
    GROUP BY a.ArtigoId, a.Titulo, s.Nome
    ORDER BY NaoResolveu DESC, COUNT_BIG(*) DESC, a.ArtigoId;
END;
GO

IF OBJECT_ID(N'portal.sp_Publico_ObterRevisaoArtigo', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Publico_ObterRevisaoArtigo AS RETURN;');
GO

ALTER PROCEDURE portal.sp_Publico_ObterRevisaoArtigo
    @ArtigoId INT
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        CASE WHEN h.DadosAnteriores = N'Status=EM_REVISAO'
                  AND h.DadosNovos = N'Status=PUBLICADO'
             THEN h.CriadoEm END AS RevisadoEm
    FROM portal.Auditoria AS h
    WHERE h.Entidade = N'ARTIGO'
      AND h.RegistroId = CONVERT(NVARCHAR(100), @ArtigoId)
      AND h.Acao = N'ALTERAR_STATUS'
      AND EXISTS (SELECT 1 FROM portal.Artigos WHERE ArtigoId = @ArtigoId AND Status = 'PUBLICADO')
    ORDER BY h.AuditoriaId DESC;
END;
GO

IF DATABASE_PRINCIPAL_ID(N'portal_admin_execucao') IS NOT NULL
BEGIN
    GRANT EXECUTE ON OBJECT::portal.sp_Admin_ResumoEditorial TO portal_admin_execucao;
    GRANT EXECUTE ON OBJECT::portal.sp_Publico_ObterRevisaoArtigo TO portal_admin_execucao;
END;
IF DATABASE_PRINCIPAL_ID(N'portal_publico_execucao') IS NOT NULL
    GRANT EXECUTE ON OBJECT::portal.sp_Publico_ObterRevisaoArtigo TO portal_publico_execucao;
GO
