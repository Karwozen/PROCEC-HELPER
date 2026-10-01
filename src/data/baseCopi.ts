import { BaseCopiData } from '../types';

export const BASE_COPI_DATA: BaseCopiData = {
  metadados: {
    nome: "Base pública da Central de Ajuda dos Sistemas COPI",
    versao: "1.0.0",
    gerado_em: "2026-09-01",
    idioma: "pt-BR",
    homologacao: "técnica assistida para protótipo",
    escopo: "Conteúdo público de autoatendimento, sem dados pessoais e sem conversas de e-mail.",
    origem_historica: {
      conversas_processadas: 5012,
      periodo: "2025-08-01 a 2026-08-27",
      mensagens_processadas: 12787,
      anexos_nao_incluidos: true,
      deduplicacao: "por identificador, resposta repetida e agrupamento temático"
    },
    quantidade_artigos_publicos: 29,
    sistemas: {
      "Agenda Online": 3,
      "Geral": 6,
      "Nota Curitibana": 7,
      "PROCEC": 10,
      "e-Cidadão": 3
    },
    categorias: {
      "Acesso": 1,
      "Acesso e cadastro": 1,
      "Agendamentos": 1,
      "Anexos": 3,
      "Atendimento": 1,
      "Atualização cadastral": 1,
      "Cadastro": 1,
      "Cadastro e participação": 1,
      "Cancelamento": 1,
      "Competência de atendimento": 1,
      "Complementação": 1,
      "Consulta de notas": 2,
      "Créditos": 1,
      "E-mail e autenticação": 1,
      "Erros técnicos": 1,
      "Instabilidade": 1,
      "Inteiro teor": 1,
      "Notificações": 1,
      "Preenchimento": 1,
      "Programa": 1,
      "Protocolos": 2,
      "Resgate de créditos": 2,
      "Sessão": 1,
      "Visualização": 1
    },
    regra_editorial: "Não inventar prazos, limites, contatos, telas ou procedimentos. Quando a regra variar, encaminhar à página oficial do serviço."
  },
  configuracao_site: {
    titulo: "Central de Ajuda — Sistemas COPI",
    subtitulo: "Encontre orientações rápidas para os sistemas digitais da Prefeitura de Curitiba.",
    texto_busca: "Descreva sua dúvida ou pesquise uma mensagem de erro",
    aviso_global: "Prazos e regras podem variar por serviço. Sempre prevalecem as informações exibidas na página oficial.",
    rodape: "Conteúdo de autoatendimento da COPI. Não informe dados pessoais em áreas públicas.",
    navegacao: [
      "Início",
      "PROCEC",
      "Agenda Online",
      "e-Cidadão",
      "Nota Curitibana",
      "Outros sistemas",
      "Canais oficiais"
    ],
    cores_sugeridas: {
      azul_escuro: "#123B67",
      azul: "#1769AA",
      verde: "#4E8B57",
      fundo: "#F5F7FA",
      texto: "#172033",
      branco: "#FFFFFF"
    },
    requisitos: [
      "responsivo para celular, tablet e computador",
      "navegação por teclado e foco visível",
      "contraste acessível",
      "busca tolerante a acentos e pequenas variações",
      "links oficiais abertos em nova aba com aviso acessível",
      "nenhum formulário público para CPF, CNPJ, protocolo, banco ou documentos"
    ],
    links_oficiais: [
      {
        rotulo: "PROCEC",
        url: "https://procec.curitiba.pr.gov.br/"
      },
      {
        rotulo: "Consulta de Protocolo",
        url: "https://consultaprotocolo.curitiba.pr.gov.br/"
      },
      {
        rotulo: "Agenda Online",
        url: "https://agendaonline.curitiba.pr.gov.br/"
      },
      {
        rotulo: "e-Cidadão",
        url: "https://autenticacao-ecidadao.curitiba.pr.gov.br/"
      },
      {
        rotulo: "Nota Curitibana",
        url: "https://nota.curitiba.pr.gov.br/"
      },
      {
        rotulo: "Vídeos e manuais",
        url: "https://copi.curitiba.pr.gov.br/Home/Videos"
      },
      {
        rotulo: "Central 156",
        url: "https://156.curitiba.pr.gov.br/"
      }
    ]
  },
  fontes: {
    historico_copi: {
      tipo: "base_historica",
      titulo: "Histórico consolidado de atendimentos da COPI",
      descricao: "Síntese desidentificada de 5.012 conversas, de 01/08/2025 a 27/08/2026.",
      url: null,
      consultado_em: "2026-09-01"
    },
    procec: {
      tipo: "oficial",
      titulo: "Processo Eletrônico de Curitiba — PROCEC",
      url: "https://procec.curitiba.pr.gov.br/",
      consultado_em: "2026-09-01"
    },
    procec_guia: {
      tipo: "oficial",
      titulo: "Guia de Serviços — PROCEC",
      url: "https://www.curitiba.pr.gov.br/servicos/processo-eletronico-de-curitiba-procec/739",
      consultado_em: "2026-09-01"
    },
    consulta_protocolo: {
      tipo: "oficial",
      titulo: "Consulta de Protocolo",
      url: "https://consultaprotocolo.curitiba.pr.gov.br/",
      consultado_em: "2026-09-01"
    },
    video_anexos_procec: {
      tipo: "oficial",
      titulo: "Vídeo — Como anexar documentos no PROCEC",
      url: "https://www.curitiba.pr.gov.br/videos/como-anexar-documentos-no-procec/6735",
      consultado_em: "2026-09-01"
    },
    inteiro_teor: {
      tipo: "oficial",
      titulo: "Inteiro Teor — cópia de documentos",
      url: "https://urbanismo.curitiba.pr.gov.br/conteudo/inteiro-teor-cpia-de-documentos/223",
      consultado_em: "2026-09-01"
    },
    agenda: {
      tipo: "oficial",
      titulo: "Agenda Online Curitiba",
      url: "https://agendaonline.curitiba.pr.gov.br/",
      consultado_em: "2026-09-01"
    },
    agenda_guia: {
      tipo: "oficial",
      titulo: "Agenda Online — Prefeitura de Curitiba",
      url: "https://www.curitiba.pr.gov.br/conteudo/agenda-online/3100",
      consultado_em: "2026-09-01"
    },
    agenda_videos: {
      tipo: "oficial",
      titulo: "Vídeos da COPI — Agenda Online",
      url: "https://copi.curitiba.pr.gov.br/Home/Videos?parametro=cidadao&sistema=agendaonline",
      consultado_em: "2026-09-01"
    },
    ecidadao: {
      tipo: "oficial",
      titulo: "Autenticação e-Cidadão",
      url: "https://autenticacao-ecidadao.curitiba.pr.gov.br/",
      consultado_em: "2026-09-01"
    },
    ecidadao_guia: {
      tipo: "oficial",
      titulo: "e-Cidadão — Cadastro Único no Município",
      url: "https://www.curitiba.pr.gov.br/servicos/e-cidadao-cadastro-unico-no-municipio/787",
      consultado_em: "2026-09-01"
    },
    nota: {
      tipo: "oficial",
      titulo: "Nota Curitibana",
      url: "https://nota.curitiba.pr.gov.br/",
      consultado_em: "2026-09-01"
    },
    nota_sistema: {
      tipo: "oficial",
      titulo: "Sistema Nota Curitibana",
      url: "https://notacuritibana.curitiba.pr.gov.br/",
      consultado_em: "2026-09-01"
    },
    nota_duvidas: {
      tipo: "oficial",
      titulo: "Dúvidas frequentes — Nota Curitibana",
      url: "https://nota.curitiba.pr.gov.br/Manuais/duvidas",
      consultado_em: "2026-09-01"
    },
    copi_videos: {
      tipo: "oficial",
      titulo: "Vídeos e manuais da COPI",
      url: "https://copi.curitiba.pr.gov.br/Home/Videos",
      consultado_em: "2026-09-01"
    },
    central_156: {
      tipo: "oficial",
      titulo: "Central de Atendimento 156",
      url: "https://156.curitiba.pr.gov.br/",
      consultado_em: "2026-09-01"
    }
  },
  artigos: [
    {
      id: "cadastro_nao_encontrado",
      slug: "cadastro-nao-encontrado",
      titulo: "CPF, CNPJ ou cadastro não encontrado",
      sistema: "Geral",
      categoria: "Cadastro",
      resumo: "O sistema informa que o documento ou cadastro não foi localizado, ou que há divergência nos dados.",
      sintomas: [
        "Cadastro não encontrado",
        "CPF ou CNPJ não localizado",
        "Dados divergentes"
      ],
      possiveis_causas: [
        "Erro de digitação",
        "Cadastro ainda não existente na base usada pelo sistema",
        "Nome ou data de nascimento diferente do cadastro oficial"
      ],
      passos: [
        "Confira o CPF ou CNPJ e digite somente os números, se o campo solicitar.",
        "No e-Cidadão, confira se nome completo, data de nascimento e e-mail correspondem ao cadastro oficial.",
        "Feche a sessão, entre novamente e repita a consulta.",
        "Se a mensagem continuar, use um canal oficial para solicitar análise cadastral. Não publique documentos ou dados pessoais no site de ajuda."
      ],
      quando_procurar_atendimento: "Procure o atendimento oficial quando os dados estiverem corretos e o cadastro continuar não localizado; a correção pode depender de análise interna.",
      palavras_chave: [
        "cpf",
        "cnpj",
        "cadastro",
        "não encontrado",
        "dados divergentes",
        "receita federal"
      ],
      frequencia_historica_estimada: 698,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "ecidadao_guia",
        "central_156"
      ],
      observacao_editorial: ""
    },
    {
      id: "encaminhar_setor_responsavel",
      slug: "encaminhar-setor-responsavel",
      titulo: "Quando falar com a unidade responsável pelo serviço",
      sistema: "Geral",
      categoria: "Competência de atendimento",
      resumo: "A COPI presta suporte ao funcionamento dos sistemas, mas prazos, decisões, tributos e análise de documentos pertencem à unidade responsável pelo serviço.",
      sintomas: [
        "Dúvida sobre prazo",
        "Discordância de decisão",
        "Análise de documento",
        "Cálculo ou regra tributária"
      ],
      possiveis_causas: [
        "A solicitação não é uma falha técnica do sistema"
      ],
      passos: [
        "Consulte a página oficial do serviço no portal da Prefeitura.",
        "Se existir protocolo, consulte a situação e identifique a unidade responsável.",
        "Envie a dúvida administrativa à unidade indicada ou registre a solicitação na Central 156."
      ],
      quando_procurar_atendimento: "Procure a COPI quando houver erro de acesso, cadastro, carregamento, anexação ou funcionamento do sistema.",
      palavras_chave: [
        "prazo",
        "decisão",
        "secretaria",
        "setor responsável",
        "copi",
        "156"
      ],
      frequencia_historica_estimada: 690,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "consulta_protocolo",
        "central_156"
      ],
      observacao_editorial: ""
    },
    {
      id: "consultar_andamento_protocolo",
      slug: "consultar-andamento-protocolo",
      titulo: "Como consultar o andamento de um protocolo",
      sistema: "PROCEC",
      categoria: "Protocolos",
      resumo: "O andamento, a unidade responsável e a situação de um processo devem ser acompanhados nos canais de consulta da Prefeitura.",
      sintomas: [
        "Quero saber onde está o processo",
        "Quero consultar prazo, despacho ou decisão"
      ],
      possiveis_causas: [
        "A COPI não decide nem acompanha o mérito do processo"
      ],
      passos: [
        "Tenha em mãos o número completo e o ano do protocolo.",
        "Acesse a Consulta de Protocolo e informe os dados solicitados.",
        "Se o processo foi aberto com sua conta, entre também no PROCEC e consulte a área de protocolos.",
        "Para prazo, decisão ou documento ainda não liberado, fale com a unidade responsável exibida na consulta."
      ],
      quando_procurar_atendimento: "Procure a COPI somente se a página de consulta apresentar erro técnico.",
      palavras_chave: [
        "protocolo",
        "andamento",
        "processo",
        "consulta",
        "procec",
        "meus protocolos"
      ],
      frequencia_historica_estimada: 507,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "procec_guia",
        "consulta_protocolo"
      ],
      observacao_editorial: ""
    },
    {
      id: "falha_anexos_outros_sistemas",
      slug: "falha-anexos-outros-sistemas",
      titulo: "Falha ao anexar documentos em sistemas da Prefeitura",
      sistema: "Geral",
      categoria: "Anexos",
      resumo: "Antes de reenviar, valide o arquivo localmente e siga os requisitos exibidos pelo sistema específico.",
      sintomas: [
        "Anexo não carrega",
        "Upload interrompido",
        "Formato inválido"
      ],
      possiveis_causas: [
        "Arquivo na nuvem",
        "Arquivo protegido ou corrompido",
        "Extensão ou tamanho não aceito",
        "Sessão expirada"
      ],
      passos: [
        "Salve o arquivo no dispositivo e confirme que ele abre normalmente.",
        "Confira os formatos e o limite indicados na tela do serviço.",
        "Renomeie o arquivo de forma simples e tente novamente em um navegador atualizado.",
        "Se o preenchimento levou muito tempo, inicie uma nova sessão antes do envio."
      ],
      quando_procurar_atendimento: "Persistindo a falha, procure o suporte do sistema com nome do serviço, data, horário, navegador e captura da mensagem, sem expor dados pessoais.",
      palavras_chave: [
        "anexo",
        "upload",
        "arquivo",
        "itbi",
        "iptu",
        "urbs",
        "iss",
        "e-sup"
      ],
      frequencia_historica_estimada: 347,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "media",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "central_156"
      ],
      observacao_editorial: "Artigo transversal; sempre prevalecem os requisitos mostrados no sistema específico."
    },
    {
      id: "anexar_documentos_procec",
      slug: "anexar-documentos-procec",
      titulo: "Como preparar e anexar documentos no PROCEC",
      sistema: "PROCEC",
      categoria: "Anexos",
      resumo: "Arquivos que abrem normalmente no dispositivo, estão salvos localmente e respeitam os formatos mostrados na tela tendem a ser enviados sem falha.",
      sintomas: [
        "Documento não anexa",
        "Envio não conclui",
        "Arquivo não localizado"
      ],
      possiveis_causas: [
        "Arquivo apenas na nuvem",
        "Formato não aceito pelo formulário",
        "Arquivo corrompido ou protegido",
        "Nome de arquivo muito complexo"
      ],
      passos: [
        "Baixe os documentos para uma pasta local do computador ou celular.",
        "Abra cada arquivo fora do navegador para confirmar que ele não está corrompido.",
        "Use um nome curto, sem caracteres especiais, e mantenha a extensão correta.",
        "Confira na própria tela do PROCEC quais formatos e limites são aceitos para aquele serviço.",
        "Anexe os arquivos e somente depois confirme ou finalize o envio."
      ],
      quando_procurar_atendimento: "Se um arquivo local e íntegro continuar falhando, registre a tela completa e a mensagem do erro e procure o suporte técnico. Não envie documentos pessoais por área pública.",
      palavras_chave: [
        "anexo",
        "documento",
        "arquivo",
        "pdf",
        "tamanho",
        "formato",
        "procec"
      ],
      frequencia_historica_estimada: 287,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "video_anexos_procec",
        "procec_guia"
      ],
      observacao_editorial: "O site não fixa tamanho máximo porque esse limite pode variar por serviço e versão; deve prevalecer o que a tela atual informar."
    },
    {
      id: "resgate_conta_bancaria",
      slug: "resgate-conta-bancaria",
      titulo: "Erro no resgate por falta ou divergência de conta bancária",
      sistema: "Nota Curitibana",
      categoria: "Resgate de créditos",
      resumo: "O resgate para conta bancária depende de dados válidos e coerentes com o cadastro do participante.",
      sintomas: [
        "Resgate não processado",
        "Conta não cadastrada",
        "Dados bancários divergentes"
      ],
      possiveis_causas: [
        "Conta ausente",
        "Dados digitados de forma diferente",
        "Titularidade ou tipo de conta incompatível com a regra vigente"
      ],
      passos: [
        "Entre no sistema Nota Curitibana.",
        "Confira os dados pessoais e bancários disponíveis na sua conta.",
        "Inicie novamente o resgate e selecione a modalidade de conta bancária quando disponível.",
        "Digite os dados exatamente como estão cadastrados e confirme.",
        "Consulte o regulamento atual se o sistema indicar alguma restrição de conta ou titularidade."
      ],
      quando_procurar_atendimento: "Se os dados estiverem corretos e o erro continuar, procure o canal oficial com uma captura da mensagem, sem publicar dados bancários.",
      palavras_chave: [
        "resgate",
        "conta bancária",
        "créditos",
        "banco",
        "nota curitibana"
      ],
      frequencia_historica_estimada: 202,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "nota",
        "nota_duvidas"
      ],
      observacao_editorial: ""
    },
    {
      id: "cancelar_agendamento",
      slug: "cancelar-agendamento",
      titulo: "Como cancelar um agendamento no Agenda Online",
      sistema: "Agenda Online",
      categoria: "Cancelamento",
      resumo: "O cancelamento é feito na conta em que o agendamento foi criado; cada serviço pode adotar prazo próprio.",
      sintomas: [
        "Não poderei comparecer",
        "Preciso liberar o horário"
      ],
      possiveis_causas: [],
      passos: [
        "Entre no Agenda Online com a conta usada para agendar.",
        "Localize o atendimento na sua lista de agendamentos.",
        "Use a opção de cancelamento exibida junto ao agendamento.",
        "Confirme a operação e verifique se o status foi atualizado.",
        "Consulte a regra do departamento, pois o prazo de cancelamento não é igual para todos os serviços."
      ],
      quando_procurar_atendimento: "Se a opção não aparecer dentro do prazo informado pelo serviço ou ocorrer erro técnico, registre a tela e procure o suporte.",
      palavras_chave: [
        "cancelar",
        "desmarcar",
        "agendamento",
        "agenda online",
        "prazo"
      ],
      frequencia_historica_estimada: 194,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "agenda",
        "agenda_videos"
      ],
      observacao_editorial: "Não publicar um prazo universal de cancelamento; ele varia conforme o serviço."
    },
    {
      id: "dificuldade_agendamento",
      slug: "dificuldade-agendamento",
      titulo: "Não consigo concluir um agendamento",
      sistema: "Agenda Online",
      categoria: "Agendamentos",
      resumo: "A Agenda Online permite escolher serviços e horários ofertados por diferentes órgãos; disponibilidade e regras dependem do atendimento selecionado.",
      sintomas: [
        "Não há horário disponível",
        "Agendamento não conclui",
        "Serviço não aparece"
      ],
      possiveis_causas: [
        "Vagas preenchidas",
        "Serviço selecionado incorretamente",
        "Cadastro divergente",
        "Sessão ou navegador"
      ],
      passos: [
        "Acesse o endereço oficial do Agenda Online.",
        "Confira o órgão, serviço, local e período selecionados.",
        "Se não houver horários, tente novamente quando novas vagas forem disponibilizadas pelo órgão.",
        "Se houver erro na conclusão, reinicie a sessão e tente em outro navegador atualizado.",
        "Consulte os vídeos oficiais para conferir o fluxo atual da tela."
      ],
      quando_procurar_atendimento: "Para oferta de vagas ou regras do atendimento, procure o órgão responsável. Para erro de tela ou conclusão, procure a COPI com uma captura.",
      palavras_chave: [
        "agendar",
        "horário",
        "vaga",
        "agenda online",
        "serviço",
        "atendimento"
      ],
      frequencia_historica_estimada: 158,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "media",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "agenda",
        "agenda_guia",
        "agenda_videos"
      ],
      observacao_editorial: ""
    },
    {
      id: "dificuldade_acesso_procec",
      slug: "dificuldade-acesso-procec",
      titulo: "Não consigo acessar o PROCEC",
      sistema: "PROCEC",
      categoria: "Acesso",
      resumo: "O PROCEC usa autenticação vinculada aos serviços digitais da Prefeitura; falhas de sessão ou cadastro podem impedir a entrada.",
      sintomas: [
        "Login retorna ao início",
        "Página não abre após autenticar",
        "Acesso negado"
      ],
      possiveis_causas: [
        "Sessão antiga",
        "Dados cadastrais divergentes",
        "Cache do navegador",
        "Instabilidade temporária"
      ],
      passos: [
        "Feche todas as abas do PROCEC e do e-Cidadão.",
        "Abra uma nova janela do navegador e acesse novamente o PROCEC.",
        "Tente uma das formas de autenticação disponíveis no e-Cidadão, incluindo CPF, certificado ou GOV.BR, quando aplicável.",
        "Se necessário, repita o teste em outro navegador atualizado."
      ],
      quando_procurar_atendimento: "Se o acesso continuar falhando, registre a tela completa e informe ao suporte qual forma de login e qual navegador foram usados.",
      palavras_chave: [
        "login",
        "acesso",
        "autenticação",
        "e-cidadão",
        "gov.br",
        "procec"
      ],
      frequencia_historica_estimada: 104,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "procec",
        "ecidadao",
        "ecidadao_guia"
      ],
      observacao_editorial: ""
    },
    {
      id: "primeiros_testes_erro_tecnico",
      slug: "primeiros-testes-erro-tecnico",
      titulo: "Primeiros testes para erro de acesso ou carregamento",
      sistema: "Geral",
      categoria: "Erros técnicos",
      resumo: "Muitos erros temporários de tela, carregamento e sessão podem ser isolados com uma nova tentativa limpa.",
      sintomas: [
        "Página não abre",
        "Tela fica em branco",
        "Sistema retorna ao início",
        "Botão não responde"
      ],
      possiveis_causas: [
        "Sessão expirada",
        "Cache do navegador",
        "Navegador desatualizado",
        "Instabilidade temporária"
      ],
      passos: [
        "Anote ou salve o que já foi preenchido, se possível.",
        "Feche e abra novamente o navegador.",
        "Acesse o endereço oficial sem reutilizar uma aba antiga.",
        "Tente outro navegador atualizado, preferencialmente em um computador.",
        "Se houver anexos, confirme que eles estão salvos localmente e abrem normalmente."
      ],
      quando_procurar_atendimento: "Persistindo o erro, registre sistema, data, horário, navegador, etapa e captura da tela. Não publique CPF, CNPJ, protocolo ou documentos.",
      palavras_chave: [
        "erro",
        "carregamento",
        "navegador",
        "tela branca",
        "botão",
        "acesso"
      ],
      frequencia_historica_estimada: 95,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "central_156"
      ],
      observacao_editorial: ""
    },
    {
      id: "arquivo_salvo_na_nuvem",
      slug: "arquivo-salvo-na-nuvem",
      titulo: "PROCEC não encontra arquivo salvo na nuvem",
      sistema: "PROCEC",
      categoria: "Anexos",
      resumo: "Arquivos que aparecem no OneDrive, Google Drive ou outro serviço podem ainda não estar baixados no dispositivo.",
      sintomas: [
        "Arquivo não encontrado",
        "Falha ao selecionar documento da nuvem"
      ],
      possiveis_causas: [
        "Existe apenas um atalho ou uma cópia online do documento"
      ],
      passos: [
        "Faça o download do arquivo para o computador ou dispositivo.",
        "Salve-o em uma pasta local simples, como Documentos ou Área de Trabalho.",
        "Abra o arquivo para confirmar que o download terminou.",
        "Volte ao PROCEC e selecione a cópia local."
      ],
      quando_procurar_atendimento: "Se o arquivo local continuar falhando, registre a mensagem exibida e procure o suporte.",
      palavras_chave: [
        "onedrive",
        "google drive",
        "nuvem",
        "arquivo não encontrado",
        "anexo",
        "procec"
      ],
      frequencia_historica_estimada: 86,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "video_anexos_procec"
      ],
      observacao_editorial: ""
    },
    {
      id: "sistema_instavel",
      slug: "sistema-instavel",
      titulo: "Sistema temporariamente instável ou indisponível",
      sistema: "Geral",
      categoria: "Instabilidade",
      resumo: "Falhas simultâneas ou intermitentes podem indicar indisponibilidade temporária do serviço.",
      sintomas: [
        "Erro para vários usuários",
        "Serviço fora do ar",
        "Falha intermitente"
      ],
      possiveis_causas: [
        "Manutenção",
        "Instabilidade temporária",
        "Problema de conectividade"
      ],
      passos: [
        "Aguarde alguns minutos antes de repetir o envio.",
        "Atualize a página ou reinicie o navegador.",
        "Confirme se o endereço acessado é o oficial.",
        "Evite clicar repetidamente em finalizar para não criar solicitações duplicadas."
      ],
      quando_procurar_atendimento: "Se a falha persistir, procure o suporte informando sistema, data, horário e mensagem exibida.",
      palavras_chave: [
        "instabilidade",
        "fora do ar",
        "indisponível",
        "erro temporário",
        "manutenção"
      ],
      frequencia_historica_estimada: 81,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "central_156"
      ],
      observacao_editorial: ""
    },
    {
      id: "como_participar_nota",
      slug: "como-participar-nota",
      titulo: "Como participar do Nota Curitibana",
      sistema: "Nota Curitibana",
      categoria: "Cadastro e participação",
      resumo: "O participante se cadastra no programa, informa o CPF ao contratar serviços e acompanha notas, bilhetes e créditos pelo portal.",
      sintomas: [
        "Quero me cadastrar",
        "Como gerar créditos",
        "Como participar dos sorteios"
      ],
      possiveis_causas: [],
      passos: [
        "Acesse o portal oficial do Nota Curitibana.",
        "Cadastre-se ou entre usando a autenticação integrada ao e-Cidadão.",
        "Aceite o regulamento vigente e conclua os dados solicitados.",
        "Informe o CPF ao prestador no momento da emissão da nota de serviço.",
        "Acompanhe notas, bilhetes e créditos dentro da conta."
      ],
      quando_procurar_atendimento: "Se o cadastro não concluir, consulte primeiro o artigo de acesso ao e-Cidadão e depois procure o canal oficial.",
      palavras_chave: [
        "participar",
        "cadastro",
        "cpf na nota",
        "sorteio",
        "créditos",
        "nota curitibana"
      ],
      frequencia_historica_estimada: 66,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "nota",
        "nota_sistema",
        "ecidadao"
      ],
      observacao_editorial: ""
    },
    {
      id: "complementar_documentos_protocolo",
      slug: "complementar-documentos-protocolo",
      titulo: "Como complementar documentos em um protocolo",
      sistema: "PROCEC",
      categoria: "Complementação",
      resumo: "A complementação ocorre dentro do protocolo e pode depender da liberação pela unidade responsável.",
      sintomas: [
        "Preciso enviar documento adicional",
        "Botão de complementar não aparece"
      ],
      possiveis_causas: [
        "A unidade ainda não solicitou ou liberou a complementação",
        "O processo não está na etapa adequada"
      ],
      passos: [
        "Entre no PROCEC com a conta usada no protocolo.",
        "Acesse Protocolo, pesquise o protocolo e abra o número correspondente.",
        "Use a opção de complementar informação ou anexar documentos quando ela estiver disponível.",
        "Inclua todos os documentos solicitados antes de confirmar.",
        "Se a opção não estiver disponível, solicite a liberação à unidade responsável pelo processo."
      ],
      quando_procurar_atendimento: "Se a unidade confirmar que liberou a complementação e o botão continuar ausente, procure a COPI com uma captura da tela.",
      palavras_chave: [
        "complementar",
        "documentos",
        "protocolo",
        "anexar",
        "procec"
      ],
      frequencia_historica_estimada: 60,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "procec_guia"
      ],
      observacao_editorial: ""
    },
    {
      id: "email_confirmacao_nao_recebido",
      slug: "email-confirmacao-nao-recebido",
      titulo: "E-mail de acesso ou confirmação não foi recebido",
      sistema: "e-Cidadão",
      categoria: "E-mail e autenticação",
      resumo: "A mensagem pode ter sido filtrada ou enviada ao endereço vinculado ao cadastro único.",
      sintomas: [
        "Código não chega",
        "Confirmação não recebida",
        "Recuperação de acesso sem e-mail"
      ],
      possiveis_causas: [
        "Mensagem no spam",
        "E-mail cadastrado diferente",
        "Bloqueio de conta institucional"
      ],
      passos: [
        "Verifique Spam, Lixo eletrônico e Promoções.",
        "Pesquise por mensagens com domínio oficial da Prefeitura.",
        "Confirme se o endereço consultado é o mesmo vinculado ao e-Cidadão.",
        "Aguarde alguns minutos antes de solicitar um novo envio.",
        "Se tiver acesso por GOV.BR ou certificado, entre por essa opção e confira os dados cadastrais."
      ],
      quando_procurar_atendimento: "Se a mensagem não chegar e você não conseguir atualizar o cadastro por uma forma alternativa de acesso, procure a Central 156.",
      palavras_chave: [
        "e-mail",
        "confirmação",
        "código",
        "spam",
        "recuperar acesso",
        "e-cidadão"
      ],
      frequencia_historica_estimada: 48,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "ecidadao",
        "ecidadao_guia",
        "central_156"
      ],
      observacao_editorial: ""
    },
    {
      id: "acesso_ecidadao",
      slug: "acesso-ecidadao",
      titulo: "Como acessar o e-Cidadão e corrigir divergências",
      sistema: "e-Cidadão",
      categoria: "Acesso e cadastro",
      resumo: "O e-Cidadão é o cadastro único usado em vários serviços digitais da Prefeitura e oferece diferentes formas de autenticação.",
      sintomas: [
        "Não consigo entrar",
        "Dados não conferem",
        "Cadastro não localizado"
      ],
      possiveis_causas: [
        "Dados diferentes do cadastro oficial",
        "Senha ou sessão",
        "Conta usada não é a esperada"
      ],
      passos: [
        "Abra a página oficial de autenticação do e-Cidadão.",
        "Escolha uma opção disponível: CPF, certificado digital, certificado em nuvem ou GOV.BR.",
        "No acesso por CPF, confira nome completo, data de nascimento e e-mail.",
        "Se houver divergência, siga a orientação exibida para atualizar o cadastro correspondente.",
        "Depois da correção, feche as abas antigas e entre novamente no serviço desejado."
      ],
      quando_procurar_atendimento: "Se nenhuma forma de acesso funcionar, use a FAQ oficial ou a Central 156.",
      palavras_chave: [
        "e-cidadão",
        "login",
        "cpf",
        "gov.br",
        "certificado",
        "cadastro",
        "receita federal"
      ],
      frequencia_historica_estimada: 46,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "ecidadao",
        "ecidadao_guia",
        "central_156"
      ],
      observacao_editorial: ""
    },
    {
      id: "acompanhar_resgate_creditos",
      slug: "acompanhar-resgate-creditos",
      titulo: "Como acompanhar um resgate de créditos",
      sistema: "Nota Curitibana",
      categoria: "Resgate de créditos",
      resumo: "O prazo e o status do resgate devem ser consultados no sistema e no regulamento vigente, porque calendário e regras podem mudar.",
      sintomas: [
        "Valor ainda não caiu",
        "Quero saber o prazo do depósito"
      ],
      possiveis_causas: [
        "Solicitação ainda em processamento",
        "Fim de semana ou feriado",
        "Dado bancário incorreto",
        "Regra do calendário vigente"
      ],
      passos: [
        "Entre no Nota Curitibana e consulte o status da solicitação.",
        "Confira a conta bancária cadastrada.",
        "Consulte o regulamento ou aviso vigente para a data em que o resgate foi solicitado.",
        "Aguarde o encerramento do prazo informado pelo programa antes de abrir atendimento."
      ],
      quando_procurar_atendimento: "Se o prazo oficial já terminou e os dados bancários estão corretos, procure o canal oficial do programa.",
      palavras_chave: [
        "prazo",
        "depósito",
        "resgate",
        "status",
        "créditos",
        "nota curitibana"
      ],
      frequencia_historica_estimada: 42,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "media",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "nota",
        "nota_duvidas"
      ],
      observacao_editorial: "Nenhum prazo fixo foi publicado no artigo; deve prevalecer o calendário vigente no portal."
    },
    {
      id: "atualizar_dados_ecidadao",
      slug: "atualizar-dados-ecidadao",
      titulo: "Como atualizar dados usados no Nota Curitibana e outros serviços",
      sistema: "e-Cidadão",
      categoria: "Atualização cadastral",
      resumo: "Serviços integrados usam os dados do e-Cidadão; por isso, alterações de e-mail e cadastro devem ser feitas no cadastro único.",
      sintomas: [
        "E-mail antigo",
        "Dados desatualizados",
        "Informações diferentes no Nota Curitibana"
      ],
      possiveis_causas: [
        "O serviço apenas reproduz os dados vinculados ao e-Cidadão"
      ],
      passos: [
        "Entre no e-Cidadão por uma forma de autenticação disponível.",
        "Abra a área de dados pessoais ou cadastro e faça as alterações permitidas.",
        "Salve as mudanças e encerre as sessões antigas.",
        "Entre novamente no Nota Curitibana ou no serviço desejado para conferir a atualização."
      ],
      quando_procurar_atendimento: "Se você perdeu acesso a todos os métodos de autenticação, utilize a FAQ oficial ou a Central 156.",
      palavras_chave: [
        "atualizar",
        "e-mail",
        "dados pessoais",
        "cadastro",
        "e-cidadão",
        "nota curitibana"
      ],
      frequencia_historica_estimada: 31,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "ecidadao_guia",
        "central_156"
      ],
      observacao_editorial: "Os nomes exatos dos menus podem mudar; o artigo orienta pelo objetivo da ação."
    },
    {
      id: "agendamento_nao_reconhecido",
      slug: "agendamento-nao-reconhecido",
      titulo: "Recebi aviso de um agendamento que não realizei",
      sistema: "Agenda Online",
      categoria: "Notificações",
      resumo: "Uma notificação pode chegar ao endereço errado quando o e-mail foi informado por engano em outro cadastro.",
      sintomas: [
        "Confirmação de atendimento desconhecido",
        "Aviso de agendamento de outra pessoa"
      ],
      possiveis_causas: [
        "E-mail digitado incorretamente por terceiro",
        "Mensagem falsa"
      ],
      passos: [
        "Não forneça dados pessoais e não abra links que não apontem para domínio oficial da Prefeitura.",
        "Entre diretamente no Agenda Online, sem usar o link da mensagem, e confira se existe agendamento em sua conta.",
        "Se nada aparecer na conta e a mensagem for apenas informativa, desconsidere-a."
      ],
      quando_procurar_atendimento: "Procure o suporte se as mensagens continuarem ou se um agendamento desconhecido aparecer dentro da sua conta.",
      palavras_chave: [
        "notificação",
        "e-mail",
        "agendamento desconhecido",
        "agenda online",
        "segurança"
      ],
      frequencia_historica_estimada: 28,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "agenda"
      ],
      observacao_editorial: ""
    },
    {
      id: "sessao_expirada_procec",
      slug: "sessao-expirada-procec",
      titulo: "Sessão do PROCEC expirou durante o preenchimento",
      sistema: "PROCEC",
      categoria: "Sessão",
      resumo: "Uma sessão pode encerrar depois de inatividade ou preenchimento prolongado.",
      sintomas: [
        "Erro depois de muito tempo com a página aberta",
        "Retorno à tela de login"
      ],
      possiveis_causas: [
        "Sessão expirada",
        "Aba antiga reutilizada"
      ],
      passos: [
        "Salve previamente no dispositivo os documentos e o texto que serão usados.",
        "Feche todas as janelas do PROCEC.",
        "Abra o navegador novamente, entre no sistema e reinicie o procedimento.",
        "Evite reutilizar uma aba que permaneceu aberta por muito tempo."
      ],
      quando_procurar_atendimento: "Se a sessão cair imediatamente após um novo acesso, registre data, horário e tela do erro e procure o suporte.",
      palavras_chave: [
        "sessão expirada",
        "tempo esgotado",
        "login",
        "procec"
      ],
      frequencia_historica_estimada: 25,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "procec"
      ],
      observacao_editorial: ""
    },
    {
      id: "solicitar_inteiro_teor",
      slug: "solicitar-inteiro-teor",
      titulo: "Como solicitar cópia integral de um processo",
      sistema: "PROCEC",
      categoria: "Inteiro teor",
      resumo: "A cópia integral deve ser solicitada como um serviço eletrônico, informando o processo desejado e anexando os documentos exigidos.",
      sintomas: [
        "Preciso de todos os documentos do processo",
        "Quero solicitar inteiro teor"
      ],
      possiveis_causas: [],
      passos: [
        "Acesse o PROCEC e localize o serviço de Inteiro Teor ou Cópia de documentos da área responsável.",
        "Autentique-se e preencha os dados do processo do qual deseja a cópia.",
        "Anexe os documentos solicitados e conclua o protocolo.",
        "Acompanhe o pedido eletronicamente pelo PROCEC."
      ],
      quando_procurar_atendimento: "Se o assunto correto não aparecer, consulte a página oficial do serviço ou a unidade responsável; procure a COPI apenas em caso de erro técnico.",
      palavras_chave: [
        "inteiro teor",
        "cópia",
        "documentos",
        "processo",
        "procec"
      ],
      frequencia_historica_estimada: 15,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "inteiro_teor",
        "procec_guia"
      ],
      observacao_editorial: "A área e o assunto podem variar conforme a secretaria responsável pelo processo."
    },
    {
      id: "nota_fiscal_nao_aparece",
      slug: "nota-fiscal-nao-aparece",
      titulo: "Nota fiscal não aparece no Nota Curitibana",
      sistema: "Nota Curitibana",
      categoria: "Consulta de notas",
      resumo: "Para vincular a nota ao participante, o CPF precisa constar corretamente no documento de serviço.",
      sintomas: [
        "Nota ausente em Minhas Notas",
        "Serviço realizado, mas documento não aparece"
      ],
      possiveis_causas: [
        "CPF ausente ou incorreto",
        "Nota ainda não emitida",
        "Correção depende do prestador"
      ],
      passos: [
        "Confirme com o prestador se a nota foi emitida e se contém o seu CPF correto.",
        "Entre novamente no Nota Curitibana e consulte o período correspondente.",
        "Se houver erro na emissão, solicite a correção ao prestador do serviço."
      ],
      quando_procurar_atendimento: "Para denúncia de não emissão ou recusa de correção, utilize os canais oficiais da Prefeitura.",
      palavras_chave: [
        "nota não aparece",
        "cpf na nota",
        "minhas notas",
        "prestador",
        "nota curitibana"
      ],
      frequencia_historica_estimada: 15,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "nota",
        "central_156"
      ],
      observacao_editorial: ""
    },
    {
      id: "pareceres_anexos_indisponiveis",
      slug: "pareceres-anexos-indisponiveis",
      titulo: "Pareceres, informações ou anexos do protocolo não aparecem",
      sistema: "PROCEC",
      categoria: "Visualização",
      resumo: "Alguns conteúdos ficam disponíveis somente quando o processo alcança a etapa de ciência, complementação ou conclusão.",
      sintomas: [
        "Parecer não disponível",
        "Despacho não aparece",
        "Anexo indisponível"
      ],
      possiveis_causas: [
        "Processo ainda em tramitação",
        "Conteúdo ainda não liberado pela unidade"
      ],
      passos: [
        "Confirme que está autenticado na conta correta e abriu o protocolo certo.",
        "Consulte a situação atual do processo.",
        "Aguarde a movimentação que libere ciência, complementação ou conclusão.",
        "Para saber quando o conteúdo será liberado, fale com a unidade responsável."
      ],
      quando_procurar_atendimento: "Procure a COPI se a unidade confirmar a liberação, mas o conteúdo continuar invisível no sistema.",
      palavras_chave: [
        "parecer",
        "despacho",
        "anexo",
        "indisponível",
        "protocolo",
        "procec"
      ],
      frequencia_historica_estimada: 11,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "consulta_protocolo",
        "procec_guia"
      ],
      observacao_editorial: ""
    },
    {
      id: "consultar_imprimir_notas",
      slug: "consultar-imprimir-notas",
      titulo: "Como consultar e imprimir notas recebidas",
      sistema: "Nota Curitibana",
      categoria: "Consulta de notas",
      resumo: "As notas de serviços vinculadas ao CPF podem ser consultadas na conta do participante.",
      sintomas: [
        "Quero localizar uma nota",
        "Preciso imprimir uma nota recebida"
      ],
      possiveis_causas: [],
      passos: [
        "Entre no sistema Nota Curitibana com o cadastro correto.",
        "Abra a área de notas recebidas ou Minhas Notas.",
        "Selecione o período desejado e abra o documento.",
        "Use a opção de impressão da página ou do navegador."
      ],
      quando_procurar_atendimento: "Se uma nota emitida com o CPF correto não aparecer, confirme os dados diretamente com o prestador.",
      palavras_chave: [
        "minhas notas",
        "consultar",
        "imprimir",
        "nota fiscal",
        "serviço",
        "nota curitibana"
      ],
      frequencia_historica_estimada: 10,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "nota_sistema",
        "nota_duvidas"
      ],
      observacao_editorial: "O nome exato do menu pode mudar; preservar a orientação por finalidade."
    },
    {
      id: "texto_incompativel_requerimento",
      slug: "texto-incompativel-requerimento",
      titulo: "Erro ao finalizar após colar texto no requerimento",
      sistema: "PROCEC",
      categoria: "Preenchimento",
      resumo: "Textos copiados de editores ou sites podem levar formatação invisível e impedir a finalização.",
      sintomas: [
        "Erro depois de colar texto",
        "Requerimento não finaliza sem mensagem clara"
      ],
      possiveis_causas: [
        "Caracteres ou formatação incompatíveis"
      ],
      passos: [
        "Copie o texto do requerimento para um editor de texto simples, como o Bloco de Notas.",
        "Copie novamente a versão sem formatação.",
        "Cole o texto limpo no campo do PROCEC e tente finalizar.",
        "Se possível, evite tabelas, imagens e símbolos especiais nesse campo."
      ],
      quando_procurar_atendimento: "Se o erro continuar com texto simples, registre a mensagem e procure o suporte.",
      palavras_chave: [
        "texto",
        "colar",
        "formatação",
        "caracteres",
        "requerimento",
        "procec"
      ],
      frequencia_historica_estimada: 9,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "media",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi"
      ],
      observacao_editorial: ""
    },
    {
      id: "cancelar_protocolo",
      slug: "cancelar-protocolo",
      titulo: "Como solicitar o cancelamento de um protocolo",
      sistema: "PROCEC",
      categoria: "Protocolos",
      resumo: "O cancelamento de um processo é decidido pela unidade responsável, não pela equipe técnica do sistema.",
      sintomas: [
        "Abri um protocolo por engano",
        "Não quero prosseguir com a solicitação"
      ],
      possiveis_causas: [],
      passos: [
        "Consulte o protocolo e identifique a unidade responsável.",
        "Entre em contato com essa unidade pelos canais oficiais.",
        "Informe que deseja cancelar o pedido e siga as orientações administrativas recebidas."
      ],
      quando_procurar_atendimento: "Procure a COPI somente se houver erro técnico ao consultar o protocolo.",
      palavras_chave: [
        "cancelar",
        "cancelamento",
        "protocolo",
        "processo",
        "procec"
      ],
      frequencia_historica_estimada: 4,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "media",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "consulta_protocolo",
        "central_156"
      ],
      observacao_editorial: ""
    },
    {
      id: "nota_curitibana_x_parana",
      slug: "nota-curitibana-x-parana",
      titulo: "Diferença entre Nota Curitibana e Nota Paraná",
      sistema: "Nota Curitibana",
      categoria: "Programa",
      resumo: "O Nota Curitibana é municipal e se relaciona a notas de serviços sujeitas ao ISS; o Nota Paraná é estadual e abrange documentos fiscais conforme as regras estaduais.",
      sintomas: [
        "Não sei em qual programa consultar",
        "A nota aparece em apenas um programa"
      ],
      possiveis_causas: [
        "Programas com abrangências tributárias diferentes"
      ],
      passos: [
        "Para serviços prestados em Curitiba, consulte o Nota Curitibana.",
        "Para compra de mercadorias, consulte as regras do programa estadual correspondente.",
        "Quando uma operação inclui produto e serviço, podem existir documentos fiscais separados."
      ],
      quando_procurar_atendimento: "Em caso de dúvida sobre a natureza do documento, confirme com o emissor e consulte os regulamentos oficiais.",
      palavras_chave: [
        "nota curitibana",
        "nota paraná",
        "iss",
        "mercadoria",
        "serviço",
        "diferença"
      ],
      frequencia_historica_estimada: 3,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "nota",
        "nota_duvidas"
      ],
      observacao_editorial: ""
    },
    {
      id: "validade_creditos_nota",
      slug: "validade-creditos-nota",
      titulo: "Validade e expiração dos créditos",
      sistema: "Nota Curitibana",
      categoria: "Créditos",
      resumo: "Os créditos do programa possuem prazo de uso; fontes oficiais informam validade de dois anos a partir da disponibilização do crédito.",
      sintomas: [
        "Crédito aparece expirado",
        "Quero saber até quando posso usar"
      ],
      possiveis_causas: [
        "Prazo de dois anos encerrado",
        "Crédito ainda não disponibilizado",
        "Nota não gerou crédito conforme a regra do programa"
      ],
      passos: [
        "Entre no Nota Curitibana e consulte a situação e a data de disponibilização do crédito.",
        "Planeje o uso antes de completar dois anos.",
        "Confira no portal as formas atuais de uso: abatimento de IPTU, cartão-transporte ou transferência bancária, conforme disponibilidade e regras vigentes."
      ],
      quando_procurar_atendimento: "Se a data exibida parecer incorreta, procure o canal oficial do programa com a tela do histórico, sem expor dados pessoais.",
      palavras_chave: [
        "crédito",
        "validade",
        "expiração",
        "dois anos",
        "iptu",
        "cartão transporte",
        "nota curitibana"
      ],
      frequencia_historica_estimada: 3,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "nota",
        "nota_duvidas"
      ],
      observacao_editorial: ""
    },
    {
      id: "canais_oficiais_ajuda",
      slug: "canais-oficiais-ajuda",
      titulo: "Quais canais oficiais usar quando a solução não resolver",
      sistema: "Geral",
      categoria: "Atendimento",
      resumo: "O site de ajuda resolve dúvidas recorrentes; situações cadastrais, administrativas ou que exigem análise devem seguir pelos canais oficiais.",
      sintomas: [
        "Tentei os passos e o erro continua",
        "Preciso enviar evidências",
        "Não sei qual unidade atende"
      ],
      possiveis_causas: [],
      passos: [
        "Para erro técnico, anote sistema, etapa, data, horário e navegador e faça uma captura da tela.",
        "Para andamento ou decisão, consulte o protocolo e identifique a unidade responsável.",
        "Para orientação geral, registre a solicitação na Central 156.",
        "Compartilhe CPF, CNPJ, protocolo ou documentos somente no canal oficial que solicitar esses dados."
      ],
      quando_procurar_atendimento: "Nunca publique dados pessoais, bancários, protocolos ou documentos em comentários, avaliações ou páginas abertas.",
      palavras_chave: [
        "ajuda",
        "suporte",
        "156",
        "copi",
        "erro técnico",
        "dados pessoais"
      ],
      frequencia_historica_estimada: 0,
      status_publicacao: "APROVADO_PARA_PROTOTIPO",
      tipo_homologacao: "tecnica_assistida",
      confianca: "alta",
      validado_em: "2026-09-01",
      fontes: [
        "historico_copi",
        "central_156",
        "copi_videos"
      ],
      observacao_editorial: ""
    }
  ]
};
