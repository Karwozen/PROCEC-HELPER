export type Sistema = 'PROCEC' | 'Agenda Online' | 'e-Cidadão' | 'Nota Curitibana' | 'Geral';

export interface ArtigoLink {
  id: number;
  titulo: string;
  url: string;
  ordem: number;
}

export interface ArtigoMidia {
  id: number;
  tipo: string;
  url: string | null;
  textoAlternativo: string | null;
  legenda: string | null;
  ordem: number;
}

export interface Fonte {
  tipo: 'oficial' | 'base_historica';
  titulo: string;
  url: string | null;
  descricao?: string;
  consultado_em: string;
}

export interface Artigo {
  id: string;
  slug: string;
  titulo: string;
  sistema: Sistema;
  categoria: string;
  resumo: string;
  sintomas: string[];
  possiveis_causas: string[];
  passos: string[];
  quando_procurar_atendimento: string;
  palavras_chave: string[];
  frequencia_historica_estimada: number;
  status_publicacao: string;
  tipo_homologacao: string;
  confianca: string;
  validado_em: string;
  fontes: string[];
  observacao_editorial: string;
  antes_de_comecar?: string;
  atualizado_em?: string;
  revisado_em?: string;
  links_oficiais?: ArtigoLink[];
  midias?: ArtigoMidia[];
  blocos_conteudo?: ({ kind: 'steps' } | { kind: 'section'; section: {
    ordem: number; tipo: string; titulo: string | null; conteudo: string; iniciaRecolhida: boolean;
  } })[];
}

export interface LinkOficial {
  rotulo: string;
  url: string;
}

export interface ConfiguracaoSite {
  titulo: string;
  subtitulo: string;
  texto_busca: string;
  aviso_global: string;
  rodape: string;
  navegacao: string[];
  cores_sugeridas: {
    azul_escuro: string;
    azul: string;
    verde: string;
    fundo: string;
    texto: string;
    branco: string;
  };
  requisitos: string[];
  links_oficiais: LinkOficial[];
}

export interface BaseCopiData {
  metadados: {
    nome: string;
    versao: string;
    gerado_em: string;
    idioma: string;
    homologacao: string;
    escopo: string;
    origem_historica: {
      conversas_processadas: number;
      periodo: string;
      mensagens_processadas: number;
      anexos_nao_incluidos: boolean;
      deduplicacao: string;
    };
    quantidade_artigos_publicos: number;
    sistemas: Record<string, number>;
    categorias: Record<string, number>;
    regra_editorial: string;
  };
  configuracao_site: ConfiguracaoSite;
  fontes: Record<string, Fonte>;
  artigos: Artigo[];
}

export type ViewMode = 'inicio' | 'artigos' | 'artigo' | 'canais' | 'sistema' | '404';

export interface FilterState {
  searchQuery: string;
  selectedSistema: Sistema | 'Todos';
  selectedCategoria: string | 'Todas';
}
