/*
===============================================================================
 CENTRAL DE AJUDA COPI - PROCEDURES PARA API E PAINEL ADMINISTRATIVO
 Banco de destino : Suporte
 Versao do script : 1.0
 Compatibilidade  : Microsoft SQL Server 2014 (nivel 120)

 OBJETIVO
 Criar uma interface controlada entre a futura API e as tabelas do schema
 [portal]. O site nao devera acessar as tabelas diretamente.

 SEGURANCA
 - Procedures publicas retornam somente artigos PUBLICADOS.
 - Procedures administrativas exigem um usuario ativo cadastrado no portal.
 - Edicoes usam ROWVERSION para impedir que duas pessoas sobrescrevam o mesmo
   artigo sem perceber.
 - Escritas importantes geram versao e registro de auditoria.
 - Sao criadas duas funcoes de acesso: uma publica e outra administrativa.
 - Nenhum login e adicionado automaticamente a essas funcoes.
 - Este arquivo nao publica, apaga ou altera os 29 artigos importados.
===============================================================================
*/

USE [Suporte];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID(N'portal.Artigos', N'U') IS NULL
   OR OBJECT_ID(N'portal.ArtigoSecoes', N'U') IS NULL
   OR OBJECT_ID(N'portal.ArtigoPassos', N'U') IS NULL
   OR OBJECT_ID(N'portal.ArtigoLinks', N'U') IS NULL
   OR OBJECT_ID(N'portal.Midias', N'U') IS NULL
   OR OBJECT_ID(N'portal.UsuariosAdmin', N'U') IS NULL
BEGIN
    THROW 50001, N'A estrutura portal nao foi localizada. Execute e valide os arquivos anteriores primeiro.', 1;
    RETURN;
END;
GO

/*
   SQL Server 2014 nao possui CREATE OR ALTER PROCEDURE.
   Por isso cada procedure recebe primeiro um corpo vazio, apenas se ainda nao
   existir, e depois e atualizada com ALTER PROCEDURE.
*/

IF OBJECT_ID(N'portal.sp_Interno_RegistrarVersaoArtigo', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Interno_RegistrarVersaoArtigo AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Interno_RegistrarVersaoArtigo
    @ArtigoId INT,
    @Motivo NVARCHAR(500),
    @UsuarioAdminId INT = NULL
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ProximaVersao INT;
    DECLARE @Snapshot NVARCHAR(MAX);

    SELECT @ProximaVersao = NumeroVersaoAtual + 1
    FROM portal.Artigos WITH (UPDLOCK, HOLDLOCK)
    WHERE ArtigoId = @ArtigoId;

    IF @ProximaVersao IS NULL
        THROW 50001, N'Artigo nao encontrado para gerar a versao.', 1;

    SELECT @Snapshot = CONVERT(NVARCHAR(MAX),
    (
        SELECT
            a.ArtigoId AS [@id],
            a.Titulo AS [titulo],
            a.Slug AS [slug],
            a.Resumo AS [resumo],
            a.PalavrasChave AS [palavrasChave],
            a.Status AS [status],
            a.Destaque AS [destaque],
            a.OrdemExibicao AS [ordemExibicao],
            s.Sigla AS [sistema],
            c.Slug AS [categoria],
            (
                SELECT
                    se.SecaoId AS [@id],
                    se.Tipo AS [@tipo],
                    se.Ordem AS [@ordem],
                    se.Ativa AS [@ativa],
                    se.Titulo AS [titulo],
                    se.Conteudo AS [conteudo]
                FROM portal.ArtigoSecoes AS se
                WHERE se.ArtigoId = a.ArtigoId
                ORDER BY se.Ordem
                FOR XML PATH('secao'), ROOT('secoes'), TYPE
            ),
            (
                SELECT
                    p.PassoId AS [@id],
                    p.Ordem AS [@ordem],
                    p.Ativo AS [@ativo],
                    p.Titulo AS [titulo],
                    p.Instrucao AS [instrucao],
                    p.Aviso AS [aviso]
                FROM portal.ArtigoPassos AS p
                WHERE p.ArtigoId = a.ArtigoId
                ORDER BY p.Ordem
                FOR XML PATH('passo'), ROOT('passos'), TYPE
            ),
            (
                SELECT
                    l.LinkId AS [@id],
                    l.PassoId AS [@passoId],
                    l.Ordem AS [@ordem],
                    l.Ativo AS [@ativo],
                    l.Titulo AS [titulo],
                    l.Url AS [url]
                FROM portal.ArtigoLinks AS l
                WHERE l.ArtigoId = a.ArtigoId
                ORDER BY l.Ordem
                FOR XML PATH('link'), ROOT('links'), TYPE
            ),
            (
                SELECT
                    m.MidiaId AS [@id],
                    m.Tipo AS [@tipo],
                    m.Origem AS [@origem],
                    m.Ordem AS [@ordem],
                    m.Ativa AS [@ativa],
                    m.Url AS [url],
                    m.TextoAlternativo AS [textoAlternativo],
                    m.Legenda AS [legenda]
                FROM portal.Midias AS m
                WHERE m.ArtigoId = a.ArtigoId
                ORDER BY m.Ordem
                FOR XML PATH('midia'), ROOT('midias'), TYPE
            )
        FROM portal.Artigos AS a
        INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
        INNER JOIN portal.Categorias AS c ON c.CategoriaId = a.CategoriaId
        WHERE a.ArtigoId = @ArtigoId
        FOR XML PATH('artigo'), TYPE
    ));

    INSERT INTO portal.ArtigoVersoes
    (
        ArtigoId,
        NumeroVersao,
        ConteudoSnapshot,
        Motivo,
        CriadaPorId
    )
    VALUES
    (
        @ArtigoId,
        @ProximaVersao,
        @Snapshot,
        @Motivo,
        @UsuarioAdminId
    );

    UPDATE portal.Artigos
    SET
        NumeroVersaoAtual = @ProximaVersao,
        AtualizadoPorId = COALESCE(@UsuarioAdminId, AtualizadoPorId),
        AtualizadoEm = SYSUTCDATETIME()
    WHERE ArtigoId = @ArtigoId;
END;
GO

IF OBJECT_ID(N'portal.sp_Publico_ListarSistemas', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Publico_ListarSistemas AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Publico_ListarSistemas
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        s.SistemaId,
        s.Nome,
        s.Sigla,
        s.Descricao,
        s.OrdemExibicao,
        COUNT(a.ArtigoId) AS QuantidadeArtigosPublicados
    FROM portal.Sistemas AS s
    LEFT JOIN portal.Artigos AS a
        ON a.SistemaId = s.SistemaId
       AND a.Status = 'PUBLICADO'
    WHERE s.Ativo = 1
    GROUP BY
        s.SistemaId,
        s.Nome,
        s.Sigla,
        s.Descricao,
        s.OrdemExibicao
    ORDER BY s.OrdemExibicao, s.Nome;
END;
GO

IF OBJECT_ID(N'portal.sp_Publico_ListarCategorias', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Publico_ListarCategorias AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Publico_ListarCategorias
    @SistemaSigla NVARCHAR(30) = NULL
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SET @SistemaSigla = NULLIF(LTRIM(RTRIM(@SistemaSigla)), N'');

    SELECT
        c.CategoriaId,
        c.Nome,
        c.Slug,
        c.Descricao,
        c.OrdemExibicao,
        COUNT(s.SistemaId) AS QuantidadeArtigosPublicados
    FROM portal.Categorias AS c
    LEFT JOIN portal.Artigos AS a
        ON a.CategoriaId = c.CategoriaId
       AND a.Status = 'PUBLICADO'
    LEFT JOIN portal.Sistemas AS s
        ON s.SistemaId = a.SistemaId
       AND (@SistemaSigla IS NULL OR s.Sigla = @SistemaSigla)
    WHERE c.Ativa = 1
    GROUP BY
        c.CategoriaId,
        c.Nome,
        c.Slug,
        c.Descricao,
        c.OrdemExibicao
    HAVING @SistemaSigla IS NULL
        OR SUM(CASE WHEN s.SistemaId IS NULL THEN 0 ELSE 1 END) > 0
    ORDER BY c.OrdemExibicao, c.Nome;
END;
GO

IF OBJECT_ID(N'portal.sp_Publico_ListarArtigos', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Publico_ListarArtigos AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Publico_ListarArtigos
    @SistemaSigla NVARCHAR(30) = NULL,
    @CategoriaSlug NVARCHAR(180) = NULL,
    @Busca NVARCHAR(400) = NULL,
    @SomenteDestaques BIT = 0,
    @Pagina INT = 1,
    @TamanhoPagina INT = 20
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    IF @Pagina < 1 SET @Pagina = 1;
    IF @TamanhoPagina < 1 SET @TamanhoPagina = 20;
    IF @TamanhoPagina > 100 SET @TamanhoPagina = 100;

    SET @SistemaSigla = NULLIF(LTRIM(RTRIM(@SistemaSigla)), N'');
    SET @CategoriaSlug = NULLIF(LTRIM(RTRIM(@CategoriaSlug)), N'');
    SET @Busca = NULLIF(LTRIM(RTRIM(@Busca)), N'');

    DECLARE @BuscaLike NVARCHAR(900) = NULL;

    IF @Busca IS NOT NULL
    BEGIN
        SET @BuscaLike = N'%'
            + REPLACE(REPLACE(REPLACE(@Busca, N'\', N'\\'), N'%', N'\%'), N'_', N'\_')
            + N'%';
    END;

    SELECT
        a.ArtigoId,
        a.Titulo,
        a.Slug,
        a.Resumo,
        a.PalavrasChave,
        a.Destaque,
        a.OrdemExibicao,
        a.SeoTitulo,
        a.SeoDescricao,
        a.PublicadoEm,
        a.AtualizadoEm,
        s.Nome AS SistemaNome,
        s.Sigla AS SistemaSigla,
        c.Nome AS CategoriaNome,
        c.Slug AS CategoriaSlug,
        COUNT(*) OVER() AS TotalRegistros
    FROM portal.Artigos AS a
    INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
    INNER JOIN portal.Categorias AS c ON c.CategoriaId = a.CategoriaId
    WHERE a.Status = 'PUBLICADO'
      AND s.Ativo = 1
      AND c.Ativa = 1
      AND (@SistemaSigla IS NULL OR s.Sigla = @SistemaSigla)
      AND (@CategoriaSlug IS NULL OR c.Slug = @CategoriaSlug)
      AND (@SomenteDestaques = 0 OR a.Destaque = 1)
      AND
      (
          @BuscaLike IS NULL
          OR a.Titulo LIKE @BuscaLike ESCAPE N'\'
          OR a.Resumo LIKE @BuscaLike ESCAPE N'\'
          OR a.PalavrasChave LIKE @BuscaLike ESCAPE N'\'
          OR a.TextoBuscaNormalizado LIKE @BuscaLike ESCAPE N'\'
      )
    ORDER BY
        a.Destaque DESC,
        a.OrdemExibicao,
        a.Titulo
    OFFSET (@Pagina - 1) * @TamanhoPagina ROWS
    FETCH NEXT @TamanhoPagina ROWS ONLY;
END;
GO

IF OBJECT_ID(N'portal.sp_Publico_ObterArtigoPorSlug', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Publico_ObterArtigoPorSlug AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Publico_ObterArtigoPorSlug
    @Slug NVARCHAR(220)
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ArtigoId INT;

    SELECT @ArtigoId = a.ArtigoId
    FROM portal.Artigos AS a
    WHERE a.Slug = @Slug
      AND a.Status = 'PUBLICADO';

    SELECT
        a.ArtigoId,
        a.Titulo,
        a.Slug,
        a.Resumo,
        a.PalavrasChave,
        a.Destaque,
        a.SeoTitulo,
        a.SeoDescricao,
        a.PublicadoEm,
        a.AtualizadoEm,
        s.Nome AS SistemaNome,
        s.Sigla AS SistemaSigla,
        c.Nome AS CategoriaNome,
        c.Slug AS CategoriaSlug
    FROM portal.Artigos AS a
    INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
    INNER JOIN portal.Categorias AS c ON c.CategoriaId = a.CategoriaId
    WHERE a.ArtigoId = @ArtigoId;

    SELECT
        SecaoId,
        Tipo,
        Titulo,
        Conteudo,
        Ordem,
        IniciaRecolhida
    FROM portal.ArtigoSecoes
    WHERE ArtigoId = @ArtigoId
      AND Ativa = 1
    ORDER BY Ordem;

    SELECT
        PassoId,
        Ordem,
        Titulo,
        Instrucao,
        Aviso
    FROM portal.ArtigoPassos
    WHERE ArtigoId = @ArtigoId
      AND Ativo = 1
    ORDER BY Ordem;

    SELECT
        m.MidiaId,
        m.ArtigoId,
        m.SecaoId,
        m.PassoId,
        m.Tipo,
        m.Origem,
        m.NomeOriginal,
        m.MimeType,
        m.Url,
        m.TamanhoBytes,
        m.TextoAlternativo,
        m.Legenda,
        m.DuracaoSegundos,
        m.Ordem,
        CASE WHEN m.Conteudo IS NULL THEN 0 ELSE 1 END AS PossuiConteudoBinario
    FROM portal.Midias AS m
    WHERE m.Ativa = 1
      AND
      (
          m.ArtigoId = @ArtigoId
          OR m.SecaoId IN
             (SELECT SecaoId FROM portal.ArtigoSecoes WHERE ArtigoId = @ArtigoId AND Ativa = 1)
          OR m.PassoId IN
             (SELECT PassoId FROM portal.ArtigoPassos WHERE ArtigoId = @ArtigoId AND Ativo = 1)
      )
    ORDER BY m.Ordem, m.MidiaId;

    SELECT
        LinkId,
        PassoId,
        Titulo,
        Url,
        Ordem
    FROM portal.ArtigoLinks
    WHERE ArtigoId = @ArtigoId
      AND Ativo = 1
    ORDER BY Ordem, LinkId;
END;
GO

IF OBJECT_ID(N'portal.sp_Publico_RegistrarFeedback', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Publico_RegistrarFeedback AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Publico_RegistrarFeedback
    @Slug NVARCHAR(220),
    @Resolvido BIT,
    @Origem NVARCHAR(50) = N'PORTAL',
    @Dispositivo NVARCHAR(30) = NULL
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    IF @Dispositivo IS NOT NULL
       AND @Dispositivo NOT IN (N'DESKTOP', N'MOBILE', N'TABLET', N'OUTRO')
        THROW 50001, N'Dispositivo invalido.', 1;

    DECLARE @ArtigoId INT;

    SELECT @ArtigoId = ArtigoId
    FROM portal.Artigos
    WHERE Slug = @Slug
      AND Status = 'PUBLICADO';

    IF @ArtigoId IS NULL
        THROW 50001, N'Artigo publicado nao encontrado.', 1;

    INSERT INTO portal.Feedbacks
    (
        ArtigoId,
        Resolvido,
        Origem,
        Dispositivo
    )
    VALUES
    (
        @ArtigoId,
        @Resolvido,
        LEFT(NULLIF(LTRIM(RTRIM(@Origem)), N''), 50),
        @Dispositivo
    );

    SELECT CONVERT(BIGINT, SCOPE_IDENTITY()) AS FeedbackId;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_ListarArtigos', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_ListarArtigos AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_ListarArtigos
    @Status VARCHAR(20) = NULL,
    @SistemaId INT = NULL,
    @CategoriaId INT = NULL,
    @Busca NVARCHAR(400) = NULL,
    @Pagina INT = 1,
    @TamanhoPagina INT = 30
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    IF @Pagina < 1 SET @Pagina = 1;
    IF @TamanhoPagina < 1 SET @TamanhoPagina = 30;
    IF @TamanhoPagina > 100 SET @TamanhoPagina = 100;

    SET @Status = NULLIF(LTRIM(RTRIM(@Status)), '');
    SET @Busca = NULLIF(LTRIM(RTRIM(@Busca)), N'');

    IF @Status IS NOT NULL
       AND @Status NOT IN ('RASCUNHO', 'PUBLICADO', 'ARQUIVADO')
        THROW 50001, N'Status invalido.', 1;

    SELECT
        a.ArtigoId,
        a.Titulo,
        a.Slug,
        a.Resumo,
        a.Status,
        a.Destaque,
        a.OrdemExibicao,
        a.NumeroVersaoAtual,
        a.CriadoEm,
        a.AtualizadoEm,
        a.PublicadoEm,
        a.ArquivadoEm,
        a.VersaoLinha,
        s.SistemaId,
        s.Nome AS SistemaNome,
        s.Sigla AS SistemaSigla,
        c.CategoriaId,
        c.Nome AS CategoriaNome,
        c.Slug AS CategoriaSlug,
        COUNT(*) OVER() AS TotalRegistros
    FROM portal.Artigos AS a
    INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
    INNER JOIN portal.Categorias AS c ON c.CategoriaId = a.CategoriaId
    WHERE (@Status IS NULL OR a.Status = @Status)
      AND (@SistemaId IS NULL OR a.SistemaId = @SistemaId)
      AND (@CategoriaId IS NULL OR a.CategoriaId = @CategoriaId)
      AND
      (
          @Busca IS NULL
          OR a.Titulo LIKE N'%' + @Busca + N'%'
          OR a.Resumo LIKE N'%' + @Busca + N'%'
          OR a.PalavrasChave LIKE N'%' + @Busca + N'%'
      )
    ORDER BY a.AtualizadoEm DESC, a.ArtigoId DESC
    OFFSET (@Pagina - 1) * @TamanhoPagina ROWS
    FETCH NEXT @TamanhoPagina ROWS ONLY;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_ObterArtigo', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_ObterArtigo AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_ObterArtigo
    @ArtigoId INT
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        a.*,
        s.Nome AS SistemaNome,
        s.Sigla AS SistemaSigla,
        c.Nome AS CategoriaNome,
        c.Slug AS CategoriaSlug
    FROM portal.Artigos AS a
    INNER JOIN portal.Sistemas AS s ON s.SistemaId = a.SistemaId
    INNER JOIN portal.Categorias AS c ON c.CategoriaId = a.CategoriaId
    WHERE a.ArtigoId = @ArtigoId;

    SELECT *
    FROM portal.ArtigoSecoes
    WHERE ArtigoId = @ArtigoId
    ORDER BY Ordem;

    SELECT *
    FROM portal.ArtigoPassos
    WHERE ArtigoId = @ArtigoId
    ORDER BY Ordem;

    SELECT
        MidiaId,
        ArtigoId,
        SecaoId,
        PassoId,
        Tipo,
        Origem,
        NomeOriginal,
        MimeType,
        Url,
        TamanhoBytes,
        TextoAlternativo,
        Legenda,
        DuracaoSegundos,
        Ordem,
        Ativa,
        CriadaPorId,
        CriadaEm,
        AtualizadaEm,
        VersaoLinha,
        CASE WHEN Conteudo IS NULL THEN 0 ELSE 1 END AS PossuiConteudoBinario
    FROM portal.Midias
    WHERE ArtigoId = @ArtigoId
       OR SecaoId IN (SELECT SecaoId FROM portal.ArtigoSecoes WHERE ArtigoId = @ArtigoId)
       OR PassoId IN (SELECT PassoId FROM portal.ArtigoPassos WHERE ArtigoId = @ArtigoId)
    ORDER BY Ordem, MidiaId;

    SELECT *
    FROM portal.ArtigoLinks
    WHERE ArtigoId = @ArtigoId
    ORDER BY Ordem, LinkId;

    SELECT
        ArtigoVersaoId,
        NumeroVersao,
        Motivo,
        CriadaPorId,
        CriadaEm
    FROM portal.ArtigoVersoes
    WHERE ArtigoId = @ArtigoId
    ORDER BY NumeroVersao DESC;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_SalvarArtigo', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_SalvarArtigo AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_SalvarArtigo
    @ArtigoId INT = NULL,
    @SistemaId INT,
    @CategoriaId INT,
    @Titulo NVARCHAR(220),
    @Slug NVARCHAR(220),
    @Resumo NVARCHAR(1000),
    @PalavrasChave NVARCHAR(1000) = NULL,
    @TextoBuscaNormalizado NVARCHAR(2000) = NULL,
    @Destaque BIT = 0,
    @OrdemExibicao INT = 0,
    @SeoTitulo NVARCHAR(70) = NULL,
    @SeoDescricao NVARCHAR(170) = NULL,
    @UsuarioAdminId INT,
    @VersaoLinha VARBINARY(8) = NULL
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM portal.UsuariosAdmin
        WHERE UsuarioAdminId = @UsuarioAdminId
          AND Ativo = 1
          AND Perfil IN ('EDITOR', 'PUBLICADOR', 'ADMINISTRADOR')
    )
        THROW 50001, N'Usuario sem permissao para editar artigos.', 1;

    SET @Titulo = NULLIF(LTRIM(RTRIM(@Titulo)), N'');
    SET @Slug = NULLIF(LTRIM(RTRIM(@Slug)), N'');
    SET @Resumo = NULLIF(LTRIM(RTRIM(@Resumo)), N'');

    IF @Titulo IS NULL OR @Slug IS NULL OR @Resumo IS NULL
        THROW 50001, N'Titulo, slug e resumo sao obrigatorios.', 1;

    IF @OrdemExibicao < 0
        THROW 50001, N'Ordem de exibicao invalida.', 1;

    IF NOT EXISTS (SELECT 1 FROM portal.Sistemas WHERE SistemaId = @SistemaId AND Ativo = 1)
        THROW 50001, N'Sistema invalido ou inativo.', 1;

    IF NOT EXISTS (SELECT 1 FROM portal.Categorias WHERE CategoriaId = @CategoriaId AND Ativa = 1)
        THROW 50001, N'Categoria invalida ou inativa.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM portal.Artigos
        WHERE Slug = @Slug
          AND (@ArtigoId IS NULL OR ArtigoId <> @ArtigoId)
    )
        THROW 50001, N'Ja existe outro artigo utilizando esse slug.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @ArtigoId IS NULL
        BEGIN
            INSERT INTO portal.Artigos
            (
                SistemaId,
                CategoriaId,
                Titulo,
                Slug,
                Resumo,
                PalavrasChave,
                TextoBuscaNormalizado,
                Status,
                Destaque,
                OrdemExibicao,
                SeoTitulo,
                SeoDescricao,
                CriadoPorId,
                AtualizadoPorId
            )
            VALUES
            (
                @SistemaId,
                @CategoriaId,
                @Titulo,
                @Slug,
                @Resumo,
                @PalavrasChave,
                @TextoBuscaNormalizado,
                'RASCUNHO',
                @Destaque,
                @OrdemExibicao,
                @SeoTitulo,
                @SeoDescricao,
                @UsuarioAdminId,
                @UsuarioAdminId
            );

            SET @ArtigoId = CONVERT(INT, SCOPE_IDENTITY());

            INSERT INTO portal.ArtigoVersoes
            (
                ArtigoId,
                NumeroVersao,
                ConteudoSnapshot,
                Motivo,
                CriadaPorId
            )
            SELECT
                a.ArtigoId,
                1,
                CONVERT(NVARCHAR(MAX),
                (
                    SELECT
                        a.Titulo AS [titulo],
                        a.Slug AS [slug],
                        a.Resumo AS [resumo],
                        a.Status AS [status]
                    FOR XML PATH('artigo'), TYPE
                )),
                N'Criacao do artigo.',
                @UsuarioAdminId
            FROM portal.Artigos AS a
            WHERE a.ArtigoId = @ArtigoId;

            INSERT INTO portal.Auditoria
            (
                UsuarioAdminId,
                Acao,
                Entidade,
                RegistroId,
                DadosNovos
            )
            VALUES
            (
                @UsuarioAdminId,
                N'CRIAR',
                N'ARTIGO',
                CONVERT(NVARCHAR(100), @ArtigoId),
                N'Titulo=' + @Titulo + N'; Slug=' + @Slug
            );
        END;
        ELSE
        BEGIN
            IF @VersaoLinha IS NULL
                THROW 50001, N'A versao da linha e obrigatoria para editar um artigo.', 1;

            UPDATE portal.Artigos
            SET
                SistemaId = @SistemaId,
                CategoriaId = @CategoriaId,
                Titulo = @Titulo,
                Slug = @Slug,
                Resumo = @Resumo,
                PalavrasChave = @PalavrasChave,
                TextoBuscaNormalizado = @TextoBuscaNormalizado,
                Destaque = @Destaque,
                OrdemExibicao = @OrdemExibicao,
                SeoTitulo = @SeoTitulo,
                SeoDescricao = @SeoDescricao,
                AtualizadoPorId = @UsuarioAdminId,
                AtualizadoEm = SYSUTCDATETIME()
            WHERE ArtigoId = @ArtigoId
              AND VersaoLinha = @VersaoLinha;

            IF @@ROWCOUNT = 0
                THROW 50001, N'O artigo foi alterado por outra pessoa. Recarregue a tela antes de salvar novamente.', 1;

            EXEC portal.sp_Interno_RegistrarVersaoArtigo
                @ArtigoId = @ArtigoId,
                @Motivo = N'Atualizacao dos dados principais.',
                @UsuarioAdminId = @UsuarioAdminId;

            INSERT INTO portal.Auditoria
            (
                UsuarioAdminId,
                Acao,
                Entidade,
                RegistroId,
                DadosNovos
            )
            VALUES
            (
                @UsuarioAdminId,
                N'ATUALIZAR',
                N'ARTIGO',
                CONVERT(NVARCHAR(100), @ArtigoId),
                N'Titulo=' + @Titulo + N'; Slug=' + @Slug
            );
        END;

        COMMIT TRANSACTION;

        SELECT
            ArtigoId,
            Status,
            NumeroVersaoAtual,
            VersaoLinha
        FROM portal.Artigos
        WHERE ArtigoId = @ArtigoId;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_SalvarConteudoArtigo', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_SalvarConteudoArtigo AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_SalvarConteudoArtigo
    @ArtigoId INT,
    @Conteudo XML,
    @UsuarioAdminId INT,
    @VersaoLinha VARBINARY(8)
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM portal.UsuariosAdmin
        WHERE UsuarioAdminId = @UsuarioAdminId
          AND Ativo = 1
          AND Perfil IN ('EDITOR', 'PUBLICADOR', 'ADMINISTRADOR')
    )
        THROW 50001, N'Usuario sem permissao para editar o conteudo.', 1;

    IF @Conteudo IS NULL
        THROW 50001, N'O XML de conteudo e obrigatorio.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM portal.Artigos
        WHERE ArtigoId = @ArtigoId
          AND VersaoLinha = @VersaoLinha
    )
        THROW 50001, N'O artigo nao existe ou foi alterado por outra pessoa.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM portal.Midias AS m
        WHERE m.SecaoId IN (SELECT SecaoId FROM portal.ArtigoSecoes WHERE ArtigoId = @ArtigoId)
           OR m.PassoId IN (SELECT PassoId FROM portal.ArtigoPassos WHERE ArtigoId = @ArtigoId)
    )
        THROW 50001, N'Existem midias vinculadas diretamente a secoes ou passos. Remova esses vinculos antes de substituir o conteudo.', 1;

    DECLARE @Secoes TABLE
    (
        Ordem INT NOT NULL PRIMARY KEY,
        Tipo VARCHAR(30) NOT NULL,
        Titulo NVARCHAR(200) NULL,
        Conteudo NVARCHAR(4000) NOT NULL,
        IniciaRecolhida BIT NOT NULL
    );

    DECLARE @Passos TABLE
    (
        Ordem INT NOT NULL PRIMARY KEY,
        Titulo NVARCHAR(200) NOT NULL,
        Instrucao NVARCHAR(4000) NOT NULL,
        Aviso NVARCHAR(1000) NULL
    );

    DECLARE @Links TABLE
    (
        Ordem INT NOT NULL PRIMARY KEY,
        PassoOrdem INT NULL,
        Titulo NVARCHAR(200) NOT NULL,
        Url NVARCHAR(2048) NOT NULL
    );

    INSERT INTO @Secoes (Ordem, Tipo, Titulo, Conteudo, IniciaRecolhida)
    SELECT
        X.N.value('(@ordem)[1]', 'INT'),
        X.N.value('(@tipo)[1]', 'VARCHAR(30)'),
        NULLIF(X.N.value('(titulo/text())[1]', 'NVARCHAR(200)'), N''),
        X.N.value('(conteudo/text())[1]', 'NVARCHAR(4000)'),
        X.N.value('(@recolhida)[1]', 'BIT')
    FROM @Conteudo.nodes('/conteudo/secoes/secao') AS X(N);

    INSERT INTO @Passos (Ordem, Titulo, Instrucao, Aviso)
    SELECT
        X.N.value('(@ordem)[1]', 'INT'),
        X.N.value('(titulo/text())[1]', 'NVARCHAR(200)'),
        X.N.value('(instrucao/text())[1]', 'NVARCHAR(4000)'),
        NULLIF(X.N.value('(aviso/text())[1]', 'NVARCHAR(1000)'), N'')
    FROM @Conteudo.nodes('/conteudo/passos/passo') AS X(N);

    INSERT INTO @Links (Ordem, PassoOrdem, Titulo, Url)
    SELECT
        X.N.value('(@ordem)[1]', 'INT'),
        CASE
            WHEN X.N.exist('@passoOrdem') = 1
                THEN X.N.value('(@passoOrdem)[1]', 'INT')
            ELSE NULL
        END,
        X.N.value('(titulo/text())[1]', 'NVARCHAR(200)'),
        X.N.value('(url/text())[1]', 'NVARCHAR(2048)')
    FROM @Conteudo.nodes('/conteudo/links/link') AS X(N);

    IF NOT EXISTS (SELECT 1 FROM @Passos)
        THROW 50001, N'O artigo deve possuir pelo menos um passo.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM @Secoes
        WHERE Ordem <= 0
           OR Tipo NOT IN
              ('ANTES_DE_COMECAR', 'SINTOMAS', 'CAUSAS', 'OBSERVACOES', 'AVISO', 'CONTEUDO', 'OUTRO')
           OR LTRIM(RTRIM(Conteudo)) = N''
    )
        THROW 50001, N'Uma ou mais secoes possuem dados invalidos.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM @Passos
        WHERE Ordem <= 0
           OR LTRIM(RTRIM(Titulo)) = N''
           OR LTRIM(RTRIM(Instrucao)) = N''
    )
        THROW 50001, N'Um ou mais passos possuem dados invalidos.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM @Links
        WHERE Ordem <= 0
           OR Url NOT LIKE N'https://%'
           OR LTRIM(RTRIM(Titulo)) = N''
           OR (PassoOrdem IS NOT NULL AND PassoOrdem NOT IN (SELECT Ordem FROM @Passos))
    )
        THROW 50001, N'Um ou mais links possuem dados invalidos.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        DELETE FROM portal.ArtigoLinks WHERE ArtigoId = @ArtigoId;
        DELETE FROM portal.ArtigoPassos WHERE ArtigoId = @ArtigoId;
        DELETE FROM portal.ArtigoSecoes WHERE ArtigoId = @ArtigoId;

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        SELECT
            @ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        FROM @Secoes;

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao,
            Aviso
        )
        SELECT
            @ArtigoId,
            Ordem,
            Titulo,
            Instrucao,
            Aviso
        FROM @Passos;

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            PassoId,
            Titulo,
            Url,
            Ordem
        )
        SELECT
            @ArtigoId,
            p.PassoId,
            l.Titulo,
            l.Url,
            l.Ordem
        FROM @Links AS l
        LEFT JOIN portal.ArtigoPassos AS p
            ON p.ArtigoId = @ArtigoId
           AND p.Ordem = l.PassoOrdem;

        UPDATE portal.Artigos
        SET
            AtualizadoPorId = @UsuarioAdminId,
            AtualizadoEm = SYSUTCDATETIME()
        WHERE ArtigoId = @ArtigoId
          AND VersaoLinha = @VersaoLinha;

        IF @@ROWCOUNT = 0
            THROW 50001, N'O artigo foi alterado por outra pessoa. A operacao foi cancelada.', 1;

        EXEC portal.sp_Interno_RegistrarVersaoArtigo
            @ArtigoId = @ArtigoId,
            @Motivo = N'Atualizacao das secoes, passos e links.',
            @UsuarioAdminId = @UsuarioAdminId;

        INSERT INTO portal.Auditoria
        (
            UsuarioAdminId,
            Acao,
            Entidade,
            RegistroId,
            DadosNovos
        )
        SELECT
            @UsuarioAdminId,
            N'ATUALIZAR_CONTEUDO',
            N'ARTIGO',
            CONVERT(NVARCHAR(100), @ArtigoId),
            N'Secoes=' + CONVERT(NVARCHAR(20), (SELECT COUNT(*) FROM @Secoes))
            + N'; Passos=' + CONVERT(NVARCHAR(20), (SELECT COUNT(*) FROM @Passos))
            + N'; Links=' + CONVERT(NVARCHAR(20), (SELECT COUNT(*) FROM @Links));

        COMMIT TRANSACTION;

        SELECT
            ArtigoId,
            NumeroVersaoAtual,
            VersaoLinha
        FROM portal.Artigos
        WHERE ArtigoId = @ArtigoId;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_AlterarStatusArtigo', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_AlterarStatusArtigo AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_AlterarStatusArtigo
    @ArtigoId INT,
    @StatusDestino VARCHAR(20),
    @UsuarioAdminId INT,
    @VersaoLinha VARBINARY(8)
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @StatusDestino NOT IN ('RASCUNHO', 'PUBLICADO', 'ARQUIVADO')
        THROW 50001, N'Status de destino invalido.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM portal.UsuariosAdmin
        WHERE UsuarioAdminId = @UsuarioAdminId
          AND Ativo = 1
          AND
          (
              Perfil = 'ADMINISTRADOR'
              OR (Perfil = 'PUBLICADOR' AND @StatusDestino IN ('RASCUNHO', 'PUBLICADO', 'ARQUIVADO'))
              OR (Perfil = 'EDITOR' AND @StatusDestino = 'RASCUNHO')
          )
    )
        THROW 50001, N'Usuario sem permissao para realizar essa alteracao de status.', 1;

    IF @StatusDestino = 'PUBLICADO'
       AND NOT EXISTS
       (
           SELECT 1
           FROM portal.ArtigoPassos
           WHERE ArtigoId = @ArtigoId
             AND Ativo = 1
       )
        THROW 50001, N'Nao e possivel publicar um artigo sem passos ativos.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE portal.Artigos
        SET
            Status = @StatusDestino,
            PublicadoEm = CASE
                WHEN @StatusDestino = 'PUBLICADO' THEN COALESCE(PublicadoEm, SYSUTCDATETIME())
                ELSE PublicadoEm
            END,
            PublicadoPorId = CASE
                WHEN @StatusDestino = 'PUBLICADO' THEN @UsuarioAdminId
                ELSE PublicadoPorId
            END,
            ArquivadoEm = CASE
                WHEN @StatusDestino = 'ARQUIVADO' THEN SYSUTCDATETIME()
                ELSE NULL
            END,
            AtualizadoPorId = @UsuarioAdminId,
            AtualizadoEm = SYSUTCDATETIME()
        WHERE ArtigoId = @ArtigoId
          AND VersaoLinha = @VersaoLinha;

        IF @@ROWCOUNT = 0
            THROW 50001, N'O artigo nao existe ou foi alterado por outra pessoa.', 1;

        DECLARE @MotivoAlteracaoStatus NVARCHAR(500) =
            N'Alteracao de status para ' + @StatusDestino + N'.';

        EXEC portal.sp_Interno_RegistrarVersaoArtigo
            @ArtigoId = @ArtigoId,
            @Motivo = @MotivoAlteracaoStatus,
            @UsuarioAdminId = @UsuarioAdminId;

        INSERT INTO portal.Auditoria
        (
            UsuarioAdminId,
            Acao,
            Entidade,
            RegistroId,
            DadosNovos
        )
        VALUES
        (
            @UsuarioAdminId,
            N'ALTERAR_STATUS',
            N'ARTIGO',
            CONVERT(NVARCHAR(100), @ArtigoId),
            N'Status=' + @StatusDestino
        );

        COMMIT TRANSACTION;

        SELECT
            ArtigoId,
            Status,
            PublicadoEm,
            ArquivadoEm,
            NumeroVersaoAtual,
            VersaoLinha
        FROM portal.Artigos
        WHERE ArtigoId = @ArtigoId;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_SalvarMidiaUrl', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_SalvarMidiaUrl AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_SalvarMidiaUrl
    @MidiaId INT = NULL,
    @ArtigoId INT,
    @Tipo VARCHAR(20),
    @Url NVARCHAR(2048),
    @TextoAlternativo NVARCHAR(500) = NULL,
    @Legenda NVARCHAR(1000) = NULL,
    @DuracaoSegundos INT = NULL,
    @Ordem INT = 1,
    @UsuarioAdminId INT,
    @VersaoLinha VARBINARY(8) = NULL
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM portal.UsuariosAdmin
        WHERE UsuarioAdminId = @UsuarioAdminId
          AND Ativo = 1
          AND Perfil IN ('EDITOR', 'PUBLICADOR', 'ADMINISTRADOR')
    )
        THROW 50001, N'Usuario sem permissao para editar midias.', 1;

    IF @Tipo NOT IN ('IMAGEM', 'VIDEO', 'ARQUIVO')
        THROW 50001, N'Tipo de midia invalido.', 1;

    IF @Url NOT LIKE N'https://%'
        THROW 50001, N'A URL da midia deve utilizar HTTPS.', 1;

    IF @Ordem <= 0 OR (@DuracaoSegundos IS NOT NULL AND @DuracaoSegundos < 0)
        THROW 50001, N'Ordem ou duracao invalida.', 1;

    IF NOT EXISTS (SELECT 1 FROM portal.Artigos WHERE ArtigoId = @ArtigoId)
        THROW 50001, N'Artigo nao encontrado.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @MidiaId IS NULL
        BEGIN
            INSERT INTO portal.Midias
            (
                ArtigoId,
                Tipo,
                Origem,
                Url,
                TextoAlternativo,
                Legenda,
                DuracaoSegundos,
                Ordem,
                CriadaPorId
            )
            VALUES
            (
                @ArtigoId,
                @Tipo,
                'URL',
                @Url,
                @TextoAlternativo,
                @Legenda,
                @DuracaoSegundos,
                @Ordem,
                @UsuarioAdminId
            );

            SET @MidiaId = CONVERT(INT, SCOPE_IDENTITY());
        END;
        ELSE
        BEGIN
            IF @VersaoLinha IS NULL
                THROW 50001, N'A versao da midia e obrigatoria para edicao.', 1;

            UPDATE portal.Midias
            SET
                Tipo = @Tipo,
                Origem = 'URL',
                Conteudo = NULL,
                Url = @Url,
                TextoAlternativo = @TextoAlternativo,
                Legenda = @Legenda,
                DuracaoSegundos = @DuracaoSegundos,
                Ordem = @Ordem,
                Ativa = 1,
                AtualizadaEm = SYSUTCDATETIME()
            WHERE MidiaId = @MidiaId
              AND ArtigoId = @ArtigoId
              AND VersaoLinha = @VersaoLinha;

            IF @@ROWCOUNT = 0
                THROW 50001, N'A midia nao existe ou foi alterada por outra pessoa.', 1;
        END;

        EXEC portal.sp_Interno_RegistrarVersaoArtigo
            @ArtigoId = @ArtigoId,
            @Motivo = N'Atualizacao de midia por URL.',
            @UsuarioAdminId = @UsuarioAdminId;

        INSERT INTO portal.Auditoria
        (
            UsuarioAdminId,
            Acao,
            Entidade,
            RegistroId,
            DadosNovos
        )
        VALUES
        (
            @UsuarioAdminId,
            N'SALVAR_MIDIA',
            N'MIDIA',
            CONVERT(NVARCHAR(100), @MidiaId),
            N'ArtigoId=' + CONVERT(NVARCHAR(20), @ArtigoId)
            + N'; Tipo=' + @Tipo
        );

        COMMIT TRANSACTION;

        SELECT
            MidiaId,
            ArtigoId,
            Tipo,
            Url,
            Ativa,
            VersaoLinha
        FROM portal.Midias
        WHERE MidiaId = @MidiaId;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

IF OBJECT_ID(N'portal.sp_Admin_DesativarMidia', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Admin_DesativarMidia AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Admin_DesativarMidia
    @MidiaId INT,
    @UsuarioAdminId INT,
    @VersaoLinha VARBINARY(8)
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM portal.UsuariosAdmin
        WHERE UsuarioAdminId = @UsuarioAdminId
          AND Ativo = 1
          AND Perfil IN ('EDITOR', 'PUBLICADOR', 'ADMINISTRADOR')
    )
        THROW 50001, N'Usuario sem permissao para desativar midias.', 1;

    DECLARE @ArtigoId INT;

    SELECT @ArtigoId = ArtigoId
    FROM portal.Midias
    WHERE MidiaId = @MidiaId;

    IF @ArtigoId IS NULL
        THROW 50001, N'Midia de artigo nao encontrada.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE portal.Midias
        SET
            Ativa = 0,
            AtualizadaEm = SYSUTCDATETIME()
        WHERE MidiaId = @MidiaId
          AND VersaoLinha = @VersaoLinha;

        IF @@ROWCOUNT = 0
            THROW 50001, N'A midia foi alterada por outra pessoa.', 1;

        EXEC portal.sp_Interno_RegistrarVersaoArtigo
            @ArtigoId = @ArtigoId,
            @Motivo = N'Desativacao de midia.',
            @UsuarioAdminId = @UsuarioAdminId;

        INSERT INTO portal.Auditoria
        (
            UsuarioAdminId,
            Acao,
            Entidade,
            RegistroId
        )
        VALUES
        (
            @UsuarioAdminId,
            N'DESATIVAR',
            N'MIDIA',
            CONVERT(NVARCHAR(100), @MidiaId)
        );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

IF OBJECT_ID(N'portal.sp_Autenticacao_ObterUsuarioPorLogin', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Autenticacao_ObterUsuarioPorLogin AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Autenticacao_ObterUsuarioPorLogin
    @LoginInstitucional NVARCHAR(150)
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        UsuarioAdminId,
        Nome,
        Email,
        LoginInstitucional,
        TipoAutenticacao,
        SenhaHash,
        Perfil,
        Ativo,
        UltimoAcessoEm,
        VersaoLinha
    FROM portal.UsuariosAdmin
    WHERE LoginInstitucional = @LoginInstitucional
      AND Ativo = 1;
END;
GO

IF OBJECT_ID(N'portal.sp_Autenticacao_RegistrarAcesso', N'P') IS NULL
    EXEC(N'CREATE PROCEDURE portal.sp_Autenticacao_RegistrarAcesso AS BEGIN SET NOCOUNT ON; END;');
GO

ALTER PROCEDURE portal.sp_Autenticacao_RegistrarAcesso
    @UsuarioAdminId INT
WITH EXECUTE AS OWNER
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE portal.UsuariosAdmin
    SET
        UltimoAcessoEm = SYSUTCDATETIME(),
        AtualizadoEm = SYSUTCDATETIME()
    WHERE UsuarioAdminId = @UsuarioAdminId
      AND Ativo = 1;

    IF @@ROWCOUNT = 0
        THROW 50001, N'Usuario ativo nao encontrado.', 1;
END;
GO

/* Funcoes de banco usadas futuramente pelas contas de servico da API. */
IF DATABASE_PRINCIPAL_ID(N'portal_publico_execucao') IS NULL
    CREATE ROLE portal_publico_execucao AUTHORIZATION dbo;
GO

IF DATABASE_PRINCIPAL_ID(N'portal_admin_execucao') IS NULL
    CREATE ROLE portal_admin_execucao AUTHORIZATION dbo;
GO

GRANT EXECUTE ON OBJECT::portal.sp_Publico_ListarSistemas TO portal_publico_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Publico_ListarCategorias TO portal_publico_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Publico_ListarArtigos TO portal_publico_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Publico_ObterArtigoPorSlug TO portal_publico_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Publico_RegistrarFeedback TO portal_publico_execucao;
GO

GRANT EXECUTE ON OBJECT::portal.sp_Publico_ListarSistemas TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Publico_ListarCategorias TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Publico_ListarArtigos TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Publico_ObterArtigoPorSlug TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Publico_RegistrarFeedback TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Admin_ListarArtigos TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Admin_ObterArtigo TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Admin_SalvarArtigo TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Admin_SalvarConteudoArtigo TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Admin_AlterarStatusArtigo TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Admin_SalvarMidiaUrl TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Admin_DesativarMidia TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Autenticacao_ObterUsuarioPorLogin TO portal_admin_execucao;
GRANT EXECUTE ON OBJECT::portal.sp_Autenticacao_RegistrarAcesso TO portal_admin_execucao;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM portal.VersoesBanco
    WHERE NumeroVersao = 3
)
BEGIN
    INSERT INTO portal.VersoesBanco
    (
        NumeroVersao,
        Descricao
    )
    VALUES
    (
        3,
        N'Procedures e funcoes de acesso para a API da Central de Ajuda.'
    );
END;
GO

PRINT N'PROCEDURES DA API CRIADAS OU ATUALIZADAS COM SUCESSO.';
PRINT N'NENHUM LOGIN FOI ADICIONADO AS FUNCOES DE ACESSO.';
GO

SELECT
    s.name AS Esquema,
    p.name AS ProcedureCriada
FROM sys.procedures AS p
INNER JOIN sys.schemas AS s ON s.schema_id = p.schema_id
WHERE s.name = N'portal'
  AND
  (
      p.name LIKE N'sp_Publico_%'
      OR p.name LIKE N'sp_Admin_%'
      OR p.name LIKE N'sp_Autenticacao_%'
      OR p.name LIKE N'sp_Interno_%'
  )
ORDER BY p.name;
GO

/*
 Exemplos SOMENTE PARA CONSULTA. Permanecem comentados de proposito.

 EXEC portal.sp_Publico_ListarSistemas;
 EXEC portal.sp_Publico_ListarArtigos @Pagina = 1, @TamanhoPagina = 20;
 EXEC portal.sp_Admin_ListarArtigos @Status = 'RASCUNHO';
*/
