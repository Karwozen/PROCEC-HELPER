/*
===============================================================================
 CENTRAL DE AJUDA COPI - VALIDACAO DA ESTRUTURA
 Banco de destino : Suporte
 Compatibilidade  : Microsoft SQL Server 2014 (nivel 120)

 Este script e SOMENTE DE LEITURA.
 Ele nao cria, altera ou exclui objetos e dados permanentes.
===============================================================================
*/

USE [Suporte];
GO

SET NOCOUNT ON;
GO

/* 1. Confere individualmente as 13 tabelas esperadas. */
DECLARE @TabelasEsperadas TABLE
(
    Nome SYSNAME NOT NULL PRIMARY KEY
);

INSERT INTO @TabelasEsperadas (Nome)
VALUES
    (N'ArtigoLinks'),
    (N'ArtigoPassos'),
    (N'ArtigoSecoes'),
    (N'Artigos'),
    (N'ArtigoVersoes'),
    (N'Auditoria'),
    (N'Categorias'),
    (N'ConfiguracoesPortal'),
    (N'Feedbacks'),
    (N'Midias'),
    (N'Sistemas'),
    (N'UsuariosAdmin'),
    (N'VersoesBanco');

SELECT
    e.Nome AS TabelaEsperada,
    CASE
        WHEN t.object_id IS NULL THEN N'AUSENTE'
        ELSE N'OK'
    END AS Situacao
FROM @TabelasEsperadas AS e
LEFT JOIN sys.tables AS t
    ON t.name = e.Nome
   AND t.schema_id = SCHEMA_ID(N'portal')
ORDER BY e.Nome;

/* 2. Confere a view que sera usada pelo portal publico. */
SELECT
    N'portal.vw_ArtigosPublicados' AS ViewEsperada,
    CASE
        WHEN OBJECT_ID(N'portal.vw_ArtigosPublicados', N'V') IS NULL
            THEN N'AUSENTE'
        ELSE N'OK'
    END AS Situacao;

/* 3. Confere todas as chaves estrangeiras e se estao ativas/confiaveis. */
SELECT
    fk.name AS ChaveEstrangeira,
    OBJECT_NAME(fk.parent_object_id) AS TabelaOrigem,
    OBJECT_NAME(fk.referenced_object_id) AS TabelaDestino,
    CASE WHEN fk.is_disabled = 0 THEN N'ATIVA' ELSE N'DESATIVADA' END AS Estado,
    CASE WHEN fk.is_not_trusted = 0 THEN N'CONFIAVEL' ELSE N'NAO CONFIAVEL' END AS Confianca
FROM sys.foreign_keys AS fk
WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) = N'portal'
ORDER BY
    OBJECT_NAME(fk.parent_object_id),
    fk.name;

/* 4. Procura validacoes CHECK desativadas ou nao confiaveis. */
SELECT
    cc.name AS ValidacaoComProblema,
    OBJECT_NAME(cc.parent_object_id) AS Tabela,
    cc.is_disabled AS Desativada,
    cc.is_not_trusted AS NaoConfiavel
FROM sys.check_constraints AS cc
WHERE OBJECT_SCHEMA_NAME(cc.parent_object_id) = N'portal'
  AND (cc.is_disabled = 1 OR cc.is_not_trusted = 1)
ORDER BY
    OBJECT_NAME(cc.parent_object_id),
    cc.name;

/* 5. Procura indices desativados. */
SELECT
    i.name AS IndiceDesativado,
    OBJECT_NAME(i.object_id) AS Tabela
FROM sys.indexes AS i
WHERE OBJECT_SCHEMA_NAME(i.object_id) = N'portal'
  AND i.is_disabled = 1
ORDER BY
    OBJECT_NAME(i.object_id),
    i.name;

/* 6. Confere os dados iniciais. */
SELECT N'Sistemas' AS Item, COUNT(*) AS Quantidade
FROM portal.Sistemas
UNION ALL
SELECT N'Categorias', COUNT(*)
FROM portal.Categorias
UNION ALL
SELECT N'ConfiguracoesPortal', COUNT(*)
FROM portal.ConfiguracoesPortal
UNION ALL
SELECT N'VersoesBanco', COUNT(*)
FROM portal.VersoesBanco;

/* 7. Resultado consolidado. */
DECLARE @QuantidadeTabelas INT;
DECLARE @QuantidadeFks INT;
DECLARE @ProblemasChecks INT;
DECLARE @IndicesDesativados INT;

SELECT @QuantidadeTabelas = COUNT(*)
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'portal');

SELECT @QuantidadeFks = COUNT(*)
FROM sys.foreign_keys
WHERE OBJECT_SCHEMA_NAME(parent_object_id) = N'portal'
  AND is_disabled = 0
  AND is_not_trusted = 0;

SELECT @ProblemasChecks = COUNT(*)
FROM sys.check_constraints
WHERE OBJECT_SCHEMA_NAME(parent_object_id) = N'portal'
  AND (is_disabled = 1 OR is_not_trusted = 1);

SELECT @IndicesDesativados = COUNT(*)
FROM sys.indexes
WHERE OBJECT_SCHEMA_NAME(object_id) = N'portal'
  AND is_disabled = 1;

SELECT
    @QuantidadeTabelas AS TabelasEncontradas,
    13 AS TabelasEsperadas,
    @QuantidadeFks AS ChavesEstrangeirasAtivas,
    18 AS ChavesEstrangeirasEsperadas,
    @ProblemasChecks AS ValidacoesCheckComProblema,
    @IndicesDesativados AS IndicesDesativados,
    CASE
        WHEN @QuantidadeTabelas = 13
         AND @QuantidadeFks = 18
         AND @ProblemasChecks = 0
         AND @IndicesDesativados = 0
         AND OBJECT_ID(N'portal.vw_ArtigosPublicados', N'V') IS NOT NULL
            THEN N'ESTRUTURA APROVADA'
        ELSE N'REVISAR ESTRUTURA'
    END AS ResultadoFinal;
GO
