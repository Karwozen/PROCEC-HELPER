USE [Suporte];
GO

IF COL_LENGTH(N'portal.Feedbacks', N'NavegadorHash') <> 32
   OR COL_LENGTH(N'portal.Feedbacks', N'NavegadorHash') IS NULL
   OR NOT EXISTS (
       SELECT 1 FROM sys.indexes
       WHERE object_id = OBJECT_ID(N'portal.Feedbacks')
         AND name = N'UX_Feedbacks_Artigo_Navegador'
         AND is_unique = 1 AND has_filter = 1 AND is_disabled = 0
   )
   OR NOT EXISTS (
       SELECT 1 FROM sys.parameters
       WHERE object_id = OBJECT_ID(N'portal.sp_Publico_RegistrarFeedback')
         AND name = N'@NavegadorHash' AND max_length = 32
   )
   OR OBJECT_ID(N'portal.sp_Publico_ConsultarFeedback', N'P') IS NULL
    THROW 50001, N'Limite de feedback nao instalado corretamente.', 1;

SELECT COUNT_BIG(*) AS Respostas,
       COUNT_BIG(CASE WHEN NavegadorHash IS NULL THEN 1 END) AS RespostasAnteriores
FROM portal.Feedbacks;
GO
