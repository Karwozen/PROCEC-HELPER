/*
===============================================================================
 CENTRAL DE AJUDA COPI - CARGA INICIAL PARA HOMOLOGACAO
 Banco de destino : Suporte
 Versao do script : 1.0
 Compatibilidade  : Microsoft SQL Server 2014 (nivel 120)

 CONTEUDO DESTA CARGA
 - 29 artigos consolidados do prototipo da Central de Ajuda.
 - 119 passos de orientacao.
 - 110 secoes complementares.
 - 54 links oficiais.
 - 0 midias: imagens e videos serao adicionados posteriormente pelo painel.

 SEGURANCA
 - Todos os artigos entram como RASCUNHO e nao aparecem na view publica.
 - Toda a carga e executada dentro de uma unica transacao.
 - Em caso de erro, o SQL Server desfaz toda a carga.
 - A reexecucao completa apenas informa que os artigos ja foram importados.
 - Uma carga parcial e interrompida para evitar duplicidades.
 - O script nao exclui nem altera artigos existentes.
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
BEGIN
    RAISERROR(N'A estrutura portal nao foi localizada. Execute e valide os arquivos 01 e 02 antes desta carga.', 16, 1);
    RETURN;
END;
GO

DECLARE @SlugsImportacao TABLE
(
    Slug NVARCHAR(220) NOT NULL PRIMARY KEY
);

INSERT INTO @SlugsImportacao (Slug)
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

DECLARE @QuantidadeExistente INT;

SELECT @QuantidadeExistente = COUNT(*)
FROM portal.Artigos AS a
INNER JOIN @SlugsImportacao AS i
    ON i.Slug = a.Slug;

BEGIN TRY
    IF @QuantidadeExistente > 0 AND @QuantidadeExistente < 29
    BEGIN
        RAISERROR(
            N'Foi encontrada uma importacao parcial. Nenhuma alteracao foi realizada. Execute o arquivo 04 para identificar o que esta faltando.',
            16,
            1
        );
    END;

    IF @QuantidadeExistente = 29
    BEGIN
        PRINT N'OS 29 ARTIGOS DESTA CARGA JA ESTAO NO BANCO. NENHUMA ALTERACAO FOI NECESSARIA.';
    END;
    ELSE
    BEGIN
        BEGIN TRANSACTION;

        /*
           Acrescenta somente as categorias especificas que ainda nao existem.
           As categorias iniciais criadas pelo arquivo 01 sao preservadas.
        */
        INSERT INTO portal.Categorias
        (
            Nome,
            Slug,
            Descricao,
            OrdemExibicao
        )
        SELECT
            v.Nome,
            v.Slug,
            N'Categoria importada do prototipo consolidado da Central de Ajuda.',
            v.OrdemExibicao
        FROM
        (
            VALUES
                (N'Acesso', N'acesso', 101),
                (N'Acesso e cadastro', N'acesso-e-cadastro', 102),
                (N'Agendamentos', N'agendamentos', 103),
                (N'Anexos', N'anexos', 104),
                (N'Atendimento', N'atendimento', 105),
                (N'Atualização cadastral', N'atualizacao-cadastral', 106),
                (N'Cadastro', N'cadastro', 107),
                (N'Cadastro e participação', N'cadastro-e-participacao', 108),
                (N'Cancelamento', N'cancelamento', 109),
                (N'Competência de atendimento', N'competencia-de-atendimento', 110),
                (N'Complementação', N'complementacao', 111),
                (N'Consulta de notas', N'consulta-de-notas', 112),
                (N'Créditos', N'creditos', 113),
                (N'E-mail e autenticação', N'e-mail-e-autenticacao', 114),
                (N'Erros técnicos', N'erros-tecnicos', 115),
                (N'Instabilidade', N'instabilidade', 116),
                (N'Inteiro teor', N'inteiro-teor', 117),
                (N'Notificações', N'notificacoes', 118),
                (N'Preenchimento', N'preenchimento', 119),
                (N'Programa', N'programa', 120),
                (N'Protocolos', N'protocolos', 121),
                (N'Resgate de créditos', N'resgate-de-creditos', 122),
                (N'Sessão', N'sessao', 123),
                (N'Visualização', N'visualizacao', 124)
        ) AS v (Nome, Slug, OrdemExibicao)
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM portal.Categorias AS c
            WHERE c.Nome = v.Nome
        );


        /* Artigo 1 de 29: CPF, CNPJ ou cadastro não encontrado */
        DECLARE @SistemaId001 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'GERAL'
        );

        DECLARE @CategoriaId001 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Cadastro'
        );

        IF @SistemaId001 IS NULL OR @CategoriaId001 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 1.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId001,
            @CategoriaId001,
            N'CPF, CNPJ ou cadastro não encontrado',
            N'cadastro-nao-encontrado',
            N'O sistema informa que o documento ou cadastro não foi localizado, ou que há divergência nos dados.',
            N'Cadastro não encontrado; CPF ou CNPJ não localizado; Erro de digitação; Cadastro ainda não existente na base usada pelo sistema; Nome ou data de nascimento diferente do cadastro oficial',
            LEFT(N'CPF, CNPJ ou cadastro não encontrado O sistema informa que o documento ou cadastro não foi localizado, ou que há divergência nos dados. Cadastro não encontrado CPF ou CNPJ não localizado Erro de digitação Cadastro ainda não existente na base usada pelo sistema Nome ou data de nascimento diferente do cadastro oficial', 2000),
            'RASCUNHO',
            1,
            1,
            LEFT(N'CPF, CNPJ ou cadastro não encontrado', 70),
            LEFT(N'O sistema informa que o documento ou cadastro não foi localizado, ou que há divergência nos dados.', 170)
        );

        DECLARE @ArtigoId001 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId001, 'SINTOMAS', N'Sintomas comuns', N'Cadastro não encontrado
CPF ou CNPJ não localizado', 1, 0),
            (@ArtigoId001, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Cadastro não encontrado, CPF ou CNPJ não localizado, Dados divergentes. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId001, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Erro de digitação
Cadastro ainda não existente na base usada pelo sistema
Nome ou data de nascimento diferente do cadastro oficial', 3, 1),
            (@ArtigoId001, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Procure o atendimento oficial quando os dados estiverem corretos e o cadastro continuar não localizado; a correção pode depender de análise interna.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId001, 1, N'Passo 1', N'Confira o CPF ou CNPJ e digite somente os números, se o campo solicitar.'),
            (@ArtigoId001, 2, N'Passo 2', N'No e-Cidadão, confira se nome completo, data de nascimento e e-mail correspondem ao cadastro oficial.'),
            (@ArtigoId001, 3, N'Passo 3', N'Feche a sessão, entre novamente e repita a consulta.'),
            (@ArtigoId001, 4, N'Passo 4', N'Se a mensagem continuar, use um canal oficial para solicitar análise cadastral. Não publique documentos ou dados pessoais no site de ajuda.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId001, N'e-Cidadão — Cadastro Único no Município', N'https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787', 1),
            (@ArtigoId001, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId001,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"CPF, CNPJ ou cadastro não encontrado","slug":"cadastro-nao-encontrado","sistema":"Geral","categoria":"Cadastro","resumo":"O sistema informa que o documento ou cadastro não foi localizado, ou que há divergência nos dados.","sintomas":["Cadastro não encontrado","CPF ou CNPJ não localizado"],"antesDeComecar":"Verifique se o seu caso corresponde a: Cadastro não encontrado, CPF ou CNPJ não localizado, Dados divergentes. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Confira o CPF ou CNPJ e digite somente os números, se o campo solicitar.","No e-Cidadão, confira se nome completo, data de nascimento e e-mail correspondem ao cadastro oficial.","Feche a sessão, entre novamente e repita a consulta.","Se a mensagem continuar, use um canal oficial para solicitar análise cadastral. Não publique documentos ou dados pessoais no site de ajuda."],"causas":["Erro de digitação","Cadastro ainda não existente na base usada pelo sistema","Nome ou data de nascimento diferente do cadastro oficial"],"atendimento":["Procure o atendimento oficial quando os dados estiverem corretos e o cadastro continuar não localizado; a correção pode depender de análise interna.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"e-Cidadão — Cadastro Único no Município","url":"https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787"},{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 2 de 29: Quando falar com a unidade responsável pelo serviço */
        DECLARE @SistemaId002 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'GERAL'
        );

        DECLARE @CategoriaId002 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Competência de atendimento'
        );

        IF @SistemaId002 IS NULL OR @CategoriaId002 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 2.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId002,
            @CategoriaId002,
            N'Quando falar com a unidade responsável pelo serviço',
            N'encaminhar-setor-responsavel',
            N'A COPI presta suporte ao funcionamento dos sistemas, mas prazos, decisões, tributos e análise de documentos pertencem à unidade responsável pelo serviço.',
            N'Dúvida sobre prazo; Discordância de decisão; A solicitação não é uma falha técnica do sistema',
            LEFT(N'Quando falar com a unidade responsável pelo serviço A COPI presta suporte ao funcionamento dos sistemas, mas prazos, decisões, tributos e análise de documentos pertencem à unidade responsável pelo serviço. Dúvida sobre prazo Discordância de decisão A solicitação não é uma falha técnica do sistema', 2000),
            'RASCUNHO',
            1,
            2,
            LEFT(N'Quando falar com a unidade responsável pelo serviço', 70),
            LEFT(N'A COPI presta suporte ao funcionamento dos sistemas, mas prazos, decisões, tributos e análise de documentos pertencem à unidade responsável pelo serviço.', 170)
        );

        DECLARE @ArtigoId002 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId002, 'SINTOMAS', N'Sintomas comuns', N'Dúvida sobre prazo
Discordância de decisão', 1, 0),
            (@ArtigoId002, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Dúvida sobre prazo, Discordância de decisão, Análise de documento, Cálculo ou regra tributária. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId002, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'A solicitação não é uma falha técnica do sistema', 3, 1),
            (@ArtigoId002, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Procure a COPI quando houver erro de acesso, cadastro, carregamento, anexação ou funcionamento do sistema.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId002, 1, N'Passo 1', N'Consulte a página oficial do serviço no portal da Prefeitura.'),
            (@ArtigoId002, 2, N'Passo 2', N'Se existir protocolo, consulte a situação e identifique a unidade responsável.'),
            (@ArtigoId002, 3, N'Passo 3', N'Envie a dúvida administrativa à unidade indicada ou registre a solicitação na Central 156.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId002, N'Consulta de Protocolo', N'https://consultaprotocolo.curitiba.pr.gov.br/', 1),
            (@ArtigoId002, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId002,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Quando falar com a unidade responsável pelo serviço","slug":"encaminhar-setor-responsavel","sistema":"Geral","categoria":"Competência de atendimento","resumo":"A COPI presta suporte ao funcionamento dos sistemas, mas prazos, decisões, tributos e análise de documentos pertencem à unidade responsável pelo serviço.","sintomas":["Dúvida sobre prazo","Discordância de decisão"],"antesDeComecar":"Verifique se o seu caso corresponde a: Dúvida sobre prazo, Discordância de decisão, Análise de documento, Cálculo ou regra tributária. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Consulte a página oficial do serviço no portal da Prefeitura.","Se existir protocolo, consulte a situação e identifique a unidade responsável.","Envie a dúvida administrativa à unidade indicada ou registre a solicitação na Central 156."],"causas":["A solicitação não é uma falha técnica do sistema"],"atendimento":["Procure a COPI quando houver erro de acesso, cadastro, carregamento, anexação ou funcionamento do sistema.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Consulta de Protocolo","url":"https://consultaprotocolo.curitiba.pr.gov.br/"},{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 3 de 29: Como consultar o andamento de um protocolo */
        DECLARE @SistemaId003 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId003 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Protocolos'
        );

        IF @SistemaId003 IS NULL OR @CategoriaId003 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 3.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId003,
            @CategoriaId003,
            N'Como consultar o andamento de um protocolo',
            N'consultar-andamento-protocolo',
            N'O andamento, a unidade responsável e a situação de um processo devem ser acompanhados nos canais de consulta da Prefeitura.',
            N'Quero saber onde está o processo; Quero consultar prazo, despacho ou decisão; A COPI não decide nem acompanha o mérito do processo',
            LEFT(N'Como consultar o andamento de um protocolo O andamento, a unidade responsável e a situação de um processo devem ser acompanhados nos canais de consulta da Prefeitura. Quero saber onde está o processo Quero consultar prazo, despacho ou decisão A COPI não decide nem acompanha o mérito do processo', 2000),
            'RASCUNHO',
            1,
            3,
            LEFT(N'Como consultar o andamento de um protocolo', 70),
            LEFT(N'O andamento, a unidade responsável e a situação de um processo devem ser acompanhados nos canais de consulta da Prefeitura.', 170)
        );

        DECLARE @ArtigoId003 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId003, 'SINTOMAS', N'Sintomas comuns', N'Quero saber onde está o processo
Quero consultar prazo, despacho ou decisão', 1, 0),
            (@ArtigoId003, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Quero saber onde está o processo, Quero consultar prazo, despacho ou decisão. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId003, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'A COPI não decide nem acompanha o mérito do processo', 3, 1),
            (@ArtigoId003, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Procure a COPI somente se a página de consulta apresentar erro técnico.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId003, 1, N'Passo 1', N'Tenha em mãos o número completo e o ano do protocolo.'),
            (@ArtigoId003, 2, N'Passo 2', N'Acesse a Consulta de Protocolo e informe os dados solicitados.'),
            (@ArtigoId003, 3, N'Passo 3', N'Se o processo foi aberto com sua conta, entre também no PROCEC e consulte a área de protocolos.'),
            (@ArtigoId003, 4, N'Passo 4', N'Para prazo, decisão ou documento ainda não liberado, fale com a unidade responsável exibida na consulta.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId003, N'Guia de Serviços — PROCEC', N'https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739', 1),
            (@ArtigoId003, N'Consulta de Protocolo', N'https://consultaprotocolo.curitiba.pr.gov.br/', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId003,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como consultar o andamento de um protocolo","slug":"consultar-andamento-protocolo","sistema":"PROCEC","categoria":"Protocolos","resumo":"O andamento, a unidade responsável e a situação de um processo devem ser acompanhados nos canais de consulta da Prefeitura.","sintomas":["Quero saber onde está o processo","Quero consultar prazo, despacho ou decisão"],"antesDeComecar":"Verifique se o seu caso corresponde a: Quero saber onde está o processo, Quero consultar prazo, despacho ou decisão. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Tenha em mãos o número completo e o ano do protocolo.","Acesse a Consulta de Protocolo e informe os dados solicitados.","Se o processo foi aberto com sua conta, entre também no PROCEC e consulte a área de protocolos.","Para prazo, decisão ou documento ainda não liberado, fale com a unidade responsável exibida na consulta."],"causas":["A COPI não decide nem acompanha o mérito do processo"],"atendimento":["Procure a COPI somente se a página de consulta apresentar erro técnico.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Guia de Serviços — PROCEC","url":"https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739"},{"title":"Consulta de Protocolo","url":"https://consultaprotocolo.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 4 de 29: Falha ao anexar documentos em sistemas da Prefeitura */
        DECLARE @SistemaId004 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'GERAL'
        );

        DECLARE @CategoriaId004 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Anexos'
        );

        IF @SistemaId004 IS NULL OR @CategoriaId004 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 4.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId004,
            @CategoriaId004,
            N'Falha ao anexar documentos em sistemas da Prefeitura',
            N'falha-anexos-outros-sistemas',
            N'Antes de reenviar, valide o arquivo localmente e siga os requisitos exibidos pelo sistema específico.',
            N'Anexo não carrega; Upload interrompido; Arquivo na nuvem; Arquivo protegido ou corrompido; Extensão ou tamanho não aceito; Sessão expirada',
            LEFT(N'Falha ao anexar documentos em sistemas da Prefeitura Antes de reenviar, valide o arquivo localmente e siga os requisitos exibidos pelo sistema específico. Anexo não carrega Upload interrompido Arquivo na nuvem Arquivo protegido ou corrompido Extensão ou tamanho não aceito Sessão expirada', 2000),
            'RASCUNHO',
            1,
            4,
            LEFT(N'Falha ao anexar documentos em sistemas da Prefeitura', 70),
            LEFT(N'Antes de reenviar, valide o arquivo localmente e siga os requisitos exibidos pelo sistema específico.', 170)
        );

        DECLARE @ArtigoId004 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId004, 'SINTOMAS', N'Sintomas comuns', N'Anexo não carrega
Upload interrompido', 1, 0),
            (@ArtigoId004, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Anexo não carrega, Upload interrompido, Formato inválido. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId004, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Arquivo na nuvem
Arquivo protegido ou corrompido
Extensão ou tamanho não aceito
Sessão expirada', 3, 1),
            (@ArtigoId004, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Persistindo a falha, procure o suporte do sistema com nome do serviço, data, horário, navegador e captura da mensagem, sem expor dados pessoais.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId004, 1, N'Passo 1', N'Salve o arquivo no dispositivo e confirme que ele abre normalmente.'),
            (@ArtigoId004, 2, N'Passo 2', N'Confira os formatos e o limite indicados na tela do serviço.'),
            (@ArtigoId004, 3, N'Passo 3', N'Renomeie o arquivo de forma simples e tente novamente em um navegador atualizado.'),
            (@ArtigoId004, 4, N'Passo 4', N'Se o preenchimento levou muito tempo, inicie uma nova sessão antes do envio.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId004, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 1);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId004,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Falha ao anexar documentos em sistemas da Prefeitura","slug":"falha-anexos-outros-sistemas","sistema":"Geral","categoria":"Anexos","resumo":"Antes de reenviar, valide o arquivo localmente e siga os requisitos exibidos pelo sistema específico.","sintomas":["Anexo não carrega","Upload interrompido"],"antesDeComecar":"Verifique se o seu caso corresponde a: Anexo não carrega, Upload interrompido, Formato inválido. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Salve o arquivo no dispositivo e confirme que ele abre normalmente.","Confira os formatos e o limite indicados na tela do serviço.","Renomeie o arquivo de forma simples e tente novamente em um navegador atualizado.","Se o preenchimento levou muito tempo, inicie uma nova sessão antes do envio."],"causas":["Arquivo na nuvem","Arquivo protegido ou corrompido","Extensão ou tamanho não aceito","Sessão expirada"],"atendimento":["Persistindo a falha, procure o suporte do sistema com nome do serviço, data, horário, navegador e captura da mensagem, sem expor dados pessoais.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 5 de 29: Como preparar e anexar documentos no PROCEC */
        DECLARE @SistemaId005 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId005 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Anexos'
        );

        IF @SistemaId005 IS NULL OR @CategoriaId005 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 5.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId005,
            @CategoriaId005,
            N'Como preparar e anexar documentos no PROCEC',
            N'anexar-documentos-procec',
            N'Arquivos que abrem normalmente no dispositivo, estão salvos localmente e respeitam os formatos mostrados na tela tendem a ser enviados sem falha.',
            N'Documento não anexa; Envio não conclui; Arquivo apenas na nuvem; Formato não aceito pelo formulário; Arquivo corrompido ou protegido; Nome de arquivo muito complexo',
            LEFT(N'Como preparar e anexar documentos no PROCEC Arquivos que abrem normalmente no dispositivo, estão salvos localmente e respeitam os formatos mostrados na tela tendem a ser enviados sem falha. Documento não anexa Envio não conclui Arquivo apenas na nuvem Formato não aceito pelo formulário Arquivo corrompido ou protegido Nome de arquivo muito complexo', 2000),
            'RASCUNHO',
            1,
            5,
            LEFT(N'Como preparar e anexar documentos no PROCEC', 70),
            LEFT(N'Arquivos que abrem normalmente no dispositivo, estão salvos localmente e respeitam os formatos mostrados na tela tendem a ser enviados sem falha.', 170)
        );

        DECLARE @ArtigoId005 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId005, 'SINTOMAS', N'Sintomas comuns', N'Documento não anexa
Envio não conclui', 1, 0),
            (@ArtigoId005, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Documento não anexa, Envio não conclui, Arquivo não localizado. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId005, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Arquivo apenas na nuvem
Formato não aceito pelo formulário
Arquivo corrompido ou protegido
Nome de arquivo muito complexo', 3, 1),
            (@ArtigoId005, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se um arquivo local e íntegro continuar falhando, registre a tela completa e a mensagem do erro e procure o suporte técnico. Não envie documentos pessoais por área pública.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId005, 1, N'Passo 1', N'Baixe os documentos para uma pasta local do computador ou celular.'),
            (@ArtigoId005, 2, N'Passo 2', N'Abra cada arquivo fora do navegador para confirmar que ele não está corrompido.'),
            (@ArtigoId005, 3, N'Passo 3', N'Use um nome curto, sem caracteres especiais, e mantenha a extensão correta.'),
            (@ArtigoId005, 4, N'Passo 4', N'Confira na própria tela do PROCEC quais formatos e limites são aceitos para aquele serviço.'),
            (@ArtigoId005, 5, N'Passo 5', N'Anexe os arquivos e somente depois confirme ou finalize o envio.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId005, N'Vídeo — Como anexar documentos no PROCEC', N'https://www.curitiba.pr.gov.br/videos/como-anexar-documentos-no-procec/6735', 1),
            (@ArtigoId005, N'Guia de Serviços — PROCEC', N'https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId005,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como preparar e anexar documentos no PROCEC","slug":"anexar-documentos-procec","sistema":"PROCEC","categoria":"Anexos","resumo":"Arquivos que abrem normalmente no dispositivo, estão salvos localmente e respeitam os formatos mostrados na tela tendem a ser enviados sem falha.","sintomas":["Documento não anexa","Envio não conclui"],"antesDeComecar":"Verifique se o seu caso corresponde a: Documento não anexa, Envio não conclui, Arquivo não localizado. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Baixe os documentos para uma pasta local do computador ou celular.","Abra cada arquivo fora do navegador para confirmar que ele não está corrompido.","Use um nome curto, sem caracteres especiais, e mantenha a extensão correta.","Confira na própria tela do PROCEC quais formatos e limites são aceitos para aquele serviço.","Anexe os arquivos e somente depois confirme ou finalize o envio."],"causas":["Arquivo apenas na nuvem","Formato não aceito pelo formulário","Arquivo corrompido ou protegido","Nome de arquivo muito complexo"],"atendimento":["Se um arquivo local e íntegro continuar falhando, registre a tela completa e a mensagem do erro e procure o suporte técnico. Não envie documentos pessoais por área pública.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Vídeo — Como anexar documentos no PROCEC","url":"https://www.curitiba.pr.gov.br/videos/como-anexar-documentos-no-procec/6735"},{"title":"Guia de Serviços — PROCEC","url":"https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 6 de 29: Erro no resgate por falta ou divergência de conta bancária */
        DECLARE @SistemaId006 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'NOTA'
        );

        DECLARE @CategoriaId006 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Resgate de créditos'
        );

        IF @SistemaId006 IS NULL OR @CategoriaId006 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 6.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId006,
            @CategoriaId006,
            N'Erro no resgate por falta ou divergência de conta bancária',
            N'resgate-conta-bancaria',
            N'O resgate para conta bancária depende de dados válidos e coerentes com o cadastro do participante.',
            N'Resgate não processado; Conta não cadastrada; Conta ausente; Dados digitados de forma diferente; Titularidade ou tipo de conta incompatível com a regra vigente',
            LEFT(N'Erro no resgate por falta ou divergência de conta bancária O resgate para conta bancária depende de dados válidos e coerentes com o cadastro do participante. Resgate não processado Conta não cadastrada Conta ausente Dados digitados de forma diferente Titularidade ou tipo de conta incompatível com a regra vigente', 2000),
            'RASCUNHO',
            1,
            6,
            LEFT(N'Erro no resgate por falta ou divergência de conta bancária', 70),
            LEFT(N'O resgate para conta bancária depende de dados válidos e coerentes com o cadastro do participante.', 170)
        );

        DECLARE @ArtigoId006 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId006, 'SINTOMAS', N'Sintomas comuns', N'Resgate não processado
Conta não cadastrada', 1, 0),
            (@ArtigoId006, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Resgate não processado, Conta não cadastrada, Dados bancários divergentes. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId006, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Conta ausente
Dados digitados de forma diferente
Titularidade ou tipo de conta incompatível com a regra vigente', 3, 1),
            (@ArtigoId006, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se os dados estiverem corretos e o erro continuar, procure o canal oficial com uma captura da mensagem, sem publicar dados bancários.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId006, 1, N'Passo 1', N'Entre no sistema Nota Curitibana.'),
            (@ArtigoId006, 2, N'Passo 2', N'Confira os dados pessoais e bancários disponíveis na sua conta.'),
            (@ArtigoId006, 3, N'Passo 3', N'Inicie novamente o resgate e selecione a modalidade de conta bancária quando disponível.'),
            (@ArtigoId006, 4, N'Passo 4', N'Digite os dados exatamente como estão cadastrados e confirme.'),
            (@ArtigoId006, 5, N'Passo 5', N'Consulte o regulamento atual se o sistema indicar alguma restrição de conta ou titularidade.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId006, N'Nota Curitibana', N'https://nota.curitiba.pr.gov.br/', 1),
            (@ArtigoId006, N'Dúvidas frequentes — Nota Curitibana', N'https://nota.curitiba.pr.gov.br/Manuais/duvidas', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId006,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Erro no resgate por falta ou divergência de conta bancária","slug":"resgate-conta-bancaria","sistema":"Nota Curitibana","categoria":"Resgate de créditos","resumo":"O resgate para conta bancária depende de dados válidos e coerentes com o cadastro do participante.","sintomas":["Resgate não processado","Conta não cadastrada"],"antesDeComecar":"Verifique se o seu caso corresponde a: Resgate não processado, Conta não cadastrada, Dados bancários divergentes. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Entre no sistema Nota Curitibana.","Confira os dados pessoais e bancários disponíveis na sua conta.","Inicie novamente o resgate e selecione a modalidade de conta bancária quando disponível.","Digite os dados exatamente como estão cadastrados e confirme.","Consulte o regulamento atual se o sistema indicar alguma restrição de conta ou titularidade."],"causas":["Conta ausente","Dados digitados de forma diferente","Titularidade ou tipo de conta incompatível com a regra vigente"],"atendimento":["Se os dados estiverem corretos e o erro continuar, procure o canal oficial com uma captura da mensagem, sem publicar dados bancários.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/"},{"title":"Dúvidas frequentes — Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/Manuais/duvidas"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 7 de 29: Como cancelar um agendamento no Agenda Online */
        DECLARE @SistemaId007 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'AGENDA'
        );

        DECLARE @CategoriaId007 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Cancelamento'
        );

        IF @SistemaId007 IS NULL OR @CategoriaId007 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 7.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId007,
            @CategoriaId007,
            N'Como cancelar um agendamento no Agenda Online',
            N'cancelar-agendamento',
            N'O cancelamento é feito na conta em que o agendamento foi criado; cada serviço pode adotar prazo próprio.',
            N'Não poderei comparecer; Preciso liberar o horário',
            LEFT(N'Como cancelar um agendamento no Agenda Online O cancelamento é feito na conta em que o agendamento foi criado; cada serviço pode adotar prazo próprio. Não poderei comparecer Preciso liberar o horário', 2000),
            'RASCUNHO',
            0,
            7,
            LEFT(N'Como cancelar um agendamento no Agenda Online', 70),
            LEFT(N'O cancelamento é feito na conta em que o agendamento foi criado; cada serviço pode adotar prazo próprio.', 170)
        );

        DECLARE @ArtigoId007 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId007, 'SINTOMAS', N'Sintomas comuns', N'Não poderei comparecer
Preciso liberar o horário', 1, 0),
            (@ArtigoId007, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Não poderei comparecer, Preciso liberar o horário. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId007, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se a opção não aparecer dentro do prazo informado pelo serviço ou ocorrer erro técnico, registre a tela e procure o suporte.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 3, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId007, 1, N'Passo 1', N'Entre no Agenda Online com a conta usada para agendar.'),
            (@ArtigoId007, 2, N'Passo 2', N'Localize o atendimento na sua lista de agendamentos.'),
            (@ArtigoId007, 3, N'Passo 3', N'Use a opção de cancelamento exibida junto ao agendamento.'),
            (@ArtigoId007, 4, N'Passo 4', N'Confirme a operação e verifique se o status foi atualizado.'),
            (@ArtigoId007, 5, N'Passo 5', N'Consulte a regra do departamento, pois o prazo de cancelamento não é igual para todos os serviços.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId007, N'Agenda Online Curitiba', N'https://agendaonline.curitiba.pr.gov.br/', 1),
            (@ArtigoId007, N'Vídeos da COPI — Agenda Online', N'https://copi.curitiba.pr.gov.br/Home/Videos?parametro=cidadao&sistema=agendaonline', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId007,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como cancelar um agendamento no Agenda Online","slug":"cancelar-agendamento","sistema":"Agenda Online","categoria":"Cancelamento","resumo":"O cancelamento é feito na conta em que o agendamento foi criado; cada serviço pode adotar prazo próprio.","sintomas":["Não poderei comparecer","Preciso liberar o horário"],"antesDeComecar":"Verifique se o seu caso corresponde a: Não poderei comparecer, Preciso liberar o horário. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Entre no Agenda Online com a conta usada para agendar.","Localize o atendimento na sua lista de agendamentos.","Use a opção de cancelamento exibida junto ao agendamento.","Confirme a operação e verifique se o status foi atualizado.","Consulte a regra do departamento, pois o prazo de cancelamento não é igual para todos os serviços."],"causas":[],"atendimento":["Se a opção não aparecer dentro do prazo informado pelo serviço ou ocorrer erro técnico, registre a tela e procure o suporte.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Agenda Online Curitiba","url":"https://agendaonline.curitiba.pr.gov.br/"},{"title":"Vídeos da COPI — Agenda Online","url":"https://copi.curitiba.pr.gov.br/Home/Videos?parametro=cidadao&sistema=agendaonline"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 8 de 29: Não consigo concluir um agendamento */
        DECLARE @SistemaId008 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'AGENDA'
        );

        DECLARE @CategoriaId008 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Agendamentos'
        );

        IF @SistemaId008 IS NULL OR @CategoriaId008 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 8.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId008,
            @CategoriaId008,
            N'Não consigo concluir um agendamento',
            N'dificuldade-agendamento',
            N'A Agenda Online permite escolher serviços e horários ofertados por diferentes órgãos; disponibilidade e regras dependem do atendimento selecionado.',
            N'Não há horário disponível; Agendamento não conclui; Vagas preenchidas; Serviço selecionado incorretamente; Cadastro divergente; Sessão ou navegador',
            LEFT(N'Não consigo concluir um agendamento A Agenda Online permite escolher serviços e horários ofertados por diferentes órgãos; disponibilidade e regras dependem do atendimento selecionado. Não há horário disponível Agendamento não conclui Vagas preenchidas Serviço selecionado incorretamente Cadastro divergente Sessão ou navegador', 2000),
            'RASCUNHO',
            0,
            8,
            LEFT(N'Não consigo concluir um agendamento', 70),
            LEFT(N'A Agenda Online permite escolher serviços e horários ofertados por diferentes órgãos; disponibilidade e regras dependem do atendimento selecionado.', 170)
        );

        DECLARE @ArtigoId008 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId008, 'SINTOMAS', N'Sintomas comuns', N'Não há horário disponível
Agendamento não conclui', 1, 0),
            (@ArtigoId008, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Não há horário disponível, Agendamento não conclui, Serviço não aparece. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId008, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Vagas preenchidas
Serviço selecionado incorretamente
Cadastro divergente
Sessão ou navegador', 3, 1),
            (@ArtigoId008, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Para oferta de vagas ou regras do atendimento, procure o órgão responsável. Para erro de tela ou conclusão, procure a COPI com uma captura.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId008, 1, N'Passo 1', N'Acesse o endereço oficial do Agenda Online.'),
            (@ArtigoId008, 2, N'Passo 2', N'Confira o órgão, serviço, local e período selecionados.'),
            (@ArtigoId008, 3, N'Passo 3', N'Se não houver horários, tente novamente quando novas vagas forem disponibilizadas pelo órgão.'),
            (@ArtigoId008, 4, N'Passo 4', N'Se houver erro na conclusão, reinicie a sessão e tente em outro navegador atualizado.'),
            (@ArtigoId008, 5, N'Passo 5', N'Consulte os vídeos oficiais para conferir o fluxo atual da tela.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId008, N'Agenda Online Curitiba', N'https://agendaonline.curitiba.pr.gov.br/', 1),
            (@ArtigoId008, N'Agenda Online — Prefeitura de Curitiba', N'https://www.curitiba.pr.gov.br/conteudo/agenda-online/3100', 2),
            (@ArtigoId008, N'Vídeos da COPI — Agenda Online', N'https://copi.curitiba.pr.gov.br/Home/Videos?parametro=cidadao&sistema=agendaonline', 3);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId008,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Não consigo concluir um agendamento","slug":"dificuldade-agendamento","sistema":"Agenda Online","categoria":"Agendamentos","resumo":"A Agenda Online permite escolher serviços e horários ofertados por diferentes órgãos; disponibilidade e regras dependem do atendimento selecionado.","sintomas":["Não há horário disponível","Agendamento não conclui"],"antesDeComecar":"Verifique se o seu caso corresponde a: Não há horário disponível, Agendamento não conclui, Serviço não aparece. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Acesse o endereço oficial do Agenda Online.","Confira o órgão, serviço, local e período selecionados.","Se não houver horários, tente novamente quando novas vagas forem disponibilizadas pelo órgão.","Se houver erro na conclusão, reinicie a sessão e tente em outro navegador atualizado.","Consulte os vídeos oficiais para conferir o fluxo atual da tela."],"causas":["Vagas preenchidas","Serviço selecionado incorretamente","Cadastro divergente","Sessão ou navegador"],"atendimento":["Para oferta de vagas ou regras do atendimento, procure o órgão responsável. Para erro de tela ou conclusão, procure a COPI com uma captura.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Agenda Online Curitiba","url":"https://agendaonline.curitiba.pr.gov.br/"},{"title":"Agenda Online — Prefeitura de Curitiba","url":"https://www.curitiba.pr.gov.br/conteudo/agenda-online/3100"},{"title":"Vídeos da COPI — Agenda Online","url":"https://copi.curitiba.pr.gov.br/Home/Videos?parametro=cidadao&sistema=agendaonline"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 9 de 29: Não consigo acessar o PROCEC */
        DECLARE @SistemaId009 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId009 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Acesso'
        );

        IF @SistemaId009 IS NULL OR @CategoriaId009 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 9.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId009,
            @CategoriaId009,
            N'Não consigo acessar o PROCEC',
            N'dificuldade-acesso-procec',
            N'O PROCEC usa autenticação vinculada aos serviços digitais da Prefeitura; falhas de sessão ou cadastro podem impedir a entrada.',
            N'Login retorna ao início; Página não abre após autenticar; Sessão antiga; Dados cadastrais divergentes; Cache do navegador; Instabilidade temporária',
            LEFT(N'Não consigo acessar o PROCEC O PROCEC usa autenticação vinculada aos serviços digitais da Prefeitura; falhas de sessão ou cadastro podem impedir a entrada. Login retorna ao início Página não abre após autenticar Sessão antiga Dados cadastrais divergentes Cache do navegador Instabilidade temporária', 2000),
            'RASCUNHO',
            0,
            9,
            LEFT(N'Não consigo acessar o PROCEC', 70),
            LEFT(N'O PROCEC usa autenticação vinculada aos serviços digitais da Prefeitura; falhas de sessão ou cadastro podem impedir a entrada.', 170)
        );

        DECLARE @ArtigoId009 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId009, 'SINTOMAS', N'Sintomas comuns', N'Login retorna ao início
Página não abre após autenticar', 1, 0),
            (@ArtigoId009, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Login retorna ao início, Página não abre após autenticar, Acesso negado. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId009, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Sessão antiga
Dados cadastrais divergentes
Cache do navegador
Instabilidade temporária', 3, 1),
            (@ArtigoId009, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se o acesso continuar falhando, registre a tela completa e informe ao suporte qual forma de login e qual navegador foram usados.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId009, 1, N'Passo 1', N'Feche todas as abas do PROCEC e do e-Cidadão.'),
            (@ArtigoId009, 2, N'Passo 2', N'Abra uma nova janela do navegador e acesse novamente o PROCEC.'),
            (@ArtigoId009, 3, N'Passo 3', N'Tente uma das formas de autenticação disponíveis no e-Cidadão, incluindo CPF, certificado ou GOV.BR, quando aplicável.'),
            (@ArtigoId009, 4, N'Passo 4', N'Se necessário, repita o teste em outro navegador atualizado.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId009, N'Processo Eletrônico de Curitiba — PROCEC', N'https://procec.curitiba.pr.gov.br/', 1),
            (@ArtigoId009, N'Autenticação e-Cidadão', N'https://autenticacao-ecidadao.curitiba.pr.gov.br/', 2),
            (@ArtigoId009, N'e-Cidadão — Cadastro Único no Município', N'https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787', 3);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId009,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Não consigo acessar o PROCEC","slug":"dificuldade-acesso-procec","sistema":"PROCEC","categoria":"Acesso","resumo":"O PROCEC usa autenticação vinculada aos serviços digitais da Prefeitura; falhas de sessão ou cadastro podem impedir a entrada.","sintomas":["Login retorna ao início","Página não abre após autenticar"],"antesDeComecar":"Verifique se o seu caso corresponde a: Login retorna ao início, Página não abre após autenticar, Acesso negado. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Feche todas as abas do PROCEC e do e-Cidadão.","Abra uma nova janela do navegador e acesse novamente o PROCEC.","Tente uma das formas de autenticação disponíveis no e-Cidadão, incluindo CPF, certificado ou GOV.BR, quando aplicável.","Se necessário, repita o teste em outro navegador atualizado."],"causas":["Sessão antiga","Dados cadastrais divergentes","Cache do navegador","Instabilidade temporária"],"atendimento":["Se o acesso continuar falhando, registre a tela completa e informe ao suporte qual forma de login e qual navegador foram usados.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Processo Eletrônico de Curitiba — PROCEC","url":"https://procec.curitiba.pr.gov.br/"},{"title":"Autenticação e-Cidadão","url":"https://autenticacao-ecidadao.curitiba.pr.gov.br/"},{"title":"e-Cidadão — Cadastro Único no Município","url":"https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 10 de 29: Primeiros testes para erro de acesso ou carregamento */
        DECLARE @SistemaId010 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'GERAL'
        );

        DECLARE @CategoriaId010 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Erros técnicos'
        );

        IF @SistemaId010 IS NULL OR @CategoriaId010 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 10.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId010,
            @CategoriaId010,
            N'Primeiros testes para erro de acesso ou carregamento',
            N'primeiros-testes-erro-tecnico',
            N'Muitos erros temporários de tela, carregamento e sessão podem ser isolados com uma nova tentativa limpa.',
            N'Página não abre; Tela fica em branco; Sessão expirada; Cache do navegador; Navegador desatualizado; Instabilidade temporária',
            LEFT(N'Primeiros testes para erro de acesso ou carregamento Muitos erros temporários de tela, carregamento e sessão podem ser isolados com uma nova tentativa limpa. Página não abre Tela fica em branco Sessão expirada Cache do navegador Navegador desatualizado Instabilidade temporária', 2000),
            'RASCUNHO',
            0,
            10,
            LEFT(N'Primeiros testes para erro de acesso ou carregamento', 70),
            LEFT(N'Muitos erros temporários de tela, carregamento e sessão podem ser isolados com uma nova tentativa limpa.', 170)
        );

        DECLARE @ArtigoId010 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId010, 'SINTOMAS', N'Sintomas comuns', N'Página não abre
Tela fica em branco', 1, 0),
            (@ArtigoId010, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Página não abre, Tela fica em branco, Sistema retorna ao início, Botão não responde. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId010, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Sessão expirada
Cache do navegador
Navegador desatualizado
Instabilidade temporária', 3, 1),
            (@ArtigoId010, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Persistindo o erro, registre sistema, data, horário, navegador, etapa e captura da tela. Não publique CPF, CNPJ, protocolo ou documentos.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId010, 1, N'Passo 1', N'Anote ou salve o que já foi preenchido, se possível.'),
            (@ArtigoId010, 2, N'Passo 2', N'Feche e abra novamente o navegador.'),
            (@ArtigoId010, 3, N'Passo 3', N'Acesse o endereço oficial sem reutilizar uma aba antiga.'),
            (@ArtigoId010, 4, N'Passo 4', N'Tente outro navegador atualizado, preferencialmente em um computador.'),
            (@ArtigoId010, 5, N'Passo 5', N'Se houver anexos, confirme que eles estão salvos localmente e abrem normalmente.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId010, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 1);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId010,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Primeiros testes para erro de acesso ou carregamento","slug":"primeiros-testes-erro-tecnico","sistema":"Geral","categoria":"Erros técnicos","resumo":"Muitos erros temporários de tela, carregamento e sessão podem ser isolados com uma nova tentativa limpa.","sintomas":["Página não abre","Tela fica em branco"],"antesDeComecar":"Verifique se o seu caso corresponde a: Página não abre, Tela fica em branco, Sistema retorna ao início, Botão não responde. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Anote ou salve o que já foi preenchido, se possível.","Feche e abra novamente o navegador.","Acesse o endereço oficial sem reutilizar uma aba antiga.","Tente outro navegador atualizado, preferencialmente em um computador.","Se houver anexos, confirme que eles estão salvos localmente e abrem normalmente."],"causas":["Sessão expirada","Cache do navegador","Navegador desatualizado","Instabilidade temporária"],"atendimento":["Persistindo o erro, registre sistema, data, horário, navegador, etapa e captura da tela. Não publique CPF, CNPJ, protocolo ou documentos.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 11 de 29: PROCEC não encontra arquivo salvo na nuvem */
        DECLARE @SistemaId011 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId011 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Anexos'
        );

        IF @SistemaId011 IS NULL OR @CategoriaId011 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 11.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId011,
            @CategoriaId011,
            N'PROCEC não encontra arquivo salvo na nuvem',
            N'arquivo-salvo-na-nuvem',
            N'Arquivos que aparecem no OneDrive, Google Drive ou outro serviço podem ainda não estar baixados no dispositivo.',
            N'Arquivo não encontrado; Falha ao selecionar documento da nuvem; Existe apenas um atalho ou uma cópia online do documento',
            LEFT(N'PROCEC não encontra arquivo salvo na nuvem Arquivos que aparecem no OneDrive, Google Drive ou outro serviço podem ainda não estar baixados no dispositivo. Arquivo não encontrado Falha ao selecionar documento da nuvem Existe apenas um atalho ou uma cópia online do documento', 2000),
            'RASCUNHO',
            0,
            11,
            LEFT(N'PROCEC não encontra arquivo salvo na nuvem', 70),
            LEFT(N'Arquivos que aparecem no OneDrive, Google Drive ou outro serviço podem ainda não estar baixados no dispositivo.', 170)
        );

        DECLARE @ArtigoId011 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId011, 'SINTOMAS', N'Sintomas comuns', N'Arquivo não encontrado
Falha ao selecionar documento da nuvem', 1, 0),
            (@ArtigoId011, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Arquivo não encontrado, Falha ao selecionar documento da nuvem. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId011, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Existe apenas um atalho ou uma cópia online do documento', 3, 1),
            (@ArtigoId011, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se o arquivo local continuar falhando, registre a mensagem exibida e procure o suporte.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId011, 1, N'Passo 1', N'Faça o download do arquivo para o computador ou dispositivo.'),
            (@ArtigoId011, 2, N'Passo 2', N'Salve-o em uma pasta local simples, como Documentos ou Área de Trabalho.'),
            (@ArtigoId011, 3, N'Passo 3', N'Abra o arquivo para confirmar que o download terminou.'),
            (@ArtigoId011, 4, N'Passo 4', N'Volte ao PROCEC e selecione a cópia local.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId011, N'Vídeo — Como anexar documentos no PROCEC', N'https://www.curitiba.pr.gov.br/videos/como-anexar-documentos-no-procec/6735', 1);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId011,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"PROCEC não encontra arquivo salvo na nuvem","slug":"arquivo-salvo-na-nuvem","sistema":"PROCEC","categoria":"Anexos","resumo":"Arquivos que aparecem no OneDrive, Google Drive ou outro serviço podem ainda não estar baixados no dispositivo.","sintomas":["Arquivo não encontrado","Falha ao selecionar documento da nuvem"],"antesDeComecar":"Verifique se o seu caso corresponde a: Arquivo não encontrado, Falha ao selecionar documento da nuvem. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Faça o download do arquivo para o computador ou dispositivo.","Salve-o em uma pasta local simples, como Documentos ou Área de Trabalho.","Abra o arquivo para confirmar que o download terminou.","Volte ao PROCEC e selecione a cópia local."],"causas":["Existe apenas um atalho ou uma cópia online do documento"],"atendimento":["Se o arquivo local continuar falhando, registre a mensagem exibida e procure o suporte.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Vídeo — Como anexar documentos no PROCEC","url":"https://www.curitiba.pr.gov.br/videos/como-anexar-documentos-no-procec/6735"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 12 de 29: Sistema temporariamente instável ou indisponível */
        DECLARE @SistemaId012 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'GERAL'
        );

        DECLARE @CategoriaId012 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Instabilidade'
        );

        IF @SistemaId012 IS NULL OR @CategoriaId012 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 12.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId012,
            @CategoriaId012,
            N'Sistema temporariamente instável ou indisponível',
            N'sistema-instavel',
            N'Falhas simultâneas ou intermitentes podem indicar indisponibilidade temporária do serviço.',
            N'Erro para vários usuários; Serviço fora do ar; Manutenção; Instabilidade temporária; Problema de conectividade',
            LEFT(N'Sistema temporariamente instável ou indisponível Falhas simultâneas ou intermitentes podem indicar indisponibilidade temporária do serviço. Erro para vários usuários Serviço fora do ar Manutenção Instabilidade temporária Problema de conectividade', 2000),
            'RASCUNHO',
            0,
            12,
            LEFT(N'Sistema temporariamente instável ou indisponível', 70),
            LEFT(N'Falhas simultâneas ou intermitentes podem indicar indisponibilidade temporária do serviço.', 170)
        );

        DECLARE @ArtigoId012 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId012, 'SINTOMAS', N'Sintomas comuns', N'Erro para vários usuários
Serviço fora do ar', 1, 0),
            (@ArtigoId012, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Erro para vários usuários, Serviço fora do ar, Falha intermitente. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId012, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Manutenção
Instabilidade temporária
Problema de conectividade', 3, 1),
            (@ArtigoId012, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se a falha persistir, procure o suporte informando sistema, data, horário e mensagem exibida.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId012, 1, N'Passo 1', N'Aguarde alguns minutos antes de repetir o envio.'),
            (@ArtigoId012, 2, N'Passo 2', N'Atualize a página ou reinicie o navegador.'),
            (@ArtigoId012, 3, N'Passo 3', N'Confirme se o endereço acessado é o oficial.'),
            (@ArtigoId012, 4, N'Passo 4', N'Evite clicar repetidamente em finalizar para não criar solicitações duplicadas.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId012, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 1);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId012,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Sistema temporariamente instável ou indisponível","slug":"sistema-instavel","sistema":"Geral","categoria":"Instabilidade","resumo":"Falhas simultâneas ou intermitentes podem indicar indisponibilidade temporária do serviço.","sintomas":["Erro para vários usuários","Serviço fora do ar"],"antesDeComecar":"Verifique se o seu caso corresponde a: Erro para vários usuários, Serviço fora do ar, Falha intermitente. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Aguarde alguns minutos antes de repetir o envio.","Atualize a página ou reinicie o navegador.","Confirme se o endereço acessado é o oficial.","Evite clicar repetidamente em finalizar para não criar solicitações duplicadas."],"causas":["Manutenção","Instabilidade temporária","Problema de conectividade"],"atendimento":["Se a falha persistir, procure o suporte informando sistema, data, horário e mensagem exibida.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 13 de 29: Como participar do Nota Curitibana */
        DECLARE @SistemaId013 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'NOTA'
        );

        DECLARE @CategoriaId013 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Cadastro e participação'
        );

        IF @SistemaId013 IS NULL OR @CategoriaId013 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 13.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId013,
            @CategoriaId013,
            N'Como participar do Nota Curitibana',
            N'como-participar-nota',
            N'O participante se cadastra no programa, informa o CPF ao contratar serviços e acompanha notas, bilhetes e créditos pelo portal.',
            N'Quero me cadastrar; Como gerar créditos',
            LEFT(N'Como participar do Nota Curitibana O participante se cadastra no programa, informa o CPF ao contratar serviços e acompanha notas, bilhetes e créditos pelo portal. Quero me cadastrar Como gerar créditos', 2000),
            'RASCUNHO',
            0,
            13,
            LEFT(N'Como participar do Nota Curitibana', 70),
            LEFT(N'O participante se cadastra no programa, informa o CPF ao contratar serviços e acompanha notas, bilhetes e créditos pelo portal.', 170)
        );

        DECLARE @ArtigoId013 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId013, 'SINTOMAS', N'Sintomas comuns', N'Quero me cadastrar
Como gerar créditos', 1, 0),
            (@ArtigoId013, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Quero me cadastrar, Como gerar créditos, Como participar dos sorteios. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId013, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se o cadastro não concluir, consulte primeiro o artigo de acesso ao e-Cidadão e depois procure o canal oficial.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 3, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId013, 1, N'Passo 1', N'Acesse o portal oficial do Nota Curitibana.'),
            (@ArtigoId013, 2, N'Passo 2', N'Cadastre-se ou entre usando a autenticação integrada ao e-Cidadão.'),
            (@ArtigoId013, 3, N'Passo 3', N'Aceite o regulamento vigente e conclua os dados solicitados.'),
            (@ArtigoId013, 4, N'Passo 4', N'Informe o CPF ao prestador no momento da emissão da nota de serviço.'),
            (@ArtigoId013, 5, N'Passo 5', N'Acompanhe notas, bilhetes e créditos dentro da conta.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId013, N'Nota Curitibana', N'https://nota.curitiba.pr.gov.br/', 1),
            (@ArtigoId013, N'Sistema Nota Curitibana', N'https://notacuritibana.curitiba.pr.gov.br/', 2),
            (@ArtigoId013, N'Autenticação e-Cidadão', N'https://autenticacao-ecidadao.curitiba.pr.gov.br/', 3);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId013,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como participar do Nota Curitibana","slug":"como-participar-nota","sistema":"Nota Curitibana","categoria":"Cadastro e participação","resumo":"O participante se cadastra no programa, informa o CPF ao contratar serviços e acompanha notas, bilhetes e créditos pelo portal.","sintomas":["Quero me cadastrar","Como gerar créditos"],"antesDeComecar":"Verifique se o seu caso corresponde a: Quero me cadastrar, Como gerar créditos, Como participar dos sorteios. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Acesse o portal oficial do Nota Curitibana.","Cadastre-se ou entre usando a autenticação integrada ao e-Cidadão.","Aceite o regulamento vigente e conclua os dados solicitados.","Informe o CPF ao prestador no momento da emissão da nota de serviço.","Acompanhe notas, bilhetes e créditos dentro da conta."],"causas":[],"atendimento":["Se o cadastro não concluir, consulte primeiro o artigo de acesso ao e-Cidadão e depois procure o canal oficial.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/"},{"title":"Sistema Nota Curitibana","url":"https://notacuritibana.curitiba.pr.gov.br/"},{"title":"Autenticação e-Cidadão","url":"https://autenticacao-ecidadao.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 14 de 29: Como complementar documentos em um protocolo */
        DECLARE @SistemaId014 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId014 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Complementação'
        );

        IF @SistemaId014 IS NULL OR @CategoriaId014 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 14.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId014,
            @CategoriaId014,
            N'Como complementar documentos em um protocolo',
            N'complementar-documentos-protocolo',
            N'A complementação ocorre dentro do protocolo e pode depender da liberação pela unidade responsável.',
            N'Preciso enviar documento adicional; Botão de complementar não aparece; A unidade ainda não solicitou ou liberou a complementação; O processo não está na etapa adequada',
            LEFT(N'Como complementar documentos em um protocolo A complementação ocorre dentro do protocolo e pode depender da liberação pela unidade responsável. Preciso enviar documento adicional Botão de complementar não aparece A unidade ainda não solicitou ou liberou a complementação O processo não está na etapa adequada', 2000),
            'RASCUNHO',
            0,
            14,
            LEFT(N'Como complementar documentos em um protocolo', 70),
            LEFT(N'A complementação ocorre dentro do protocolo e pode depender da liberação pela unidade responsável.', 170)
        );

        DECLARE @ArtigoId014 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId014, 'SINTOMAS', N'Sintomas comuns', N'Preciso enviar documento adicional
Botão de complementar não aparece', 1, 0),
            (@ArtigoId014, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Preciso enviar documento adicional, Botão de complementar não aparece. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId014, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'A unidade ainda não solicitou ou liberou a complementação
O processo não está na etapa adequada', 3, 1),
            (@ArtigoId014, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se a unidade confirmar que liberou a complementação e o botão continuar ausente, procure a COPI com uma captura da tela.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId014, 1, N'Passo 1', N'Entre no PROCEC com a conta usada no protocolo.'),
            (@ArtigoId014, 2, N'Passo 2', N'Acesse Protocolo, pesquise o protocolo e abra o número correspondente.'),
            (@ArtigoId014, 3, N'Passo 3', N'Use a opção de complementar informação ou anexar documentos quando ela estiver disponível.'),
            (@ArtigoId014, 4, N'Passo 4', N'Inclua todos os documentos solicitados antes de confirmar.'),
            (@ArtigoId014, 5, N'Passo 5', N'Se a opção não estiver disponível, solicite a liberação à unidade responsável pelo processo.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId014, N'Guia de Serviços — PROCEC', N'https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739', 1);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId014,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como complementar documentos em um protocolo","slug":"complementar-documentos-protocolo","sistema":"PROCEC","categoria":"Complementação","resumo":"A complementação ocorre dentro do protocolo e pode depender da liberação pela unidade responsável.","sintomas":["Preciso enviar documento adicional","Botão de complementar não aparece"],"antesDeComecar":"Verifique se o seu caso corresponde a: Preciso enviar documento adicional, Botão de complementar não aparece. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Entre no PROCEC com a conta usada no protocolo.","Acesse Protocolo, pesquise o protocolo e abra o número correspondente.","Use a opção de complementar informação ou anexar documentos quando ela estiver disponível.","Inclua todos os documentos solicitados antes de confirmar.","Se a opção não estiver disponível, solicite a liberação à unidade responsável pelo processo."],"causas":["A unidade ainda não solicitou ou liberou a complementação","O processo não está na etapa adequada"],"atendimento":["Se a unidade confirmar que liberou a complementação e o botão continuar ausente, procure a COPI com uma captura da tela.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Guia de Serviços — PROCEC","url":"https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 15 de 29: E-mail de acesso ou confirmação não foi recebido */
        DECLARE @SistemaId015 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'ECIDADAO'
        );

        DECLARE @CategoriaId015 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'E-mail e autenticação'
        );

        IF @SistemaId015 IS NULL OR @CategoriaId015 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 15.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId015,
            @CategoriaId015,
            N'E-mail de acesso ou confirmação não foi recebido',
            N'email-confirmacao-nao-recebido',
            N'A mensagem pode ter sido filtrada ou enviada ao endereço vinculado ao cadastro único.',
            N'Código não chega; Confirmação não recebida; Mensagem no spam; E-mail cadastrado diferente; Bloqueio de conta institucional',
            LEFT(N'E-mail de acesso ou confirmação não foi recebido A mensagem pode ter sido filtrada ou enviada ao endereço vinculado ao cadastro único. Código não chega Confirmação não recebida Mensagem no spam E-mail cadastrado diferente Bloqueio de conta institucional', 2000),
            'RASCUNHO',
            0,
            15,
            LEFT(N'E-mail de acesso ou confirmação não foi recebido', 70),
            LEFT(N'A mensagem pode ter sido filtrada ou enviada ao endereço vinculado ao cadastro único.', 170)
        );

        DECLARE @ArtigoId015 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId015, 'SINTOMAS', N'Sintomas comuns', N'Código não chega
Confirmação não recebida', 1, 0),
            (@ArtigoId015, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Código não chega, Confirmação não recebida, Recuperação de acesso sem e-mail. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId015, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Mensagem no spam
E-mail cadastrado diferente
Bloqueio de conta institucional', 3, 1),
            (@ArtigoId015, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se a mensagem não chegar e você não conseguir atualizar o cadastro por uma forma alternativa de acesso, procure a Central 156.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId015, 1, N'Passo 1', N'Verifique Spam, Lixo eletrônico e Promoções.'),
            (@ArtigoId015, 2, N'Passo 2', N'Pesquise por mensagens com domínio oficial da Prefeitura.'),
            (@ArtigoId015, 3, N'Passo 3', N'Confirme se o endereço consultado é o mesmo vinculado ao e-Cidadão.'),
            (@ArtigoId015, 4, N'Passo 4', N'Aguarde alguns minutos antes de solicitar um novo envio.'),
            (@ArtigoId015, 5, N'Passo 5', N'Se tiver acesso por GOV.BR ou certificado, entre por essa opção e confira os dados cadastrais.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId015, N'Autenticação e-Cidadão', N'https://autenticacao-ecidadao.curitiba.pr.gov.br/', 1),
            (@ArtigoId015, N'e-Cidadão — Cadastro Único no Município', N'https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787', 2),
            (@ArtigoId015, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 3);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId015,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"E-mail de acesso ou confirmação não foi recebido","slug":"email-confirmacao-nao-recebido","sistema":"e-Cidadão","categoria":"E-mail e autenticação","resumo":"A mensagem pode ter sido filtrada ou enviada ao endereço vinculado ao cadastro único.","sintomas":["Código não chega","Confirmação não recebida"],"antesDeComecar":"Verifique se o seu caso corresponde a: Código não chega, Confirmação não recebida, Recuperação de acesso sem e-mail. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Verifique Spam, Lixo eletrônico e Promoções.","Pesquise por mensagens com domínio oficial da Prefeitura.","Confirme se o endereço consultado é o mesmo vinculado ao e-Cidadão.","Aguarde alguns minutos antes de solicitar um novo envio.","Se tiver acesso por GOV.BR ou certificado, entre por essa opção e confira os dados cadastrais."],"causas":["Mensagem no spam","E-mail cadastrado diferente","Bloqueio de conta institucional"],"atendimento":["Se a mensagem não chegar e você não conseguir atualizar o cadastro por uma forma alternativa de acesso, procure a Central 156.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Autenticação e-Cidadão","url":"https://autenticacao-ecidadao.curitiba.pr.gov.br/"},{"title":"e-Cidadão — Cadastro Único no Município","url":"https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787"},{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 16 de 29: Como acessar o e-Cidadão e corrigir divergências */
        DECLARE @SistemaId016 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'ECIDADAO'
        );

        DECLARE @CategoriaId016 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Acesso e cadastro'
        );

        IF @SistemaId016 IS NULL OR @CategoriaId016 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 16.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId016,
            @CategoriaId016,
            N'Como acessar o e-Cidadão e corrigir divergências',
            N'acesso-ecidadao',
            N'O e-Cidadão é o cadastro único usado em vários serviços digitais da Prefeitura e oferece diferentes formas de autenticação.',
            N'Não consigo entrar; Dados não conferem; Dados diferentes do cadastro oficial; Senha ou sessão; Conta usada não é a esperada',
            LEFT(N'Como acessar o e-Cidadão e corrigir divergências O e-Cidadão é o cadastro único usado em vários serviços digitais da Prefeitura e oferece diferentes formas de autenticação. Não consigo entrar Dados não conferem Dados diferentes do cadastro oficial Senha ou sessão Conta usada não é a esperada', 2000),
            'RASCUNHO',
            0,
            16,
            LEFT(N'Como acessar o e-Cidadão e corrigir divergências', 70),
            LEFT(N'O e-Cidadão é o cadastro único usado em vários serviços digitais da Prefeitura e oferece diferentes formas de autenticação.', 170)
        );

        DECLARE @ArtigoId016 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId016, 'SINTOMAS', N'Sintomas comuns', N'Não consigo entrar
Dados não conferem', 1, 0),
            (@ArtigoId016, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Não consigo entrar, Dados não conferem, Cadastro não localizado. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId016, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Dados diferentes do cadastro oficial
Senha ou sessão
Conta usada não é a esperada', 3, 1),
            (@ArtigoId016, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se nenhuma forma de acesso funcionar, use a FAQ oficial ou a Central 156.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId016, 1, N'Passo 1', N'Abra a página oficial de autenticação do e-Cidadão.'),
            (@ArtigoId016, 2, N'Passo 2', N'Escolha uma opção disponível: CPF, certificado digital, certificado em nuvem ou GOV.BR.'),
            (@ArtigoId016, 3, N'Passo 3', N'No acesso por CPF, confira nome completo, data de nascimento e e-mail.'),
            (@ArtigoId016, 4, N'Passo 4', N'Se houver divergência, siga a orientação exibida para atualizar o cadastro correspondente.'),
            (@ArtigoId016, 5, N'Passo 5', N'Depois da correção, feche as abas antigas e entre novamente no serviço desejado.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId016, N'Autenticação e-Cidadão', N'https://autenticacao-ecidadao.curitiba.pr.gov.br/', 1),
            (@ArtigoId016, N'e-Cidadão — Cadastro Único no Município', N'https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787', 2),
            (@ArtigoId016, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 3);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId016,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como acessar o e-Cidadão e corrigir divergências","slug":"acesso-ecidadao","sistema":"e-Cidadão","categoria":"Acesso e cadastro","resumo":"O e-Cidadão é o cadastro único usado em vários serviços digitais da Prefeitura e oferece diferentes formas de autenticação.","sintomas":["Não consigo entrar","Dados não conferem"],"antesDeComecar":"Verifique se o seu caso corresponde a: Não consigo entrar, Dados não conferem, Cadastro não localizado. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Abra a página oficial de autenticação do e-Cidadão.","Escolha uma opção disponível: CPF, certificado digital, certificado em nuvem ou GOV.BR.","No acesso por CPF, confira nome completo, data de nascimento e e-mail.","Se houver divergência, siga a orientação exibida para atualizar o cadastro correspondente.","Depois da correção, feche as abas antigas e entre novamente no serviço desejado."],"causas":["Dados diferentes do cadastro oficial","Senha ou sessão","Conta usada não é a esperada"],"atendimento":["Se nenhuma forma de acesso funcionar, use a FAQ oficial ou a Central 156.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Autenticação e-Cidadão","url":"https://autenticacao-ecidadao.curitiba.pr.gov.br/"},{"title":"e-Cidadão — Cadastro Único no Município","url":"https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787"},{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 17 de 29: Como acompanhar um resgate de créditos */
        DECLARE @SistemaId017 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'NOTA'
        );

        DECLARE @CategoriaId017 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Resgate de créditos'
        );

        IF @SistemaId017 IS NULL OR @CategoriaId017 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 17.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId017,
            @CategoriaId017,
            N'Como acompanhar um resgate de créditos',
            N'acompanhar-resgate-creditos',
            N'O prazo e o status do resgate devem ser consultados no sistema e no regulamento vigente, porque calendário e regras podem mudar.',
            N'Valor ainda não caiu; Quero saber o prazo do depósito; Solicitação ainda em processamento; Fim de semana ou feriado; Dado bancário incorreto; Regra do calendário vigente',
            LEFT(N'Como acompanhar um resgate de créditos O prazo e o status do resgate devem ser consultados no sistema e no regulamento vigente, porque calendário e regras podem mudar. Valor ainda não caiu Quero saber o prazo do depósito Solicitação ainda em processamento Fim de semana ou feriado Dado bancário incorreto Regra do calendário vigente', 2000),
            'RASCUNHO',
            0,
            17,
            LEFT(N'Como acompanhar um resgate de créditos', 70),
            LEFT(N'O prazo e o status do resgate devem ser consultados no sistema e no regulamento vigente, porque calendário e regras podem mudar.', 170)
        );

        DECLARE @ArtigoId017 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId017, 'SINTOMAS', N'Sintomas comuns', N'Valor ainda não caiu
Quero saber o prazo do depósito', 1, 0),
            (@ArtigoId017, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Valor ainda não caiu, Quero saber o prazo do depósito. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId017, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Solicitação ainda em processamento
Fim de semana ou feriado
Dado bancário incorreto
Regra do calendário vigente', 3, 1),
            (@ArtigoId017, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se o prazo oficial já terminou e os dados bancários estão corretos, procure o canal oficial do programa.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId017, 1, N'Passo 1', N'Entre no Nota Curitibana e consulte o status da solicitação.'),
            (@ArtigoId017, 2, N'Passo 2', N'Confira a conta bancária cadastrada.'),
            (@ArtigoId017, 3, N'Passo 3', N'Consulte o regulamento ou aviso vigente para a data em que o resgate foi solicitado.'),
            (@ArtigoId017, 4, N'Passo 4', N'Aguarde o encerramento do prazo informado pelo programa antes de abrir atendimento.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId017, N'Nota Curitibana', N'https://nota.curitiba.pr.gov.br/', 1),
            (@ArtigoId017, N'Dúvidas frequentes — Nota Curitibana', N'https://nota.curitiba.pr.gov.br/Manuais/duvidas', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId017,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como acompanhar um resgate de créditos","slug":"acompanhar-resgate-creditos","sistema":"Nota Curitibana","categoria":"Resgate de créditos","resumo":"O prazo e o status do resgate devem ser consultados no sistema e no regulamento vigente, porque calendário e regras podem mudar.","sintomas":["Valor ainda não caiu","Quero saber o prazo do depósito"],"antesDeComecar":"Verifique se o seu caso corresponde a: Valor ainda não caiu, Quero saber o prazo do depósito. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Entre no Nota Curitibana e consulte o status da solicitação.","Confira a conta bancária cadastrada.","Consulte o regulamento ou aviso vigente para a data em que o resgate foi solicitado.","Aguarde o encerramento do prazo informado pelo programa antes de abrir atendimento."],"causas":["Solicitação ainda em processamento","Fim de semana ou feriado","Dado bancário incorreto","Regra do calendário vigente"],"atendimento":["Se o prazo oficial já terminou e os dados bancários estão corretos, procure o canal oficial do programa.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/"},{"title":"Dúvidas frequentes — Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/Manuais/duvidas"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 18 de 29: Como atualizar dados usados no Nota Curitibana e outros serviços */
        DECLARE @SistemaId018 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'ECIDADAO'
        );

        DECLARE @CategoriaId018 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Atualização cadastral'
        );

        IF @SistemaId018 IS NULL OR @CategoriaId018 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 18.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId018,
            @CategoriaId018,
            N'Como atualizar dados usados no Nota Curitibana e outros serviços',
            N'atualizar-dados-ecidadao',
            N'Serviços integrados usam os dados do e-Cidadão; por isso, alterações de e-mail e cadastro devem ser feitas no cadastro único.',
            N'E-mail antigo; Dados desatualizados; O serviço apenas reproduz os dados vinculados ao e-Cidadão',
            LEFT(N'Como atualizar dados usados no Nota Curitibana e outros serviços Serviços integrados usam os dados do e-Cidadão; por isso, alterações de e-mail e cadastro devem ser feitas no cadastro único. E-mail antigo Dados desatualizados O serviço apenas reproduz os dados vinculados ao e-Cidadão', 2000),
            'RASCUNHO',
            0,
            18,
            LEFT(N'Como atualizar dados usados no Nota Curitibana e outros serviços', 70),
            LEFT(N'Serviços integrados usam os dados do e-Cidadão; por isso, alterações de e-mail e cadastro devem ser feitas no cadastro único.', 170)
        );

        DECLARE @ArtigoId018 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId018, 'SINTOMAS', N'Sintomas comuns', N'E-mail antigo
Dados desatualizados', 1, 0),
            (@ArtigoId018, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: E-mail antigo, Dados desatualizados, Informações diferentes no Nota Curitibana. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId018, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'O serviço apenas reproduz os dados vinculados ao e-Cidadão', 3, 1),
            (@ArtigoId018, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se você perdeu acesso a todos os métodos de autenticação, utilize a FAQ oficial ou a Central 156.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId018, 1, N'Passo 1', N'Entre no e-Cidadão por uma forma de autenticação disponível.'),
            (@ArtigoId018, 2, N'Passo 2', N'Abra a área de dados pessoais ou cadastro e faça as alterações permitidas.'),
            (@ArtigoId018, 3, N'Passo 3', N'Salve as mudanças e encerre as sessões antigas.'),
            (@ArtigoId018, 4, N'Passo 4', N'Entre novamente no Nota Curitibana ou no serviço desejado para conferir a atualização.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId018, N'e-Cidadão — Cadastro Único no Município', N'https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787', 1),
            (@ArtigoId018, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId018,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como atualizar dados usados no Nota Curitibana e outros serviços","slug":"atualizar-dados-ecidadao","sistema":"e-Cidadão","categoria":"Atualização cadastral","resumo":"Serviços integrados usam os dados do e-Cidadão; por isso, alterações de e-mail e cadastro devem ser feitas no cadastro único.","sintomas":["E-mail antigo","Dados desatualizados"],"antesDeComecar":"Verifique se o seu caso corresponde a: E-mail antigo, Dados desatualizados, Informações diferentes no Nota Curitibana. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Entre no e-Cidadão por uma forma de autenticação disponível.","Abra a área de dados pessoais ou cadastro e faça as alterações permitidas.","Salve as mudanças e encerre as sessões antigas.","Entre novamente no Nota Curitibana ou no serviço desejado para conferir a atualização."],"causas":["O serviço apenas reproduz os dados vinculados ao e-Cidadão"],"atendimento":["Se você perdeu acesso a todos os métodos de autenticação, utilize a FAQ oficial ou a Central 156.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"e-Cidadão — Cadastro Único no Município","url":"https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787"},{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 19 de 29: Recebi aviso de um agendamento que não realizei */
        DECLARE @SistemaId019 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'AGENDA'
        );

        DECLARE @CategoriaId019 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Notificações'
        );

        IF @SistemaId019 IS NULL OR @CategoriaId019 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 19.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId019,
            @CategoriaId019,
            N'Recebi aviso de um agendamento que não realizei',
            N'agendamento-nao-reconhecido',
            N'Uma notificação pode chegar ao endereço errado quando o e-mail foi informado por engano em outro cadastro.',
            N'Confirmação de atendimento desconhecido; Aviso de agendamento de outra pessoa; E-mail digitado incorretamente por terceiro; Mensagem falsa',
            LEFT(N'Recebi aviso de um agendamento que não realizei Uma notificação pode chegar ao endereço errado quando o e-mail foi informado por engano em outro cadastro. Confirmação de atendimento desconhecido Aviso de agendamento de outra pessoa E-mail digitado incorretamente por terceiro Mensagem falsa', 2000),
            'RASCUNHO',
            0,
            19,
            LEFT(N'Recebi aviso de um agendamento que não realizei', 70),
            LEFT(N'Uma notificação pode chegar ao endereço errado quando o e-mail foi informado por engano em outro cadastro.', 170)
        );

        DECLARE @ArtigoId019 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId019, 'SINTOMAS', N'Sintomas comuns', N'Confirmação de atendimento desconhecido
Aviso de agendamento de outra pessoa', 1, 0),
            (@ArtigoId019, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Confirmação de atendimento desconhecido, Aviso de agendamento de outra pessoa. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId019, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'E-mail digitado incorretamente por terceiro
Mensagem falsa', 3, 1),
            (@ArtigoId019, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Procure o suporte se as mensagens continuarem ou se um agendamento desconhecido aparecer dentro da sua conta.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId019, 1, N'Passo 1', N'Não forneça dados pessoais e não abra links que não apontem para domínio oficial da Prefeitura.'),
            (@ArtigoId019, 2, N'Passo 2', N'Entre diretamente no Agenda Online, sem usar o link da mensagem, e confira se existe agendamento em sua conta.'),
            (@ArtigoId019, 3, N'Passo 3', N'Se nada aparecer na conta e a mensagem for apenas informativa, desconsidere-a.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId019, N'Agenda Online Curitiba', N'https://agendaonline.curitiba.pr.gov.br/', 1);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId019,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Recebi aviso de um agendamento que não realizei","slug":"agendamento-nao-reconhecido","sistema":"Agenda Online","categoria":"Notificações","resumo":"Uma notificação pode chegar ao endereço errado quando o e-mail foi informado por engano em outro cadastro.","sintomas":["Confirmação de atendimento desconhecido","Aviso de agendamento de outra pessoa"],"antesDeComecar":"Verifique se o seu caso corresponde a: Confirmação de atendimento desconhecido, Aviso de agendamento de outra pessoa. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Não forneça dados pessoais e não abra links que não apontem para domínio oficial da Prefeitura.","Entre diretamente no Agenda Online, sem usar o link da mensagem, e confira se existe agendamento em sua conta.","Se nada aparecer na conta e a mensagem for apenas informativa, desconsidere-a."],"causas":["E-mail digitado incorretamente por terceiro","Mensagem falsa"],"atendimento":["Procure o suporte se as mensagens continuarem ou se um agendamento desconhecido aparecer dentro da sua conta.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Agenda Online Curitiba","url":"https://agendaonline.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 20 de 29: Sessão do PROCEC expirou durante o preenchimento */
        DECLARE @SistemaId020 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId020 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Sessão'
        );

        IF @SistemaId020 IS NULL OR @CategoriaId020 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 20.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId020,
            @CategoriaId020,
            N'Sessão do PROCEC expirou durante o preenchimento',
            N'sessao-expirada-procec',
            N'Uma sessão pode encerrar depois de inatividade ou preenchimento prolongado.',
            N'Erro depois de muito tempo com a página aberta; Retorno à tela de login; Sessão expirada; Aba antiga reutilizada',
            LEFT(N'Sessão do PROCEC expirou durante o preenchimento Uma sessão pode encerrar depois de inatividade ou preenchimento prolongado. Erro depois de muito tempo com a página aberta Retorno à tela de login Sessão expirada Aba antiga reutilizada', 2000),
            'RASCUNHO',
            0,
            20,
            LEFT(N'Sessão do PROCEC expirou durante o preenchimento', 70),
            LEFT(N'Uma sessão pode encerrar depois de inatividade ou preenchimento prolongado.', 170)
        );

        DECLARE @ArtigoId020 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId020, 'SINTOMAS', N'Sintomas comuns', N'Erro depois de muito tempo com a página aberta
Retorno à tela de login', 1, 0),
            (@ArtigoId020, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Erro depois de muito tempo com a página aberta, Retorno à tela de login. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId020, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Sessão expirada
Aba antiga reutilizada', 3, 1),
            (@ArtigoId020, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se a sessão cair imediatamente após um novo acesso, registre data, horário e tela do erro e procure o suporte.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId020, 1, N'Passo 1', N'Salve previamente no dispositivo os documentos e o texto que serão usados.'),
            (@ArtigoId020, 2, N'Passo 2', N'Feche todas as janelas do PROCEC.'),
            (@ArtigoId020, 3, N'Passo 3', N'Abra o navegador novamente, entre no sistema e reinicie o procedimento.'),
            (@ArtigoId020, 4, N'Passo 4', N'Evite reutilizar uma aba que permaneceu aberta por muito tempo.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId020, N'Processo Eletrônico de Curitiba — PROCEC', N'https://procec.curitiba.pr.gov.br/', 1);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId020,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Sessão do PROCEC expirou durante o preenchimento","slug":"sessao-expirada-procec","sistema":"PROCEC","categoria":"Sessão","resumo":"Uma sessão pode encerrar depois de inatividade ou preenchimento prolongado.","sintomas":["Erro depois de muito tempo com a página aberta","Retorno à tela de login"],"antesDeComecar":"Verifique se o seu caso corresponde a: Erro depois de muito tempo com a página aberta, Retorno à tela de login. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Salve previamente no dispositivo os documentos e o texto que serão usados.","Feche todas as janelas do PROCEC.","Abra o navegador novamente, entre no sistema e reinicie o procedimento.","Evite reutilizar uma aba que permaneceu aberta por muito tempo."],"causas":["Sessão expirada","Aba antiga reutilizada"],"atendimento":["Se a sessão cair imediatamente após um novo acesso, registre data, horário e tela do erro e procure o suporte.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Processo Eletrônico de Curitiba — PROCEC","url":"https://procec.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 21 de 29: Como solicitar cópia integral de um processo */
        DECLARE @SistemaId021 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId021 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Inteiro teor'
        );

        IF @SistemaId021 IS NULL OR @CategoriaId021 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 21.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId021,
            @CategoriaId021,
            N'Como solicitar cópia integral de um processo',
            N'solicitar-inteiro-teor',
            N'A cópia integral deve ser solicitada como um serviço eletrônico, informando o processo desejado e anexando os documentos exigidos.',
            N'Preciso de todos os documentos do processo; Quero solicitar inteiro teor',
            LEFT(N'Como solicitar cópia integral de um processo A cópia integral deve ser solicitada como um serviço eletrônico, informando o processo desejado e anexando os documentos exigidos. Preciso de todos os documentos do processo Quero solicitar inteiro teor', 2000),
            'RASCUNHO',
            0,
            21,
            LEFT(N'Como solicitar cópia integral de um processo', 70),
            LEFT(N'A cópia integral deve ser solicitada como um serviço eletrônico, informando o processo desejado e anexando os documentos exigidos.', 170)
        );

        DECLARE @ArtigoId021 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId021, 'SINTOMAS', N'Sintomas comuns', N'Preciso de todos os documentos do processo
Quero solicitar inteiro teor', 1, 0),
            (@ArtigoId021, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Preciso de todos os documentos do processo, Quero solicitar inteiro teor. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId021, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se o assunto correto não aparecer, consulte a página oficial do serviço ou a unidade responsável; procure a COPI apenas em caso de erro técnico.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 3, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId021, 1, N'Passo 1', N'Acesse o PROCEC e localize o serviço de Inteiro Teor ou Cópia de documentos da área responsável.'),
            (@ArtigoId021, 2, N'Passo 2', N'Autentique-se e preencha os dados do processo do qual deseja a cópia.'),
            (@ArtigoId021, 3, N'Passo 3', N'Anexe os documentos solicitados e conclua o protocolo.'),
            (@ArtigoId021, 4, N'Passo 4', N'Acompanhe o pedido eletronicamente pelo PROCEC.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId021, N'Inteiro Teor — cópia de documentos', N'https://urbanismo.curitiba.pr.gov.br/conteudo/inteiro-teor-cpia-de-documentos/223', 1),
            (@ArtigoId021, N'Guia de Serviços — PROCEC', N'https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId021,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como solicitar cópia integral de um processo","slug":"solicitar-inteiro-teor","sistema":"PROCEC","categoria":"Inteiro teor","resumo":"A cópia integral deve ser solicitada como um serviço eletrônico, informando o processo desejado e anexando os documentos exigidos.","sintomas":["Preciso de todos os documentos do processo","Quero solicitar inteiro teor"],"antesDeComecar":"Verifique se o seu caso corresponde a: Preciso de todos os documentos do processo, Quero solicitar inteiro teor. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Acesse o PROCEC e localize o serviço de Inteiro Teor ou Cópia de documentos da área responsável.","Autentique-se e preencha os dados do processo do qual deseja a cópia.","Anexe os documentos solicitados e conclua o protocolo.","Acompanhe o pedido eletronicamente pelo PROCEC."],"causas":[],"atendimento":["Se o assunto correto não aparecer, consulte a página oficial do serviço ou a unidade responsável; procure a COPI apenas em caso de erro técnico.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Inteiro Teor — cópia de documentos","url":"https://urbanismo.curitiba.pr.gov.br/conteudo/inteiro-teor-cpia-de-documentos/223"},{"title":"Guia de Serviços — PROCEC","url":"https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 22 de 29: Nota fiscal não aparece no Nota Curitibana */
        DECLARE @SistemaId022 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'NOTA'
        );

        DECLARE @CategoriaId022 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Consulta de notas'
        );

        IF @SistemaId022 IS NULL OR @CategoriaId022 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 22.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId022,
            @CategoriaId022,
            N'Nota fiscal não aparece no Nota Curitibana',
            N'nota-fiscal-nao-aparece',
            N'Para vincular a nota ao participante, o CPF precisa constar corretamente no documento de serviço.',
            N'Nota ausente em Minhas Notas; Serviço realizado, mas documento não aparece; CPF ausente ou incorreto; Nota ainda não emitida; Correção depende do prestador',
            LEFT(N'Nota fiscal não aparece no Nota Curitibana Para vincular a nota ao participante, o CPF precisa constar corretamente no documento de serviço. Nota ausente em Minhas Notas Serviço realizado, mas documento não aparece CPF ausente ou incorreto Nota ainda não emitida Correção depende do prestador', 2000),
            'RASCUNHO',
            0,
            22,
            LEFT(N'Nota fiscal não aparece no Nota Curitibana', 70),
            LEFT(N'Para vincular a nota ao participante, o CPF precisa constar corretamente no documento de serviço.', 170)
        );

        DECLARE @ArtigoId022 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId022, 'SINTOMAS', N'Sintomas comuns', N'Nota ausente em Minhas Notas
Serviço realizado, mas documento não aparece', 1, 0),
            (@ArtigoId022, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Nota ausente em Minhas Notas, Serviço realizado, mas documento não aparece. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId022, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'CPF ausente ou incorreto
Nota ainda não emitida
Correção depende do prestador', 3, 1),
            (@ArtigoId022, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Para denúncia de não emissão ou recusa de correção, utilize os canais oficiais da Prefeitura.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId022, 1, N'Passo 1', N'Confirme com o prestador se a nota foi emitida e se contém o seu CPF correto.'),
            (@ArtigoId022, 2, N'Passo 2', N'Entre novamente no Nota Curitibana e consulte o período correspondente.'),
            (@ArtigoId022, 3, N'Passo 3', N'Se houver erro na emissão, solicite a correção ao prestador do serviço.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId022, N'Nota Curitibana', N'https://nota.curitiba.pr.gov.br/', 1),
            (@ArtigoId022, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId022,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Nota fiscal não aparece no Nota Curitibana","slug":"nota-fiscal-nao-aparece","sistema":"Nota Curitibana","categoria":"Consulta de notas","resumo":"Para vincular a nota ao participante, o CPF precisa constar corretamente no documento de serviço.","sintomas":["Nota ausente em Minhas Notas","Serviço realizado, mas documento não aparece"],"antesDeComecar":"Verifique se o seu caso corresponde a: Nota ausente em Minhas Notas, Serviço realizado, mas documento não aparece. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Confirme com o prestador se a nota foi emitida e se contém o seu CPF correto.","Entre novamente no Nota Curitibana e consulte o período correspondente.","Se houver erro na emissão, solicite a correção ao prestador do serviço."],"causas":["CPF ausente ou incorreto","Nota ainda não emitida","Correção depende do prestador"],"atendimento":["Para denúncia de não emissão ou recusa de correção, utilize os canais oficiais da Prefeitura.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/"},{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 23 de 29: Pareceres, informações ou anexos do protocolo não aparecem */
        DECLARE @SistemaId023 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId023 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Visualização'
        );

        IF @SistemaId023 IS NULL OR @CategoriaId023 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 23.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId023,
            @CategoriaId023,
            N'Pareceres, informações ou anexos do protocolo não aparecem',
            N'pareceres-anexos-indisponiveis',
            N'Alguns conteúdos ficam disponíveis somente quando o processo alcança a etapa de ciência, complementação ou conclusão.',
            N'Parecer não disponível; Despacho não aparece; Processo ainda em tramitação; Conteúdo ainda não liberado pela unidade',
            LEFT(N'Pareceres, informações ou anexos do protocolo não aparecem Alguns conteúdos ficam disponíveis somente quando o processo alcança a etapa de ciência, complementação ou conclusão. Parecer não disponível Despacho não aparece Processo ainda em tramitação Conteúdo ainda não liberado pela unidade', 2000),
            'RASCUNHO',
            0,
            23,
            LEFT(N'Pareceres, informações ou anexos do protocolo não aparecem', 70),
            LEFT(N'Alguns conteúdos ficam disponíveis somente quando o processo alcança a etapa de ciência, complementação ou conclusão.', 170)
        );

        DECLARE @ArtigoId023 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId023, 'SINTOMAS', N'Sintomas comuns', N'Parecer não disponível
Despacho não aparece', 1, 0),
            (@ArtigoId023, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Parecer não disponível, Despacho não aparece, Anexo indisponível. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId023, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Processo ainda em tramitação
Conteúdo ainda não liberado pela unidade', 3, 1),
            (@ArtigoId023, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Procure a COPI se a unidade confirmar a liberação, mas o conteúdo continuar invisível no sistema.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId023, 1, N'Passo 1', N'Confirme que está autenticado na conta correta e abriu o protocolo certo.'),
            (@ArtigoId023, 2, N'Passo 2', N'Consulte a situação atual do processo.'),
            (@ArtigoId023, 3, N'Passo 3', N'Aguarde a movimentação que libere ciência, complementação ou conclusão.'),
            (@ArtigoId023, 4, N'Passo 4', N'Para saber quando o conteúdo será liberado, fale com a unidade responsável.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId023, N'Consulta de Protocolo', N'https://consultaprotocolo.curitiba.pr.gov.br/', 1),
            (@ArtigoId023, N'Guia de Serviços — PROCEC', N'https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId023,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Pareceres, informações ou anexos do protocolo não aparecem","slug":"pareceres-anexos-indisponiveis","sistema":"PROCEC","categoria":"Visualização","resumo":"Alguns conteúdos ficam disponíveis somente quando o processo alcança a etapa de ciência, complementação ou conclusão.","sintomas":["Parecer não disponível","Despacho não aparece"],"antesDeComecar":"Verifique se o seu caso corresponde a: Parecer não disponível, Despacho não aparece, Anexo indisponível. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Confirme que está autenticado na conta correta e abriu o protocolo certo.","Consulte a situação atual do processo.","Aguarde a movimentação que libere ciência, complementação ou conclusão.","Para saber quando o conteúdo será liberado, fale com a unidade responsável."],"causas":["Processo ainda em tramitação","Conteúdo ainda não liberado pela unidade"],"atendimento":["Procure a COPI se a unidade confirmar a liberação, mas o conteúdo continuar invisível no sistema.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Consulta de Protocolo","url":"https://consultaprotocolo.curitiba.pr.gov.br/"},{"title":"Guia de Serviços — PROCEC","url":"https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 24 de 29: Como consultar e imprimir notas recebidas */
        DECLARE @SistemaId024 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'NOTA'
        );

        DECLARE @CategoriaId024 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Consulta de notas'
        );

        IF @SistemaId024 IS NULL OR @CategoriaId024 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 24.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId024,
            @CategoriaId024,
            N'Como consultar e imprimir notas recebidas',
            N'consultar-imprimir-notas',
            N'As notas de serviços vinculadas ao CPF podem ser consultadas na conta do participante.',
            N'Quero localizar uma nota; Preciso imprimir uma nota recebida',
            LEFT(N'Como consultar e imprimir notas recebidas As notas de serviços vinculadas ao CPF podem ser consultadas na conta do participante. Quero localizar uma nota Preciso imprimir uma nota recebida', 2000),
            'RASCUNHO',
            0,
            24,
            LEFT(N'Como consultar e imprimir notas recebidas', 70),
            LEFT(N'As notas de serviços vinculadas ao CPF podem ser consultadas na conta do participante.', 170)
        );

        DECLARE @ArtigoId024 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId024, 'SINTOMAS', N'Sintomas comuns', N'Quero localizar uma nota
Preciso imprimir uma nota recebida', 1, 0),
            (@ArtigoId024, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Quero localizar uma nota, Preciso imprimir uma nota recebida. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId024, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se uma nota emitida com o CPF correto não aparecer, confirme os dados diretamente com o prestador.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 3, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId024, 1, N'Passo 1', N'Entre no sistema Nota Curitibana com o cadastro correto.'),
            (@ArtigoId024, 2, N'Passo 2', N'Abra a área de notas recebidas ou Minhas Notas.'),
            (@ArtigoId024, 3, N'Passo 3', N'Selecione o período desejado e abra o documento.'),
            (@ArtigoId024, 4, N'Passo 4', N'Use a opção de impressão da página ou do navegador.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId024, N'Sistema Nota Curitibana', N'https://notacuritibana.curitiba.pr.gov.br/', 1),
            (@ArtigoId024, N'Dúvidas frequentes — Nota Curitibana', N'https://nota.curitiba.pr.gov.br/Manuais/duvidas', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId024,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como consultar e imprimir notas recebidas","slug":"consultar-imprimir-notas","sistema":"Nota Curitibana","categoria":"Consulta de notas","resumo":"As notas de serviços vinculadas ao CPF podem ser consultadas na conta do participante.","sintomas":["Quero localizar uma nota","Preciso imprimir uma nota recebida"],"antesDeComecar":"Verifique se o seu caso corresponde a: Quero localizar uma nota, Preciso imprimir uma nota recebida. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Entre no sistema Nota Curitibana com o cadastro correto.","Abra a área de notas recebidas ou Minhas Notas.","Selecione o período desejado e abra o documento.","Use a opção de impressão da página ou do navegador."],"causas":[],"atendimento":["Se uma nota emitida com o CPF correto não aparecer, confirme os dados diretamente com o prestador.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Sistema Nota Curitibana","url":"https://notacuritibana.curitiba.pr.gov.br/"},{"title":"Dúvidas frequentes — Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/Manuais/duvidas"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 25 de 29: Erro ao finalizar após colar texto no requerimento */
        DECLARE @SistemaId025 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId025 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Preenchimento'
        );

        IF @SistemaId025 IS NULL OR @CategoriaId025 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 25.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId025,
            @CategoriaId025,
            N'Erro ao finalizar após colar texto no requerimento',
            N'texto-incompativel-requerimento',
            N'Textos copiados de editores ou sites podem levar formatação invisível e impedir a finalização.',
            N'Erro depois de colar texto; Requerimento não finaliza sem mensagem clara; Caracteres ou formatação incompatíveis',
            LEFT(N'Erro ao finalizar após colar texto no requerimento Textos copiados de editores ou sites podem levar formatação invisível e impedir a finalização. Erro depois de colar texto Requerimento não finaliza sem mensagem clara Caracteres ou formatação incompatíveis', 2000),
            'RASCUNHO',
            0,
            25,
            LEFT(N'Erro ao finalizar após colar texto no requerimento', 70),
            LEFT(N'Textos copiados de editores ou sites podem levar formatação invisível e impedir a finalização.', 170)
        );

        DECLARE @ArtigoId025 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId025, 'SINTOMAS', N'Sintomas comuns', N'Erro depois de colar texto
Requerimento não finaliza sem mensagem clara', 1, 0),
            (@ArtigoId025, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Erro depois de colar texto, Requerimento não finaliza sem mensagem clara. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId025, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Caracteres ou formatação incompatíveis', 3, 1),
            (@ArtigoId025, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se o erro continuar com texto simples, registre a mensagem e procure o suporte.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId025, 1, N'Passo 1', N'Copie o texto do requerimento para um editor de texto simples, como o Bloco de Notas.'),
            (@ArtigoId025, 2, N'Passo 2', N'Copie novamente a versão sem formatação.'),
            (@ArtigoId025, 3, N'Passo 3', N'Cole o texto limpo no campo do PROCEC e tente finalizar.'),
            (@ArtigoId025, 4, N'Passo 4', N'Se possível, evite tabelas, imagens e símbolos especiais nesse campo.');

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId025,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Erro ao finalizar após colar texto no requerimento","slug":"texto-incompativel-requerimento","sistema":"PROCEC","categoria":"Preenchimento","resumo":"Textos copiados de editores ou sites podem levar formatação invisível e impedir a finalização.","sintomas":["Erro depois de colar texto","Requerimento não finaliza sem mensagem clara"],"antesDeComecar":"Verifique se o seu caso corresponde a: Erro depois de colar texto, Requerimento não finaliza sem mensagem clara. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Copie o texto do requerimento para um editor de texto simples, como o Bloco de Notas.","Copie novamente a versão sem formatação.","Cole o texto limpo no campo do PROCEC e tente finalizar.","Se possível, evite tabelas, imagens e símbolos especiais nesse campo."],"causas":["Caracteres ou formatação incompatíveis"],"atendimento":["Se o erro continuar com texto simples, registre a mensagem e procure o suporte.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 26 de 29: Como solicitar o cancelamento de um protocolo */
        DECLARE @SistemaId026 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'PROCEC'
        );

        DECLARE @CategoriaId026 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Protocolos'
        );

        IF @SistemaId026 IS NULL OR @CategoriaId026 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 26.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId026,
            @CategoriaId026,
            N'Como solicitar o cancelamento de um protocolo',
            N'cancelar-protocolo',
            N'O cancelamento de um processo é decidido pela unidade responsável, não pela equipe técnica do sistema.',
            N'Abri um protocolo por engano; Não quero prosseguir com a solicitação',
            LEFT(N'Como solicitar o cancelamento de um protocolo O cancelamento de um processo é decidido pela unidade responsável, não pela equipe técnica do sistema. Abri um protocolo por engano Não quero prosseguir com a solicitação', 2000),
            'RASCUNHO',
            0,
            26,
            LEFT(N'Como solicitar o cancelamento de um protocolo', 70),
            LEFT(N'O cancelamento de um processo é decidido pela unidade responsável, não pela equipe técnica do sistema.', 170)
        );

        DECLARE @ArtigoId026 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId026, 'SINTOMAS', N'Sintomas comuns', N'Abri um protocolo por engano
Não quero prosseguir com a solicitação', 1, 0),
            (@ArtigoId026, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Abri um protocolo por engano, Não quero prosseguir com a solicitação. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId026, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Procure a COPI somente se houver erro técnico ao consultar o protocolo.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 3, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId026, 1, N'Passo 1', N'Consulte o protocolo e identifique a unidade responsável.'),
            (@ArtigoId026, 2, N'Passo 2', N'Entre em contato com essa unidade pelos canais oficiais.'),
            (@ArtigoId026, 3, N'Passo 3', N'Informe que deseja cancelar o pedido e siga as orientações administrativas recebidas.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId026, N'Consulta de Protocolo', N'https://consultaprotocolo.curitiba.pr.gov.br/', 1),
            (@ArtigoId026, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId026,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Como solicitar o cancelamento de um protocolo","slug":"cancelar-protocolo","sistema":"PROCEC","categoria":"Protocolos","resumo":"O cancelamento de um processo é decidido pela unidade responsável, não pela equipe técnica do sistema.","sintomas":["Abri um protocolo por engano","Não quero prosseguir com a solicitação"],"antesDeComecar":"Verifique se o seu caso corresponde a: Abri um protocolo por engano, Não quero prosseguir com a solicitação. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Consulte o protocolo e identifique a unidade responsável.","Entre em contato com essa unidade pelos canais oficiais.","Informe que deseja cancelar o pedido e siga as orientações administrativas recebidas."],"causas":[],"atendimento":["Procure a COPI somente se houver erro técnico ao consultar o protocolo.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Consulta de Protocolo","url":"https://consultaprotocolo.curitiba.pr.gov.br/"},{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 27 de 29: Diferença entre Nota Curitibana e Nota Paraná */
        DECLARE @SistemaId027 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'NOTA'
        );

        DECLARE @CategoriaId027 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Programa'
        );

        IF @SistemaId027 IS NULL OR @CategoriaId027 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 27.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId027,
            @CategoriaId027,
            N'Diferença entre Nota Curitibana e Nota Paraná',
            N'nota-curitibana-x-parana',
            N'O Nota Curitibana é municipal e se relaciona a notas de serviços sujeitas ao ISS; o Nota Paraná é estadual e abrange documentos fiscais conforme as regras estaduais.',
            N'Não sei em qual programa consultar; A nota aparece em apenas um programa; Programas com abrangências tributárias diferentes',
            LEFT(N'Diferença entre Nota Curitibana e Nota Paraná O Nota Curitibana é municipal e se relaciona a notas de serviços sujeitas ao ISS; o Nota Paraná é estadual e abrange documentos fiscais conforme as regras estaduais. Não sei em qual programa consultar A nota aparece em apenas um programa Programas com abrangências tributárias diferentes', 2000),
            'RASCUNHO',
            0,
            27,
            LEFT(N'Diferença entre Nota Curitibana e Nota Paraná', 70),
            LEFT(N'O Nota Curitibana é municipal e se relaciona a notas de serviços sujeitas ao ISS; o Nota Paraná é estadual e abrange documentos fiscais conforme as regras estaduais.', 170)
        );

        DECLARE @ArtigoId027 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId027, 'SINTOMAS', N'Sintomas comuns', N'Não sei em qual programa consultar
A nota aparece em apenas um programa', 1, 0),
            (@ArtigoId027, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Não sei em qual programa consultar, A nota aparece em apenas um programa. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId027, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Programas com abrangências tributárias diferentes', 3, 1),
            (@ArtigoId027, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Em caso de dúvida sobre a natureza do documento, confirme com o emissor e consulte os regulamentos oficiais.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId027, 1, N'Passo 1', N'Para serviços prestados em Curitiba, consulte o Nota Curitibana.'),
            (@ArtigoId027, 2, N'Passo 2', N'Para compra de mercadorias, consulte as regras do programa estadual correspondente.'),
            (@ArtigoId027, 3, N'Passo 3', N'Quando uma operação inclui produto e serviço, podem existir documentos fiscais separados.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId027, N'Nota Curitibana', N'https://nota.curitiba.pr.gov.br/', 1),
            (@ArtigoId027, N'Dúvidas frequentes — Nota Curitibana', N'https://nota.curitiba.pr.gov.br/Manuais/duvidas', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId027,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Diferença entre Nota Curitibana e Nota Paraná","slug":"nota-curitibana-x-parana","sistema":"Nota Curitibana","categoria":"Programa","resumo":"O Nota Curitibana é municipal e se relaciona a notas de serviços sujeitas ao ISS; o Nota Paraná é estadual e abrange documentos fiscais conforme as regras estaduais.","sintomas":["Não sei em qual programa consultar","A nota aparece em apenas um programa"],"antesDeComecar":"Verifique se o seu caso corresponde a: Não sei em qual programa consultar, A nota aparece em apenas um programa. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Para serviços prestados em Curitiba, consulte o Nota Curitibana.","Para compra de mercadorias, consulte as regras do programa estadual correspondente.","Quando uma operação inclui produto e serviço, podem existir documentos fiscais separados."],"causas":["Programas com abrangências tributárias diferentes"],"atendimento":["Em caso de dúvida sobre a natureza do documento, confirme com o emissor e consulte os regulamentos oficiais.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/"},{"title":"Dúvidas frequentes — Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/Manuais/duvidas"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 28 de 29: Validade e expiração dos créditos */
        DECLARE @SistemaId028 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'NOTA'
        );

        DECLARE @CategoriaId028 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Créditos'
        );

        IF @SistemaId028 IS NULL OR @CategoriaId028 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 28.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId028,
            @CategoriaId028,
            N'Validade e expiração dos créditos',
            N'validade-creditos-nota',
            N'Os créditos do programa possuem prazo de uso; fontes oficiais informam validade de dois anos a partir da disponibilização do crédito.',
            N'Crédito aparece expirado; Quero saber até quando posso usar; Prazo de dois anos encerrado; Crédito ainda não disponibilizado; Nota não gerou crédito conforme a regra do programa',
            LEFT(N'Validade e expiração dos créditos Os créditos do programa possuem prazo de uso; fontes oficiais informam validade de dois anos a partir da disponibilização do crédito. Crédito aparece expirado Quero saber até quando posso usar Prazo de dois anos encerrado Crédito ainda não disponibilizado Nota não gerou crédito conforme a regra do programa', 2000),
            'RASCUNHO',
            0,
            28,
            LEFT(N'Validade e expiração dos créditos', 70),
            LEFT(N'Os créditos do programa possuem prazo de uso; fontes oficiais informam validade de dois anos a partir da disponibilização do crédito.', 170)
        );

        DECLARE @ArtigoId028 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId028, 'SINTOMAS', N'Sintomas comuns', N'Crédito aparece expirado
Quero saber até quando posso usar', 1, 0),
            (@ArtigoId028, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Crédito aparece expirado, Quero saber até quando posso usar. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId028, 'CAUSAS', N'Por que este erro acontece? (Possíveis causas)', N'Prazo de dois anos encerrado
Crédito ainda não disponibilizado
Nota não gerou crédito conforme a regra do programa', 3, 1),
            (@ArtigoId028, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Se a data exibida parecer incorreta, procure o canal oficial do programa com a tela do histórico, sem expor dados pessoais.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 4, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId028, 1, N'Passo 1', N'Entre no Nota Curitibana e consulte a situação e a data de disponibilização do crédito.'),
            (@ArtigoId028, 2, N'Passo 2', N'Planeje o uso antes de completar dois anos.'),
            (@ArtigoId028, 3, N'Passo 3', N'Confira no portal as formas atuais de uso: abatimento de IPTU, cartão-transporte ou transferência bancária, conforme disponibilidade e regras vigentes.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId028, N'Nota Curitibana', N'https://nota.curitiba.pr.gov.br/', 1),
            (@ArtigoId028, N'Dúvidas frequentes — Nota Curitibana', N'https://nota.curitiba.pr.gov.br/Manuais/duvidas', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId028,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Validade e expiração dos créditos","slug":"validade-creditos-nota","sistema":"Nota Curitibana","categoria":"Créditos","resumo":"Os créditos do programa possuem prazo de uso; fontes oficiais informam validade de dois anos a partir da disponibilização do crédito.","sintomas":["Crédito aparece expirado","Quero saber até quando posso usar"],"antesDeComecar":"Verifique se o seu caso corresponde a: Crédito aparece expirado, Quero saber até quando posso usar. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Entre no Nota Curitibana e consulte a situação e a data de disponibilização do crédito.","Planeje o uso antes de completar dois anos.","Confira no portal as formas atuais de uso: abatimento de IPTU, cartão-transporte ou transferência bancária, conforme disponibilidade e regras vigentes."],"causas":["Prazo de dois anos encerrado","Crédito ainda não disponibilizado","Nota não gerou crédito conforme a regra do programa"],"atendimento":["Se a data exibida parecer incorreta, procure o canal oficial do programa com a tela do histórico, sem expor dados pessoais.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/"},{"title":"Dúvidas frequentes — Nota Curitibana","url":"https://nota.curitiba.pr.gov.br/Manuais/duvidas"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        /* Artigo 29 de 29: Quais canais oficiais usar quando a solução não resolver */
        DECLARE @SistemaId029 INT =
        (
            SELECT SistemaId
            FROM portal.Sistemas
            WHERE Sigla = N'GERAL'
        );

        DECLARE @CategoriaId029 INT =
        (
            SELECT CategoriaId
            FROM portal.Categorias
            WHERE Nome = N'Atendimento'
        );

        IF @SistemaId029 IS NULL OR @CategoriaId029 IS NULL
        BEGIN
            RAISERROR(N'Sistema ou categoria nao localizado para o artigo 29.', 16, 1);
        END;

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
            SeoDescricao
        )
        VALUES
        (
            @SistemaId029,
            @CategoriaId029,
            N'Quais canais oficiais usar quando a solução não resolver',
            N'canais-oficiais-ajuda',
            N'O site de ajuda resolve dúvidas recorrentes; situações cadastrais, administrativas ou que exigem análise devem seguir pelos canais oficiais.',
            N'Tentei os passos e o erro continua; Preciso enviar evidências',
            LEFT(N'Quais canais oficiais usar quando a solução não resolver O site de ajuda resolve dúvidas recorrentes; situações cadastrais, administrativas ou que exigem análise devem seguir pelos canais oficiais. Tentei os passos e o erro continua Preciso enviar evidências', 2000),
            'RASCUNHO',
            0,
            29,
            LEFT(N'Quais canais oficiais usar quando a solução não resolver', 70),
            LEFT(N'O site de ajuda resolve dúvidas recorrentes; situações cadastrais, administrativas ou que exigem análise devem seguir pelos canais oficiais.', 170)
        );

        DECLARE @ArtigoId029 INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO portal.ArtigoSecoes
        (
            ArtigoId,
            Tipo,
            Titulo,
            Conteudo,
            Ordem,
            IniciaRecolhida
        )
        VALUES
            (@ArtigoId029, 'SINTOMAS', N'Sintomas comuns', N'Tentei os passos e o erro continua
Preciso enviar evidências', 1, 0),
            (@ArtigoId029, 'ANTES_DE_COMECAR', N'Antes de começar', N'Verifique se o seu caso corresponde a: Tentei os passos e o erro continua, Preciso enviar evidências, Não sei qual unidade atende. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.', 2, 0),
            (@ArtigoId029, 'OBSERVACOES', N'Quando procurar atendimento da Prefeitura?', N'Nunca publique dados pessoais, bancários, protocolos ou documentos em comentários, avaliações ou páginas abertas.
Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.', 3, 1);

        INSERT INTO portal.ArtigoPassos
        (
            ArtigoId,
            Ordem,
            Titulo,
            Instrucao
        )
        VALUES
            (@ArtigoId029, 1, N'Passo 1', N'Para erro técnico, anote sistema, etapa, data, horário e navegador e faça uma captura da tela.'),
            (@ArtigoId029, 2, N'Passo 2', N'Para andamento ou decisão, consulte o protocolo e identifique a unidade responsável.'),
            (@ArtigoId029, 3, N'Passo 3', N'Para orientação geral, registre a solicitação na Central 156.'),
            (@ArtigoId029, 4, N'Passo 4', N'Compartilhe CPF, CNPJ, protocolo ou documentos somente no canal oficial que solicitar esses dados.');

        INSERT INTO portal.ArtigoLinks
        (
            ArtigoId,
            Titulo,
            Url,
            Ordem
        )
        VALUES
            (@ArtigoId029, N'Central de Atendimento 156', N'https://156.curitiba.pr.gov.br/', 1),
            (@ArtigoId029, N'Vídeos e manuais da COPI', N'https://copi.curitiba.pr.gov.br/Home/Videos', 2);

        INSERT INTO portal.ArtigoVersoes
        (
            ArtigoId,
            NumeroVersao,
            ConteudoSnapshot,
            Motivo
        )
        VALUES
        (
            @ArtigoId029,
            1,
            N'{"origem":"Prototipo Central de Ajuda COPI","capturadoEm":"2026-09-02","titulo":"Quais canais oficiais usar quando a solução não resolver","slug":"canais-oficiais-ajuda","sistema":"Geral","categoria":"Atendimento","resumo":"O site de ajuda resolve dúvidas recorrentes; situações cadastrais, administrativas ou que exigem análise devem seguir pelos canais oficiais.","sintomas":["Tentei os passos e o erro continua","Preciso enviar evidências"],"antesDeComecar":"Verifique se o seu caso corresponde a: Tentei os passos e o erro continua, Preciso enviar evidências, Não sei qual unidade atende. Certifique-se de estar com navegador atualizado e documentos em formato PDF ou imagem nítida caso vá anexar arquivos.","passos":["Para erro técnico, anote sistema, etapa, data, horário e navegador e faça uma captura da tela.","Para andamento ou decisão, consulte o protocolo e identifique a unidade responsável.","Para orientação geral, registre a solicitação na Central 156.","Compartilhe CPF, CNPJ, protocolo ou documentos somente no canal oficial que solicitar esses dados."],"causas":[],"atendimento":["Nunca publique dados pessoais, bancários, protocolos ou documentos em comentários, avaliações ou páginas abertas.","Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento."],"links":[{"title":"Central de Atendimento 156","url":"https://156.curitiba.pr.gov.br/"},{"title":"Vídeos e manuais da COPI","url":"https://copi.curitiba.pr.gov.br/Home/Videos"}],"status":"RASCUNHO"}',
            N'Importacao inicial para homologacao.'
        );


        IF NOT EXISTS
        (
            SELECT 1
            FROM portal.VersoesBanco
            WHERE NumeroVersao = 2
        )
        BEGIN
            INSERT INTO portal.VersoesBanco
            (
                NumeroVersao,
                Descricao
            )
            VALUES
            (
                2,
                N'Carga inicial de 29 artigos em rascunho para homologacao.'
            );
        END;

        DECLARE @ArtigosCarregados INT;
        DECLARE @PassosCarregados INT;
        DECLARE @SecoesCarregadas INT;
        DECLARE @LinksCarregados INT;
        DECLARE @VersoesCarregadas INT;

        SELECT @ArtigosCarregados = COUNT(*)
        FROM portal.Artigos AS a
        INNER JOIN @SlugsImportacao AS i ON i.Slug = a.Slug;

        SELECT @PassosCarregados = COUNT(*)
        FROM portal.ArtigoPassos AS p
        INNER JOIN portal.Artigos AS a ON a.ArtigoId = p.ArtigoId
        INNER JOIN @SlugsImportacao AS i ON i.Slug = a.Slug;

        SELECT @SecoesCarregadas = COUNT(*)
        FROM portal.ArtigoSecoes AS s
        INNER JOIN portal.Artigos AS a ON a.ArtigoId = s.ArtigoId
        INNER JOIN @SlugsImportacao AS i ON i.Slug = a.Slug;

        SELECT @LinksCarregados = COUNT(*)
        FROM portal.ArtigoLinks AS l
        INNER JOIN portal.Artigos AS a ON a.ArtigoId = l.ArtigoId
        INNER JOIN @SlugsImportacao AS i ON i.Slug = a.Slug;

        SELECT @VersoesCarregadas = COUNT(*)
        FROM portal.ArtigoVersoes AS v
        INNER JOIN portal.Artigos AS a ON a.ArtigoId = v.ArtigoId
        INNER JOIN @SlugsImportacao AS i ON i.Slug = a.Slug
        WHERE v.NumeroVersao = 1;

        IF @ArtigosCarregados <> 29
           OR @PassosCarregados <> 119
           OR @SecoesCarregadas <> 110
           OR @LinksCarregados <> 54
           OR @VersoesCarregadas <> 29
        BEGIN
            RAISERROR(N'A validacao interna da carga encontrou uma divergencia. Toda a importacao sera desfeita.', 16, 1);
        END;

        COMMIT TRANSACTION;

        PRINT N'IMPORTACAO CONCLUIDA COM SUCESSO: 29 ARTIGOS INSERIDOS COMO RASCUNHO.';
    END;
END TRY
BEGIN CATCH
    DECLARE @NumeroErroCapturado INT = ERROR_NUMBER();
    DECLARE @LinhaErroCapturada INT = ERROR_LINE();
    DECLARE @MensagemErroCapturada NVARCHAR(4000) = ERROR_MESSAGE();

    IF XACT_STATE() <> 0
    BEGIN
        ROLLBACK TRANSACTION;
    END;

    SELECT
        @NumeroErroCapturado AS NumeroErro,
        @LinhaErroCapturada AS LinhaErro,
        @MensagemErroCapturada AS MensagemErro;

    RAISERROR(N'Falha ao importar os artigos. Todas as alteracoes desta execucao foram desfeitas.', 16, 1);
END CATCH;
GO

/* Resultado resumido para conferencia imediata. */
SELECT
    a.Status,
    COUNT(*) AS Quantidade
FROM portal.Artigos AS a
GROUP BY a.Status
ORDER BY a.Status;
GO

SELECT
    s.Nome AS Sistema,
    COUNT(*) AS QuantidadeDeArtigos
FROM portal.Artigos AS a
INNER JOIN portal.Sistemas AS s
    ON s.SistemaId = a.SistemaId
GROUP BY s.Nome
ORDER BY MIN(s.OrdemExibicao);
GO

SELECT
    a.OrdemExibicao,
    s.Nome AS Sistema,
    c.Nome AS Categoria,
    a.Titulo,
    a.Status
FROM portal.Artigos AS a
INNER JOIN portal.Sistemas AS s
    ON s.SistemaId = a.SistemaId
INNER JOIN portal.Categorias AS c
    ON c.CategoriaId = a.CategoriaId
WHERE a.Slug IN
(
    N'cadastro-nao-encontrado',
    N'encaminhar-setor-responsavel',
    N'consultar-andamento-protocolo',
    N'falha-anexos-outros-sistemas',
    N'anexar-documentos-procec',
    N'resgate-conta-bancaria',
    N'cancelar-agendamento',
    N'dificuldade-agendamento',
    N'dificuldade-acesso-procec',
    N'primeiros-testes-erro-tecnico',
    N'arquivo-salvo-na-nuvem',
    N'sistema-instavel',
    N'como-participar-nota',
    N'complementar-documentos-protocolo',
    N'email-confirmacao-nao-recebido',
    N'acesso-ecidadao',
    N'acompanhar-resgate-creditos',
    N'atualizar-dados-ecidadao',
    N'agendamento-nao-reconhecido',
    N'sessao-expirada-procec',
    N'solicitar-inteiro-teor',
    N'nota-fiscal-nao-aparece',
    N'pareceres-anexos-indisponiveis',
    N'consultar-imprimir-notas',
    N'texto-incompativel-requerimento',
    N'cancelar-protocolo',
    N'nota-curitibana-x-parana',
    N'validade-creditos-nota',
    N'canais-oficiais-ajuda'
)
ORDER BY a.OrdemExibicao;
GO
