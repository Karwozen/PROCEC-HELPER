/* Validação da migração 10. Este script não altera dados. */

USE [Suporte];
GO

SET NOCOUNT ON;
GO

DECLARE @Problemas TABLE
(
    Item NVARCHAR(200) NOT NULL,
    Detalhe NVARCHAR(1000) NOT NULL
);

IF NOT EXISTS
(
    SELECT 1
    FROM sys.check_constraints
    WHERE parent_object_id = OBJECT_ID(N'portal.Artigos')
      AND name = N'CK_Artigos_Status'
      AND definition LIKE N'%EM_REVISAO%'
)
    INSERT INTO @Problemas VALUES
        (N'CK_Artigos_Status', N'O estado EM_REVISAO nao foi localizado na restricao.');

IF OBJECT_ID(N'portal.sp_Admin_ListarArtigos', N'P') IS NULL
   OR COALESCE(OBJECT_DEFINITION(OBJECT_ID(N'portal.sp_Admin_ListarArtigos')), N'') NOT LIKE N'%EM_REVISAO%'
    INSERT INTO @Problemas VALUES
        (N'sp_Admin_ListarArtigos', N'A procedure ainda nao aceita o filtro EM_REVISAO.');

IF OBJECT_ID(N'portal.sp_Admin_AlterarStatusArtigo', N'P') IS NULL
   OR COALESCE(OBJECT_DEFINITION(OBJECT_ID(N'portal.sp_Admin_AlterarStatusArtigo')), N'') NOT LIKE N'%EM_REVISAO%'
    INSERT INTO @Problemas VALUES
        (N'sp_Admin_AlterarStatusArtigo', N'A procedure ainda nao implementa o fluxo de revisao.');

IF EXISTS
(
    SELECT 1
    FROM portal.Artigos
    WHERE Status NOT IN ('RASCUNHO', 'EM_REVISAO', 'PUBLICADO', 'ARQUIVADO')
)
    INSERT INTO @Problemas VALUES
        (N'portal.Artigos', N'Existem artigos com status fora do conjunto permitido.');

SELECT
    Status,
    COUNT(*) AS Quantidade
FROM portal.Artigos
GROUP BY Status
ORDER BY Status;

SELECT Item, Detalhe
FROM @Problemas
ORDER BY Item;

IF EXISTS (SELECT 1 FROM @Problemas)
    THROW 50000, N'VALIDACAO REPROVADA. Consulte a lista de problemas.', 1;

SELECT
    N'FLUXO EDITORIAL APROVADO' AS ResultadoFinal,
    N'Os artigos existentes foram preservados e EM_REVISAO esta disponivel.' AS Observacao;
GO
