import { Artigo } from './types';
import { ArtigoDetalheApi, ArtigoResumoApi, urlConteudoMidiaPublica } from './api';
import { contentBlocks } from './utils/contentOrder';

function normalizarSistema(nome: string): Artigo['sistema'] {
  if (nome === 'PROCEC' || nome === 'Agenda Online' || nome === 'e-Cidadão' || nome === 'Nota Curitibana') return nome;
  return 'Geral';
}

function linhas(conteudo?: string): string[] {
  return (conteudo ?? '').split(/\r?\n/).map((item) => item.trim()).filter(Boolean);
}

export function resumoApiParaArtigo(item: ArtigoResumoApi): Artigo {
  return {
    id: String(item.artigoId),
    slug: item.slug,
    titulo: item.titulo,
    sistema: normalizarSistema(item.sistemaNome),
    categoria: item.categoriaNome,
    resumo: item.resumo,
    sintomas: [],
    possiveis_causas: [],
    passos: [],
    quando_procurar_atendimento: '',
    palavras_chave: linhas(item.palavrasChave?.replace(/;/g, '\n')),
    frequencia_historica_estimada: item.destaque ? 100 : Math.max(1, 80 - (item.ordemExibicao ?? 0)),
    status_publicacao: 'PUBLICADO',
    tipo_homologacao: 'BANCO_SQL_SERVER',
    confianca: 'VALIDADO',
    validado_em: item.publicadoEm ?? item.atualizadoEm,
    fontes: [],
    observacao_editorial: '',
    atualizado_em: item.atualizadoEm,
    links_oficiais: [],
    midias: [],
  };
}

export function detalheApiParaArtigo(detalhe: ArtigoDetalheApi): Artigo {
  const artigo = resumoApiParaArtigo(detalhe.artigo);
  const secao = (tipo: string) => detalhe.secoes.find((item) => item.tipo === tipo)?.conteudo;
  return {
    ...artigo,
    revisado_em: detalhe.revisadoEm ?? undefined,
    antes_de_comecar: secao('ANTES_DE_COMECAR') ?? '',
    sintomas: linhas(secao('SINTOMAS')),
    possiveis_causas: linhas(secao('CAUSAS')),
    passos: [...detalhe.passos].sort((a, b) => a.ordem - b.ordem).map((item) => item.aviso ? `${item.instrucao}\nAtenção: ${item.aviso}` : item.instrucao),
    blocos_conteudo: contentBlocks(detalhe.secoes, detalhe.passos),
    quando_procurar_atendimento: secao('OBSERVACOES') ?? '',
    links_oficiais: detalhe.links.map((item) => ({ id: item.linkId, titulo: item.titulo, url: item.url, ordem: item.ordem })),
    midias: detalhe.midias.filter((item) => Boolean(item.url) || item.possuiConteudoBinario).map((item) => ({
      id: item.midiaId,
      tipo: item.tipo,
      url: item.url ?? urlConteudoMidiaPublica(item.midiaId),
      textoAlternativo: item.textoAlternativo,
      legenda: item.legenda,
      ordem: item.ordem,
    })),
  };
}
