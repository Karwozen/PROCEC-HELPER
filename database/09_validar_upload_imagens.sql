/* Validacao somente leitura da etapa de upload de imagens. */
USE [Suporte];
GO

SET NOCOUNT ON;
GO

SELECT
    ProcedureEsperada,
    CASE WHEN OBJECT_ID(N'portal.' + ProcedureEsperada, N'P') IS NULL
         THEN 'FALTA' ELSE 'OK' END AS Situacao
FROM
(
    SELECT N'sp_Admin_SalvarImagemBanco' AS ProcedureEsperada
    UNION ALL SELECT N'sp_Admin_ObterConteudoMidia'
    UNION ALL SELECT N'sp_Publico_ObterConteudoMidia'
) AS procedimentos;
GO

SELECT
    NumeroVersao,
    Descricao,
    AplicadaEm
FROM portal.VersoesBanco
WHERE NumeroVersao = 4;
GO

SELECT
    CASE
        WHEN OBJECT_ID(N'portal.sp_Admin_SalvarImagemBanco', N'P') IS NOT NULL
         AND OBJECT_ID(N'portal.sp_Admin_ObterConteudoMidia', N'P') IS NOT NULL
         AND OBJECT_ID(N'portal.sp_Publico_ObterConteudoMidia', N'P') IS NOT NULL
         AND EXISTS (SELECT 1 FROM portal.VersoesBanco WHERE NumeroVersao = 4)
        THEN N'ESTRUTURA DE UPLOAD APROVADA'
        ELSE N'ESTRUTURA DE UPLOAD INCOMPLETA'
    END AS ResultadoFinal;
GO
