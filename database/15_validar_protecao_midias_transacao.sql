/* Validação somente leitura da instalação da migração 14.
   SQL Server 2014 / compatibilidade 120. Não executa procedures de escrita.
   A inspeção de definição não substitui o teste funcional de concorrência. */
USE [Suporte];
GO
SET NOCOUNT ON;

IF DB_NAME() <> N'Suporte'
    THROW 50000, N'Banco incorreto. A validacao requer Suporte.', 1;

SELECT esperado.Nome,
       p.create_date AS DataCriacao,
       p.modify_date AS DataAlteracao,
       CASE WHEN p.object_id IS NOT NULL
             AND m.definition LIKE N'%MIDIAS_RASCUNHO_TRANSACAO_V14%'
             AND m.definition LIKE N'%WITH (UPDLOCK, HOLDLOCK)%'
             AND m.definition LIKE N'%THROW 50002%'
            THEN N'INSTALADA' ELSE N'AUSENTE OU NAO VISIVEL' END AS Protecao
FROM (VALUES
    (N'sp_Admin_SalvarMidiaUrl'),
    (N'sp_Admin_DesativarMidia'),
    (N'sp_Admin_SalvarImagemBanco')
) AS esperado(Nome)
LEFT JOIN sys.procedures AS p
    ON p.schema_id = SCHEMA_ID(N'portal') AND p.name = esperado.Nome
LEFT JOIN sys.sql_modules AS m ON m.object_id = p.object_id;

IF (SELECT COUNT(*) FROM sys.procedures AS p
    INNER JOIN sys.sql_modules AS m ON m.object_id = p.object_id
    WHERE p.schema_id = SCHEMA_ID(N'portal')
      AND p.name IN (N'sp_Admin_SalvarMidiaUrl', N'sp_Admin_DesativarMidia', N'sp_Admin_SalvarImagemBanco')
      AND m.definition LIKE N'%MIDIAS_RASCUNHO_TRANSACAO_V14%'
      AND m.definition LIKE N'%WITH (UPDLOCK, HOLDLOCK)%'
      AND m.definition LIKE N'%THROW 50002%') <> 3
    THROW 50000, N'VALIDACAO REPROVADA: confira as tres procedures e a visibilidade de suas definicoes.', 1;

SELECT Status, COUNT(*) AS Quantidade
FROM portal.Artigos GROUP BY Status ORDER BY Status;

SELECT N'PROTECAO TRANSACIONAL DE MIDIAS APROVADA' AS ResultadoFinal,
       COUNT(*) AS ArtigosPreservados
FROM portal.Artigos;
GO
