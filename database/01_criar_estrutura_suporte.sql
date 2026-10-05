/*
===============================================================================
 CENTRAL DE AJUDA COPI - ESTRUTURA INICIAL DO BANCO
 Banco de destino : Suporte
 Versao do script : 1.0
 Compatibilidade  : Microsoft SQL Server 2014 (nivel 120)

 OBJETIVO
 Criar a estrutura relacional utilizada pelo portal publico e pelo futuro
 painel administrativo da Central de Ajuda.

 SEGURANCA DO SCRIPT
 - Trabalha explicitamente no banco [Suporte].
 - Interrompe se alguma tabela do projeto ja existir.
 - Executa tabelas, indices, view e dados dentro de uma transacao.
 - Em caso de erro, desfaz automaticamente esses objetos e dados.
 - O schema [portal] e criado antes da transacao para ser reconhecido durante
   a compilacao. Se houver erro posterior, ele podera permanecer vazio, o que
   e seguro e permite executar o arquivo corrigido novamente.
 - Nao altera outros bancos, logins, arquivos ou configuracoes do servidor.

 IMPORTANTE
 Execute este arquivo inteiro uma unica vez. Nao execute apenas trechos.
===============================================================================
*/

USE [Suporte];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/*
   Um schema funciona como uma pasta logica dentro do banco.
   Ele precisa existir em um lote anterior para que o SQL Server 2014 consiga
   compilar corretamente os comandos CREATE TABLE que utilizam [portal].
*/
IF SCHEMA_ID(N'portal') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [portal] AUTHORIZATION [dbo];');
END;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    /* Protecao adicional: confirma que a consulta esta no banco correto. */
    IF DB_NAME() <> N'Suporte'
    BEGIN
        RAISERROR(N'O banco atual nao e Suporte. A operacao foi cancelada.', 16, 1);
    END;

    /*
       Se alguma tabela principal ja existir, o script para sem modificar nada.
       Isso evita duplicidade caso o arquivo seja executado novamente.
    */
    IF OBJECT_ID(N'portal.VersoesBanco', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.Sistemas', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.Categorias', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.UsuariosAdmin', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.Artigos', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.ArtigoSecoes', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.ArtigoPassos', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.Midias', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.ArtigoLinks', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.ArtigoVersoes', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.Feedbacks', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.Auditoria', N'U') IS NOT NULL
       OR OBJECT_ID(N'portal.ConfiguracoesPortal', N'U') IS NOT NULL
    BEGIN
        RAISERROR(
            N'A estrutura portal ja existe total ou parcialmente. Nenhuma alteracao foi realizada.',
            16,
            1
        );
    END;

    /* 1. Controla quais versoes da estrutura foram aplicadas. */
    CREATE TABLE portal.VersoesBanco
    (
        VersaoBancoId INT IDENTITY(1,1) NOT NULL,
        NumeroVersao INT NOT NULL,
        Descricao NVARCHAR(500) NOT NULL,
        AplicadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_VersoesBanco_AplicadaEm DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_VersoesBanco
            PRIMARY KEY CLUSTERED (VersaoBancoId),

        CONSTRAINT UQ_VersoesBanco_NumeroVersao
            UNIQUE (NumeroVersao),

        CONSTRAINT CK_VersoesBanco_NumeroVersao
            CHECK (NumeroVersao > 0)
    );

    /* 2. Sistemas atendidos: PROCEC, Agenda Online, e-Cidadao etc. */
    CREATE TABLE portal.Sistemas
    (
        SistemaId INT IDENTITY(1,1) NOT NULL,
        Nome NVARCHAR(150) NOT NULL,
        Sigla NVARCHAR(30) NULL,
        Descricao NVARCHAR(500) NULL,
        OrdemExibicao INT NOT NULL
            CONSTRAINT DF_Sistemas_OrdemExibicao DEFAULT (0),
        Ativo BIT NOT NULL
            CONSTRAINT DF_Sistemas_Ativo DEFAULT (1),
        CriadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Sistemas_CriadoEm DEFAULT SYSUTCDATETIME(),
        AtualizadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Sistemas_AtualizadoEm DEFAULT SYSUTCDATETIME(),
        VersaoLinha ROWVERSION NOT NULL,

        CONSTRAINT PK_Sistemas
            PRIMARY KEY CLUSTERED (SistemaId),

        CONSTRAINT UQ_Sistemas_Nome
            UNIQUE (Nome),

        CONSTRAINT CK_Sistemas_OrdemExibicao
            CHECK (OrdemExibicao >= 0)
    );

    CREATE UNIQUE NONCLUSTERED INDEX UX_Sistemas_Sigla
        ON portal.Sistemas (Sigla)
        WHERE Sigla IS NOT NULL;

    /* 3. Categorias usadas para classificar os artigos. */
    CREATE TABLE portal.Categorias
    (
        CategoriaId INT IDENTITY(1,1) NOT NULL,
        Nome NVARCHAR(150) NOT NULL,
        Slug NVARCHAR(180) NOT NULL,
        Descricao NVARCHAR(500) NULL,
        OrdemExibicao INT NOT NULL
            CONSTRAINT DF_Categorias_OrdemExibicao DEFAULT (0),
        Ativa BIT NOT NULL
            CONSTRAINT DF_Categorias_Ativa DEFAULT (1),
        CriadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Categorias_CriadaEm DEFAULT SYSUTCDATETIME(),
        AtualizadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Categorias_AtualizadaEm DEFAULT SYSUTCDATETIME(),
        VersaoLinha ROWVERSION NOT NULL,

        CONSTRAINT PK_Categorias
            PRIMARY KEY CLUSTERED (CategoriaId),

        CONSTRAINT UQ_Categorias_Nome
            UNIQUE (Nome),

        CONSTRAINT UQ_Categorias_Slug
            UNIQUE (Slug),

        CONSTRAINT CK_Categorias_OrdemExibicao
            CHECK (OrdemExibicao >= 0)
    );

    /*
       4. Pessoas autorizadas a usar o painel administrativo.
       SenhaHash guardara somente um hash seguro caso a autenticacao local
       seja autorizada. Nunca devera receber senha em texto normal.
    */
    CREATE TABLE portal.UsuariosAdmin
    (
        UsuarioAdminId INT IDENTITY(1,1) NOT NULL,
        Nome NVARCHAR(150) NOT NULL,
        Email NVARCHAR(254) NULL,
        LoginInstitucional NVARCHAR(150) NOT NULL,
        TipoAutenticacao VARCHAR(20) NOT NULL
            CONSTRAINT DF_UsuariosAdmin_TipoAutenticacao DEFAULT ('PENDENTE'),
        SenhaHash NVARCHAR(500) NULL,
        Perfil VARCHAR(20) NOT NULL
            CONSTRAINT DF_UsuariosAdmin_Perfil DEFAULT ('EDITOR'),
        Ativo BIT NOT NULL
            CONSTRAINT DF_UsuariosAdmin_Ativo DEFAULT (1),
        UltimoAcessoEm DATETIME2(0) NULL,
        CriadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_UsuariosAdmin_CriadoEm DEFAULT SYSUTCDATETIME(),
        AtualizadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_UsuariosAdmin_AtualizadoEm DEFAULT SYSUTCDATETIME(),
        VersaoLinha ROWVERSION NOT NULL,

        CONSTRAINT PK_UsuariosAdmin
            PRIMARY KEY CLUSTERED (UsuarioAdminId),

        CONSTRAINT UQ_UsuariosAdmin_LoginInstitucional
            UNIQUE (LoginInstitucional),

        CONSTRAINT CK_UsuariosAdmin_TipoAutenticacao
            CHECK (TipoAutenticacao IN ('WINDOWS', 'LOCAL', 'PENDENTE')),

        CONSTRAINT CK_UsuariosAdmin_Perfil
            CHECK (Perfil IN ('EDITOR', 'PUBLICADOR', 'ADMINISTRADOR')),

        CONSTRAINT CK_UsuariosAdmin_Senha
            CHECK
            (
                (TipoAutenticacao = 'LOCAL' AND SenhaHash IS NOT NULL)
                OR
                (TipoAutenticacao IN ('WINDOWS', 'PENDENTE') AND SenhaHash IS NULL)
            )
    );

    CREATE UNIQUE NONCLUSTERED INDEX UX_UsuariosAdmin_Email
        ON portal.UsuariosAdmin (Email)
        WHERE Email IS NOT NULL;

    /* 5. Conteudo principal de cada orientacao. */
    CREATE TABLE portal.Artigos
    (
        ArtigoId INT IDENTITY(1,1) NOT NULL,
        SistemaId INT NOT NULL,
        CategoriaId INT NOT NULL,
        Titulo NVARCHAR(220) NOT NULL,
        Slug NVARCHAR(220) NOT NULL,
        Resumo NVARCHAR(1000) NOT NULL,
        PalavrasChave NVARCHAR(1000) NULL,
        TextoBuscaNormalizado NVARCHAR(2000) NULL,
        Status VARCHAR(20) NOT NULL
            CONSTRAINT DF_Artigos_Status DEFAULT ('RASCUNHO'),
        Destaque BIT NOT NULL
            CONSTRAINT DF_Artigos_Destaque DEFAULT (0),
        OrdemExibicao INT NOT NULL
            CONSTRAINT DF_Artigos_OrdemExibicao DEFAULT (0),
        SeoTitulo NVARCHAR(70) NULL,
        SeoDescricao NVARCHAR(170) NULL,
        NumeroVersaoAtual INT NOT NULL
            CONSTRAINT DF_Artigos_NumeroVersaoAtual DEFAULT (1),
        CriadoPorId INT NULL,
        AtualizadoPorId INT NULL,
        PublicadoPorId INT NULL,
        CriadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Artigos_CriadoEm DEFAULT SYSUTCDATETIME(),
        AtualizadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Artigos_AtualizadoEm DEFAULT SYSUTCDATETIME(),
        PublicadoEm DATETIME2(0) NULL,
        ArquivadoEm DATETIME2(0) NULL,
        VersaoLinha ROWVERSION NOT NULL,

        CONSTRAINT PK_Artigos
            PRIMARY KEY CLUSTERED (ArtigoId),

        CONSTRAINT UQ_Artigos_Slug
            UNIQUE (Slug),

        CONSTRAINT FK_Artigos_Sistemas
            FOREIGN KEY (SistemaId)
            REFERENCES portal.Sistemas (SistemaId),

        CONSTRAINT FK_Artigos_Categorias
            FOREIGN KEY (CategoriaId)
            REFERENCES portal.Categorias (CategoriaId),

        CONSTRAINT FK_Artigos_CriadoPor
            FOREIGN KEY (CriadoPorId)
            REFERENCES portal.UsuariosAdmin (UsuarioAdminId),

        CONSTRAINT FK_Artigos_AtualizadoPor
            FOREIGN KEY (AtualizadoPorId)
            REFERENCES portal.UsuariosAdmin (UsuarioAdminId),

        CONSTRAINT FK_Artigos_PublicadoPor
            FOREIGN KEY (PublicadoPorId)
            REFERENCES portal.UsuariosAdmin (UsuarioAdminId),

        CONSTRAINT CK_Artigos_Status
            CHECK (Status IN ('RASCUNHO', 'PUBLICADO', 'ARQUIVADO')),

        CONSTRAINT CK_Artigos_OrdemExibicao
            CHECK (OrdemExibicao >= 0),

        CONSTRAINT CK_Artigos_NumeroVersaoAtual
            CHECK (NumeroVersaoAtual > 0),

        CONSTRAINT CK_Artigos_Publicacao
            CHECK (Status <> 'PUBLICADO' OR PublicadoEm IS NOT NULL)
    );

    CREATE NONCLUSTERED INDEX IX_Artigos_Status
        ON portal.Artigos (Status, Destaque, OrdemExibicao)
        INCLUDE (SistemaId, CategoriaId, Titulo, Slug, AtualizadoEm);

    CREATE NONCLUSTERED INDEX IX_Artigos_Sistema
        ON portal.Artigos (SistemaId, Status)
        INCLUDE (CategoriaId, Titulo, Slug);

    CREATE NONCLUSTERED INDEX IX_Artigos_Categoria
        ON portal.Artigos (CategoriaId, Status)
        INCLUDE (SistemaId, Titulo, Slug);

    /* 6. Blocos complementares: causas, sintomas, avisos etc. */
    CREATE TABLE portal.ArtigoSecoes
    (
        SecaoId INT IDENTITY(1,1) NOT NULL,
        ArtigoId INT NOT NULL,
        Tipo VARCHAR(30) NOT NULL,
        Titulo NVARCHAR(200) NULL,
        Conteudo NVARCHAR(MAX) NOT NULL,
        Ordem INT NOT NULL,
        IniciaRecolhida BIT NOT NULL
            CONSTRAINT DF_ArtigoSecoes_IniciaRecolhida DEFAULT (0),
        Ativa BIT NOT NULL
            CONSTRAINT DF_ArtigoSecoes_Ativa DEFAULT (1),
        CriadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_ArtigoSecoes_CriadaEm DEFAULT SYSUTCDATETIME(),
        AtualizadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_ArtigoSecoes_AtualizadaEm DEFAULT SYSUTCDATETIME(),
        VersaoLinha ROWVERSION NOT NULL,

        CONSTRAINT PK_ArtigoSecoes
            PRIMARY KEY CLUSTERED (SecaoId),

        CONSTRAINT FK_ArtigoSecoes_Artigos
            FOREIGN KEY (ArtigoId)
            REFERENCES portal.Artigos (ArtigoId),

        CONSTRAINT UQ_ArtigoSecoes_Artigo_Ordem
            UNIQUE (ArtigoId, Ordem),

        CONSTRAINT CK_ArtigoSecoes_Tipo
            CHECK
            (
                Tipo IN
                (
                    'ANTES_DE_COMECAR',
                    'SINTOMAS',
                    'CAUSAS',
                    'OBSERVACOES',
                    'AVISO',
                    'CONTEUDO',
                    'OUTRO'
                )
            ),

        CONSTRAINT CK_ArtigoSecoes_Ordem
            CHECK (Ordem > 0)
    );

    /* 7. Passos ordenados da solucao. */
    CREATE TABLE portal.ArtigoPassos
    (
        PassoId INT IDENTITY(1,1) NOT NULL,
        ArtigoId INT NOT NULL,
        Ordem INT NOT NULL,
        Titulo NVARCHAR(200) NOT NULL,
        Instrucao NVARCHAR(MAX) NOT NULL,
        Aviso NVARCHAR(1000) NULL,
        Ativo BIT NOT NULL
            CONSTRAINT DF_ArtigoPassos_Ativo DEFAULT (1),
        CriadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_ArtigoPassos_CriadoEm DEFAULT SYSUTCDATETIME(),
        AtualizadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_ArtigoPassos_AtualizadoEm DEFAULT SYSUTCDATETIME(),
        VersaoLinha ROWVERSION NOT NULL,

        CONSTRAINT PK_ArtigoPassos
            PRIMARY KEY CLUSTERED (PassoId),

        CONSTRAINT FK_ArtigoPassos_Artigos
            FOREIGN KEY (ArtigoId)
            REFERENCES portal.Artigos (ArtigoId),

        CONSTRAINT UQ_ArtigoPassos_Artigo_Ordem
            UNIQUE (ArtigoId, Ordem),

        CONSTRAINT UQ_ArtigoPassos_Artigo_Passo
            UNIQUE (ArtigoId, PassoId),

        CONSTRAINT CK_ArtigoPassos_Ordem
            CHECK (Ordem > 0)
    );

    /*
       8. Imagens, videos e arquivos.
       - Uma midia pertence exatamente a artigo, secao ou passo.
       - Conteudo binario e limitado a imagens de ate 5 MB.
       - Videos devem usar URL HTTPS e nao ser gravados como binario.
    */
    CREATE TABLE portal.Midias
    (
        MidiaId INT IDENTITY(1,1) NOT NULL,
        ArtigoId INT NULL,
        SecaoId INT NULL,
        PassoId INT NULL,
        Tipo VARCHAR(20) NOT NULL,
        Origem VARCHAR(20) NOT NULL,
        NomeOriginal NVARCHAR(260) NULL,
        MimeType NVARCHAR(100) NULL,
        Conteudo VARBINARY(MAX) NULL,
        Url NVARCHAR(2048) NULL,
        TamanhoBytes BIGINT NULL,
        TextoAlternativo NVARCHAR(500) NULL,
        Legenda NVARCHAR(1000) NULL,
        DuracaoSegundos INT NULL,
        Ordem INT NOT NULL
            CONSTRAINT DF_Midias_Ordem DEFAULT (1),
        Ativa BIT NOT NULL
            CONSTRAINT DF_Midias_Ativa DEFAULT (1),
        CriadaPorId INT NULL,
        CriadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Midias_CriadaEm DEFAULT SYSUTCDATETIME(),
        AtualizadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Midias_AtualizadaEm DEFAULT SYSUTCDATETIME(),
        VersaoLinha ROWVERSION NOT NULL,

        CONSTRAINT PK_Midias
            PRIMARY KEY CLUSTERED (MidiaId),

        CONSTRAINT FK_Midias_Artigos
            FOREIGN KEY (ArtigoId)
            REFERENCES portal.Artigos (ArtigoId),

        CONSTRAINT FK_Midias_Secoes
            FOREIGN KEY (SecaoId)
            REFERENCES portal.ArtigoSecoes (SecaoId),

        CONSTRAINT FK_Midias_Passos
            FOREIGN KEY (PassoId)
            REFERENCES portal.ArtigoPassos (PassoId),

        CONSTRAINT FK_Midias_CriadaPor
            FOREIGN KEY (CriadaPorId)
            REFERENCES portal.UsuariosAdmin (UsuarioAdminId),

        CONSTRAINT CK_Midias_Tipo
            CHECK (Tipo IN ('IMAGEM', 'VIDEO', 'ARQUIVO')),

        CONSTRAINT CK_Midias_Origem
            CHECK (Origem IN ('BANCO', 'URL')),

        CONSTRAINT CK_Midias_UmVinculo
            CHECK
            (
                (CASE WHEN ArtigoId IS NULL THEN 0 ELSE 1 END)
                + (CASE WHEN SecaoId IS NULL THEN 0 ELSE 1 END)
                + (CASE WHEN PassoId IS NULL THEN 0 ELSE 1 END)
                = 1
            ),

        CONSTRAINT CK_Midias_ConteudoOuUrl
            CHECK
            (
                (Origem = 'BANCO' AND Conteudo IS NOT NULL AND Url IS NULL)
                OR
                (Origem = 'URL' AND Conteudo IS NULL AND Url IS NOT NULL)
            ),

        CONSTRAINT CK_Midias_BinarioSomenteImagem
            CHECK (Origem <> 'BANCO' OR Tipo = 'IMAGEM'),

        CONSTRAINT CK_Midias_TamanhoConteudo
            CHECK (Conteudo IS NULL OR DATALENGTH(Conteudo) <= 5242880),

        CONSTRAINT CK_Midias_UrlSegura
            CHECK (Url IS NULL OR Url LIKE N'https://%'),

        CONSTRAINT CK_Midias_TamanhoBytes
            CHECK (TamanhoBytes IS NULL OR TamanhoBytes >= 0),

        CONSTRAINT CK_Midias_DuracaoSegundos
            CHECK (DuracaoSegundos IS NULL OR DuracaoSegundos >= 0),

        CONSTRAINT CK_Midias_Ordem
            CHECK (Ordem > 0)
    );

    CREATE NONCLUSTERED INDEX IX_Midias_Artigo
        ON portal.Midias (ArtigoId, Ordem)
        WHERE ArtigoId IS NOT NULL;

    CREATE NONCLUSTERED INDEX IX_Midias_Secao
        ON portal.Midias (SecaoId, Ordem)
        WHERE SecaoId IS NOT NULL;

    CREATE NONCLUSTERED INDEX IX_Midias_Passo
        ON portal.Midias (PassoId, Ordem)
        WHERE PassoId IS NOT NULL;

    /* 9. Links oficiais relacionados a um artigo ou passo especifico. */
    CREATE TABLE portal.ArtigoLinks
    (
        LinkId INT IDENTITY(1,1) NOT NULL,
        ArtigoId INT NOT NULL,
        PassoId INT NULL,
        Titulo NVARCHAR(200) NOT NULL,
        Url NVARCHAR(2048) NOT NULL,
        Ordem INT NOT NULL
            CONSTRAINT DF_ArtigoLinks_Ordem DEFAULT (1),
        Ativo BIT NOT NULL
            CONSTRAINT DF_ArtigoLinks_Ativo DEFAULT (1),
        CriadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_ArtigoLinks_CriadoEm DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_ArtigoLinks
            PRIMARY KEY CLUSTERED (LinkId),

        CONSTRAINT FK_ArtigoLinks_Artigos
            FOREIGN KEY (ArtigoId)
            REFERENCES portal.Artigos (ArtigoId),

        CONSTRAINT FK_ArtigoLinks_Artigo_Passo
            FOREIGN KEY (ArtigoId, PassoId)
            REFERENCES portal.ArtigoPassos (ArtigoId, PassoId),

        CONSTRAINT CK_ArtigoLinks_UrlSegura
            CHECK (Url LIKE N'https://%'),

        CONSTRAINT CK_ArtigoLinks_Ordem
            CHECK (Ordem > 0)
    );

    CREATE NONCLUSTERED INDEX IX_ArtigoLinks_Artigo
        ON portal.ArtigoLinks (ArtigoId, Ordem);

    CREATE NONCLUSTERED INDEX IX_ArtigoLinks_Passo
        ON portal.ArtigoLinks (PassoId, Ordem)
        WHERE PassoId IS NOT NULL;

    /* 10. Copias das versoes anteriores dos artigos. */
    CREATE TABLE portal.ArtigoVersoes
    (
        ArtigoVersaoId BIGINT IDENTITY(1,1) NOT NULL,
        ArtigoId INT NOT NULL,
        NumeroVersao INT NOT NULL,
        ConteudoSnapshot NVARCHAR(MAX) NOT NULL,
        Motivo NVARCHAR(500) NULL,
        CriadaPorId INT NULL,
        CriadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_ArtigoVersoes_CriadaEm DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_ArtigoVersoes
            PRIMARY KEY CLUSTERED (ArtigoVersaoId),

        CONSTRAINT FK_ArtigoVersoes_Artigos
            FOREIGN KEY (ArtigoId)
            REFERENCES portal.Artigos (ArtigoId),

        CONSTRAINT FK_ArtigoVersoes_CriadaPor
            FOREIGN KEY (CriadaPorId)
            REFERENCES portal.UsuariosAdmin (UsuarioAdminId),

        CONSTRAINT UQ_ArtigoVersoes_Artigo_Numero
            UNIQUE (ArtigoId, NumeroVersao),

        CONSTRAINT CK_ArtigoVersoes_NumeroVersao
            CHECK (NumeroVersao > 0)
    );

    /* 11. Respostas anonimas sobre a utilidade dos artigos. */
    CREATE TABLE portal.Feedbacks
    (
        FeedbackId BIGINT IDENTITY(1,1) NOT NULL,
        ArtigoId INT NOT NULL,
        Resolvido BIT NOT NULL,
        Origem NVARCHAR(50) NULL,
        Dispositivo NVARCHAR(30) NULL,
        CriadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Feedbacks_CriadoEm DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_Feedbacks
            PRIMARY KEY CLUSTERED (FeedbackId),

        CONSTRAINT FK_Feedbacks_Artigos
            FOREIGN KEY (ArtigoId)
            REFERENCES portal.Artigos (ArtigoId),

        CONSTRAINT CK_Feedbacks_Dispositivo
            CHECK
            (
                Dispositivo IS NULL
                OR Dispositivo IN ('DESKTOP', 'MOBILE', 'TABLET', 'OUTRO')
            )
    );

    CREATE NONCLUSTERED INDEX IX_Feedbacks_Artigo_Data
        ON portal.Feedbacks (ArtigoId, CriadoEm)
        INCLUDE (Resolvido);

    /* 12. Registro de operacoes realizadas no painel administrativo. */
    CREATE TABLE portal.Auditoria
    (
        AuditoriaId BIGINT IDENTITY(1,1) NOT NULL,
        UsuarioAdminId INT NULL,
        Acao NVARCHAR(50) NOT NULL,
        Entidade NVARCHAR(100) NOT NULL,
        RegistroId NVARCHAR(100) NULL,
        DadosAnteriores NVARCHAR(MAX) NULL,
        DadosNovos NVARCHAR(MAX) NULL,
        EnderecoIp NVARCHAR(45) NULL,
        CriadoEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_Auditoria_CriadoEm DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_Auditoria
            PRIMARY KEY CLUSTERED (AuditoriaId),

        CONSTRAINT FK_Auditoria_UsuariosAdmin
            FOREIGN KEY (UsuarioAdminId)
            REFERENCES portal.UsuariosAdmin (UsuarioAdminId)
    );

    CREATE NONCLUSTERED INDEX IX_Auditoria_Data
        ON portal.Auditoria (CriadoEm);

    CREATE NONCLUSTERED INDEX IX_Auditoria_Usuario_Data
        ON portal.Auditoria (UsuarioAdminId, CriadoEm)
        WHERE UsuarioAdminId IS NOT NULL;

    CREATE NONCLUSTERED INDEX IX_Auditoria_Entidade_Registro
        ON portal.Auditoria (Entidade, RegistroId, CriadoEm);

    /* 13. Opcoes editaveis do portal que nao exigem mudanca de codigo. */
    CREATE TABLE portal.ConfiguracoesPortal
    (
        Chave NVARCHAR(100) NOT NULL,
        Valor NVARCHAR(MAX) NULL,
        Descricao NVARCHAR(500) NULL,
        Publica BIT NOT NULL
            CONSTRAINT DF_ConfiguracoesPortal_Publica DEFAULT (0),
        AtualizadaPorId INT NULL,
        AtualizadaEm DATETIME2(0) NOT NULL
            CONSTRAINT DF_ConfiguracoesPortal_AtualizadaEm DEFAULT SYSUTCDATETIME(),
        VersaoLinha ROWVERSION NOT NULL,

        CONSTRAINT PK_ConfiguracoesPortal
            PRIMARY KEY CLUSTERED (Chave),

        CONSTRAINT FK_ConfiguracoesPortal_AtualizadaPor
            FOREIGN KEY (AtualizadaPorId)
            REFERENCES portal.UsuariosAdmin (UsuarioAdminId)
    );

    /*
       A view abaixo entrega somente artigos publicados ao portal publico.
       CREATE VIEW precisa iniciar seu proprio lote, por isso usamos EXEC.
    */
    EXEC(N'
        CREATE VIEW portal.vw_ArtigosPublicados
        AS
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
                s.SistemaId,
                s.Nome AS SistemaNome,
                s.Sigla AS SistemaSigla,
                c.CategoriaId,
                c.Nome AS CategoriaNome,
                c.Slug AS CategoriaSlug
            FROM portal.Artigos AS a
            INNER JOIN portal.Sistemas AS s
                ON s.SistemaId = a.SistemaId
            INNER JOIN portal.Categorias AS c
                ON c.CategoriaId = a.CategoriaId
            WHERE a.Status = ''PUBLICADO'';
    ');

    /* Dados iniciais dos sistemas. Podem ser editados depois pelo painel. */
    INSERT INTO portal.Sistemas
    (
        Nome,
        Sigla,
        Descricao,
        OrdemExibicao
    )
    VALUES
        (N'PROCEC', N'PROCEC', N'Processos e protocolos eletrônicos.', 1),
        (N'Agenda Online', N'AGENDA', N'Agendamentos de serviços.', 2),
        (N'e-Cidadão', N'ECIDADAO', N'Cadastro e identificação do cidadão.', 3),
        (N'Nota Curitibana', N'NOTA', N'Serviços relacionados à Nota Curitibana.', 4),
        (N'Orientações Gerais', N'GERAL', N'Orientações que atendem mais de um sistema.', 5);

    /* Categorias iniciais. */
    INSERT INTO portal.Categorias
    (
        Nome,
        Slug,
        Descricao,
        OrdemExibicao
    )
    VALUES
        (N'Acesso e login', N'acesso-e-login', N'Problemas para entrar ou permanecer conectado.', 1),
        (N'Cadastro', N'cadastro', N'Criação e atualização de cadastros.', 2),
        (N'Documentos', N'documentos', N'Envio, formato e consulta de documentos.', 3),
        (N'Assinatura digital', N'assinatura-digital', N'Assinaturas e validações digitais.', 4),
        (N'Protocolos', N'protocolos', N'Criação, consulta e andamento de protocolos.', 5),
        (N'Erros técnicos', N'erros-tecnicos', N'Falhas, mensagens de erro e indisponibilidades.', 6),
        (N'Prazos', N'prazos', N'Prazos de envio, resposta e atendimento.', 7),
        (N'Orientações gerais', N'orientacoes-gerais', N'Informações gerais de utilização.', 8);

    /* Configuracoes iniciais sem dados pessoais ou credenciais. */
    INSERT INTO portal.ConfiguracoesPortal
    (
        Chave,
        Valor,
        Descricao,
        Publica
    )
    VALUES
        (N'portal.nome', N'Central de Ajuda COPI', N'Nome apresentado no portal.', 1),
        (N'portal.feedbackAtivo', N'1', N'Ativa a pergunta se o artigo resolveu o problema.', 1),
        (N'portal.quantidadeDestaques', N'6', N'Quantidade maxima de artigos em destaque na pagina inicial.', 1);

    /* Registra que a versao inicial foi aplicada. */
    INSERT INTO portal.VersoesBanco
    (
        NumeroVersao,
        Descricao
    )
    VALUES
    (
        1,
        N'Estrutura inicial da Central de Ajuda COPI.'
    );

    /* Validacao interna antes de confirmar a transacao. */
    IF
    (
        SELECT COUNT(*)
        FROM sys.tables
        WHERE schema_id = SCHEMA_ID(N'portal')
    ) <> 13
    BEGIN
        RAISERROR(
            N'A quantidade de tabelas criadas e diferente do esperado. A operacao sera desfeita.',
            16,
            1
        );
    END;

    COMMIT TRANSACTION;

    PRINT N'ESTRUTURA CRIADA COM SUCESSO NO BANCO SUPORTE.';
END TRY
BEGIN CATCH
    DECLARE @NumeroErroCapturado INT = ERROR_NUMBER();
    DECLARE @LinhaErroCapturada INT = ERROR_LINE();
    DECLARE @MensagemErroCapturada NVARCHAR(4000) = ERROR_MESSAGE();

    IF XACT_STATE() <> 0
    BEGIN
        ROLLBACK TRANSACTION;
    END;

    /*
       Uma reexecucao sobre a estrutura completa e tratada como informacao.
       Estruturas parciais e demais erros continuam sendo reportados como falha.
    */
    IF @NumeroErroCapturado = 50000
       AND @MensagemErroCapturada LIKE N'A estrutura portal ja existe%'
       AND
       (
           SELECT COUNT(*)
           FROM sys.tables
           WHERE schema_id = SCHEMA_ID(N'portal')
       ) = 13
       AND OBJECT_ID(N'portal.vw_ArtigosPublicados', N'V') IS NOT NULL
    BEGIN
        PRINT N'A estrutura portal ja esta instalada. Nenhuma alteracao foi necessaria.';
    END;
    ELSE
    BEGIN
        SELECT
            @NumeroErroCapturado AS NumeroErro,
            @LinhaErroCapturada AS LinhaErro,
            @MensagemErroCapturada AS MensagemErro;

        RAISERROR(N'Falha ao criar a estrutura. Todas as alteracoes desta execucao foram desfeitas.', 16, 1);
    END;
END CATCH;
GO

/*
   Resultado final para conferencia.
   Esta parte executa somente se a estrutura tiver sido criada com sucesso.
*/
SELECT
    s.name AS Esquema,
    t.name AS Tabela,
    SUM(CASE WHEN p.index_id IN (0, 1) THEN p.rows ELSE 0 END) AS Registros
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON s.schema_id = t.schema_id
LEFT JOIN sys.partitions AS p
    ON p.object_id = t.object_id
WHERE s.name = N'portal'
GROUP BY
    s.name,
    t.name
ORDER BY
    t.name;
GO

SELECT
    NumeroVersao,
    Descricao,
    AplicadaEm
FROM portal.VersoesBanco
ORDER BY NumeroVersao;
GO
