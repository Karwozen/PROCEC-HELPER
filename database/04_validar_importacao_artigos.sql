/*
===============================================================================
 CENTRAL DE AJUDA COPI - VALIDACAO DA CARGA DE ARTIGOS
 Banco de destino : Suporte
 Compatibilidade  : Microsoft SQL Server 2014

 Este arquivo somente consulta dados. Ele nao insere, altera ou exclui registros.
===============================================================================
*/

USE [Suporte];
GO

SET NOCOUNT ON;
GO

DECLARE @SlugsEsperados TABLE
(
    Slug NVARCHAR(220) NOT NULL PRIMARY KEY
);

INSERT INTO @SlugsEsperados (Slug)
VALUES
    (N'cadastro-nao-encontrado'),
    (N'encaminhar-setor-responsavel'),
    (N'consultar-andamento-protocolo'),
    (N'falha-anexos-outros-sistemas'),
    (N'anexar-documentos-procec'),
    (N'resgate-conta-bancaria'),
    (N'cancelar-agendamento'),
    (N'dificuldade-agendamento'),
    (N'dificuldade-acesso-procec'),
    (N'primeiros-testes-erro-tecnico'),
    (N'arquivo-salvo-na-nuvem'),
    (N'sistema-instavel'),
    (N'como-participar-nota'),
    (N'complementar-documentos-protocolo'),
    (N'email-confirmacao-nao-recebido'),
    (N'acesso-ecidadao'),
    (N'acompanhar-resgate-creditos'),
    (N'atualizar-dados-ecidadao'),
    (N'agendamento-nao-reconhecido'),
    (N'sessao-expirada-procec'),
    (N'solicitar-inteiro-teor'),
    (N'nota-fiscal-nao-aparece'),
    (N'pareceres-anexos-indisponiveis'),
    (N'consultar-imprimir-notas'),
    (N'texto-incompativel-requerimento'),
    (N'cancelar-protocolo'),
    (N'nota-curitibana-x-parana'),
    (N'validade-creditos-nota'),
    (N'canais-oficiais-ajuda');

DECLARE @Problemas TABLE
(
    Item NVARCHAR(200) NOT NULL,
    Esperado INT NOT NULL,
    Encontrado INT NOT NULL
);

DECLARE @Artigos INT;
DECLARE @Rascunhos INT;
DECLARE @Passos INT;
DECLARE @Secoes INT;
DECLARE @Links INT;
DECLARE @Versoes INT;
DECLARE @SemPassos INT;
DECLARE @SlugsAusentes INT;

SELECT @Artigos = COUNT(*)
FROM portal.Artigos AS a
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug;

SELECT @Rascunhos = COUNT(*)
FROM portal.Artigos AS a
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug
WHERE a.Status = 'RASCUNHO';

SELECT @Passos = COUNT(*)
FROM portal.ArtigoPassos AS p
INNER JOIN portal.Artigos AS a ON a.ArtigoId = p.ArtigoId
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug;

SELECT @Secoes = COUNT(*)
FROM portal.ArtigoSecoes AS s
INNER JOIN portal.Artigos AS a ON a.ArtigoId = s.ArtigoId
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug;

SELECT @Links = COUNT(*)
FROM portal.ArtigoLinks AS l
INNER JOIN portal.Artigos AS a ON a.ArtigoId = l.ArtigoId
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug;

SELECT @Versoes = COUNT(*)
FROM portal.ArtigoVersoes AS v
INNER JOIN portal.Artigos AS a ON a.ArtigoId = v.ArtigoId
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug
WHERE v.NumeroVersao = 1;

SELECT @SemPassos = COUNT(*)
FROM portal.Artigos AS a
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug
WHERE NOT EXISTS
(
    SELECT 1
    FROM portal.ArtigoPassos AS p
    WHERE p.ArtigoId = a.ArtigoId
      AND p.Ativo = 1
);

SELECT @SlugsAusentes = COUNT(*)
FROM @SlugsEsperados AS e
WHERE NOT EXISTS
(
    SELECT 1
    FROM portal.Artigos AS a
    WHERE a.Slug = e.Slug
);

IF @Artigos <> 29
    INSERT INTO @Problemas VALUES (N'Artigos importados', 29, @Artigos);

IF @Rascunhos <> 29
    INSERT INTO @Problemas VALUES (N'Artigos em rascunho', 29, @Rascunhos);

IF @Passos <> 119
    INSERT INTO @Problemas VALUES (N'Passos', 119, @Passos);

IF @Secoes <> 110
    INSERT INTO @Problemas VALUES (N'Secoes complementares', 110, @Secoes);

IF @Links <> 54
    INSERT INTO @Problemas VALUES (N'Links oficiais', 54, @Links);

IF @Versoes <> 29
    INSERT INTO @Problemas VALUES (N'Versoes iniciais', 29, @Versoes);

IF @SemPassos <> 0
    INSERT INTO @Problemas VALUES (N'Artigos sem passos ativos', 0, @SemPassos);

IF @SlugsAusentes <> 0
    INSERT INTO @Problemas VALUES (N'Artigos ausentes', 0, @SlugsAusentes);

SELECT
    N'Artigos' AS Item,
    29 AS Esperado,
    @Artigos AS Encontrado
UNION ALL
SELECT N'Rascunhos', 29, @Rascunhos
UNION ALL
SELECT N'Passos', 119, @Passos
UNION ALL
SELECT N'Secoes complementares', 110, @Secoes
UNION ALL
SELECT N'Links oficiais', 54, @Links
UNION ALL
SELECT N'Versoes iniciais', 29, @Versoes
UNION ALL
SELECT N'Artigos sem passos ativos', 0, @SemPassos
UNION ALL
SELECT N'Artigos ausentes', 0, @SlugsAusentes;

SELECT
    s.Nome AS Sistema,
    COUNT(*) AS QuantidadeDeArtigos
FROM portal.Artigos AS a
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug
INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
GROUP BY s.Nome
ORDER BY MIN(s.OrdemExibicao);

SELECT
    a.OrdemExibicao,
    s.Nome AS Sistema,
    c.Nome AS Categoria,
    a.Titulo,
    a.Status,
    COUNT(DISTINCT p.PassoId) AS Passos,
    COUNT(DISTINCT se.SecaoId) AS Secoes,
    COUNT(DISTINCT l.LinkId) AS Links
FROM portal.Artigos AS a
INNER JOIN @SlugsEsperados AS e ON e.Slug = a.Slug
INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
INNER JOIN portal.Categorias AS c ON c.CategoriaId = a.CategoriaId
LEFT JOIN portal.ArtigoPassos AS p ON p.ArtigoId = a.ArtigoId
LEFT JOIN portal.ArtigoSecoes AS se ON se.ArtigoId = a.ArtigoId
LEFT JOIN portal.ArtigoLinks AS l ON l.ArtigoId = a.ArtigoId
GROUP BY
    a.OrdemExibicao,
    s.Nome,
    c.Nome,
    a.Titulo,
    a.Status
ORDER BY a.OrdemExibicao;

SELECT
    Item,
    Esperado,
    Encontrado
FROM @Problemas
ORDER BY Item;

SELECT
    CASE
        WHEN EXISTS (SELECT 1 FROM @Problemas)
            THEN N'IMPORTACAO COM PROBLEMAS'
        ELSE N'IMPORTACAO APROVADA'
    END AS ResultadoFinal,
    N'Os artigos permanecem como RASCUNHO e ainda nao aparecem no portal publico.' AS Observacao;
GO
