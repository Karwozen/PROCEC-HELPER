const configuredBaseUrl = ((import.meta as ImportMeta & {
  env?: Record<string, string | undefined>;
}).env?.VITE_API_BASE_URL)?.trim();

export const API_BASE_URL = configuredBaseUrl
  ? configuredBaseUrl.replace(/\/$/, '')
  : '';

export class ApiError extends Error {
  constructor(
    message: string,
    public readonly status: number,
    public readonly details?: unknown,
  ) {
    super(message);
    this.name = 'ApiError';
  }
}

async function request<T>(path: string, init: RequestInit = {}): Promise<T> {
  const isFormData = typeof FormData !== 'undefined' && init.body instanceof FormData;
  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...init,
    credentials: 'include',
    headers: {
      ...(init.body && !isFormData ? { 'Content-Type': 'application/json' } : {}),
      ...init.headers,
    },
  });

  if (!response.ok) {
    let details: unknown;
    try {
      details = await response.json();
    } catch {
      details = undefined;
    }

    const problemMessage = typeof details === 'object' && details !== null
      ? 'mensagem' in details
        ? String((details as { mensagem: unknown }).mensagem)
        : 'detail' in details && (details as { detail: unknown }).detail
          ? String((details as { detail: unknown }).detail)
          : 'title' in details && (details as { title: unknown }).title
            ? String((details as { title: unknown }).title)
            : null
      : null;

    const message = problemMessage
      ?? (response.status === 401 || response.status === 403
        ? 'Seu usuário Windows não possui autorização para acessar esta área.'
        : response.status >= 500
          ? 'O serviço está temporariamente indisponível. Tente novamente em alguns instantes.'
          : `A API retornou o erro ${response.status}.`);

    throw new ApiError(message, response.status, details);
  }

  if (response.status === 204) return undefined as T;
  return response.json() as Promise<T>;
}

export interface PagedResult<T> {
  itens: T[];
  total: number;
  pagina: number;
  tamanhoPagina: number;
}

export interface SistemaApi {
  sistemaId: number;
  nome: string;
  sigla: string | null;
  descricao: string | null;
  ordemExibicao: number;
  quantidadeArtigosPublicados: number;
}

export interface CategoriaApi {
  categoriaId: number;
  nome: string;
  slug: string;
  descricao: string | null;
  ordemExibicao: number;
  quantidadeArtigosPublicados: number;
}

export interface ArtigoResumoApi {
  artigoId: number;
  titulo: string;
  slug: string;
  resumo: string;
  palavrasChave: string | null;
  destaque: boolean;
  ordemExibicao?: number;
  seoTitulo: string | null;
  seoDescricao: string | null;
  publicadoEm: string | null;
  atualizadoEm: string;
  sistemaNome: string;
  sistemaSigla: string | null;
  categoriaNome: string;
  categoriaSlug: string;
}

export interface SecaoApi {
  secaoId: number;
  tipo: string;
  titulo: string | null;
  conteudo: string;
  ordem: number;
  iniciaRecolhida: boolean;
}

export interface PassoApi {
  passoId: number;
  ordem: number;
  titulo: string;
  instrucao: string;
  aviso: string | null;
}

export interface MidiaApi {
  midiaId: number;
  artigoId: number | null;
  secaoId: number | null;
  passoId: number | null;
  tipo: string;
  origem: string;
  nomeOriginal: string | null;
  mimeType: string | null;
  url: string | null;
  tamanhoBytes: number | null;
  textoAlternativo: string | null;
  legenda: string | null;
  duracaoSegundos: number | null;
  ordem: number;
  possuiConteudoBinario: boolean;
}

export interface LinkApi {
  linkId: number;
  passoId: number | null;
  titulo: string;
  url: string;
  ordem: number;
}

export interface ArtigoDetalheApi {
  artigo: ArtigoResumoApi;
  secoes: SecaoApi[];
  passos: PassoApi[];
  midias: MidiaApi[];
  links: LinkApi[];
  revisadoEm?: string | null;
}

export interface AdminSessao {
  autenticado: boolean;
  usuarioAdminId: number;
  nome: string;
  email: string | null;
  loginInstitucional: string;
  perfil: string;
}

export type ArtigoStatus = 'RASCUNHO' | 'EM_REVISAO' | 'PUBLICADO' | 'ARQUIVADO';

export interface ResumoEditorial {
  contagens: Partial<Record<ArtigoStatus, number>>;
  feedback: {
    artigoId: number;
    titulo: string;
    sistemaNome: string;
    resolveu: number;
    naoResolveu: number;
  }[];
}

export interface AdminArtigoResumo extends ArtigoResumoApi {
  status: ArtigoStatus;
  numeroVersaoAtual: number;
  criadoEm: string;
  arquivadoEm: string | null;
  versaoLinha: string;
  sistemaId: number;
  categoriaId: number;
}

export interface AdminSecao extends SecaoApi {
  ativa: boolean;
  versaoLinha: string;
}

export interface AdminPasso extends PassoApi {
  ativo: boolean;
  versaoLinha: string;
}

export interface AdminMidia extends MidiaApi {
  ativa: boolean;
  versaoLinha: string;
}

export interface AdminLink extends LinkApi {
  ativo: boolean;
}

export interface AdminVersao {
  artigoVersaoId: number;
  numeroVersao: number;
  motivo: string | null;
  criadaPorId: number | null;
  criadaEm: string;
}

export interface AdminArtigoDetalhe {
  artigo: AdminArtigoResumo & {
    textoBuscaNormalizado: string | null;
    arquivadoEm: string | null;
  };
  secoes: AdminSecao[];
  passos: AdminPasso[];
  midias: AdminMidia[];
  links: AdminLink[];
  versoes: AdminVersao[];
}

export interface SalvarArtigoInput {
  sistemaId: number;
  categoriaId: number;
  titulo: string;
  slug: string;
  resumo: string;
  palavrasChave: string | null;
  textoBuscaNormalizado: string | null;
  destaque: boolean;
  ordemExibicao: number;
  seoTitulo: string | null;
  seoDescricao: string | null;
  versaoLinha: string | null;
}

export interface SecaoInput {
  ordem: number;
  tipo: string;
  titulo: string | null;
  conteudo: string;
  iniciaRecolhida: boolean;
}

export interface PassoInput {
  ordem: number;
  titulo: string;
  instrucao: string;
  aviso: string | null;
}

export interface LinkInput {
  ordem: number;
  passoOrdem: number | null;
  titulo: string;
  url: string;
}

export interface OperacaoMidia {
  midiaId: number;
  artigoId: number;
  tipo: string;
  url: string | null;
  ativa: boolean;
  versaoLinha: string;
}

export function urlConteudoMidiaPublica(midiaId: number) {
  return `${API_BASE_URL}/api/publico/midias/${midiaId}/conteudo`;
}

export function urlConteudoMidiaAdmin(midiaId: number) {
  return `${API_BASE_URL}/api/admin/midias/${midiaId}/conteudo`;
}

export const api = {
  saude: () => request<{ status: string; banco: string; instanteUtc: string }>('/api/saude'),
  listarSistemas: () => request<SistemaApi[]>('/api/publico/sistemas'),
  listarCategorias: (sistema?: string) =>
    request<CategoriaApi[]>(`/api/publico/categorias${sistema ? `?sistema=${encodeURIComponent(sistema)}` : ''}`),
  listarArtigos: (params: Record<string, string | number | boolean | undefined> = {}) => {
    const query = new URLSearchParams();
    Object.entries(params).forEach(([key, value]) => {
      if (value !== undefined && value !== '') query.set(key, String(value));
    });
    return request<PagedResult<ArtigoResumoApi>>(`/api/publico/artigos?${query}`);
  },
  obterArtigo: (slug: string) => request<ArtigoDetalheApi>(`/api/publico/artigos/${encodeURIComponent(slug)}`),
  consultarFeedback: (slug: string, signal: AbortSignal) =>
    request<{ resolvido: boolean | null }>(`/api/publico/artigos/${encodeURIComponent(slug)}/feedback`, { signal }),
  registrarFeedback: (slug: string, resolvido: boolean, dispositivo: string) =>
    request<{ feedbackId: number; resolvido: boolean }>(`/api/publico/artigos/${encodeURIComponent(slug)}/feedback`, {
      method: 'POST',
      body: JSON.stringify({ resolvido, dispositivo }),
    }),
  sessaoAdmin: () => request<AdminSessao>('/api/admin/sessao'),
  resumoEditorial: () => request<ResumoEditorial>('/api/admin/resumo-editorial'),
  listarArtigosAdmin: (params: Record<string, string | number | undefined> = {}) => {
    const query = new URLSearchParams();
    Object.entries(params).forEach(([key, value]) => {
      if (value !== undefined && value !== '') query.set(key, String(value));
    });
    return request<PagedResult<AdminArtigoResumo>>(`/api/admin/artigos?${query}`);
  },
  obterArtigoAdmin: (id: number) => request<AdminArtigoDetalhe>(`/api/admin/artigos/${id}`),
  criarArtigo: (input: SalvarArtigoInput) => request<{ artigoId: number; status: string; numeroVersaoAtual: number; versaoLinha: string }>('/api/admin/artigos', {
    method: 'POST', body: JSON.stringify(input),
  }),
  salvarArtigo: (id: number, input: SalvarArtigoInput) => request<{ artigoId: number; status: string; numeroVersaoAtual: number; versaoLinha: string }>(`/api/admin/artigos/${id}`, {
    method: 'PUT', body: JSON.stringify(input),
  }),
  salvarConteudo: (id: number, secoes: SecaoInput[], passos: PassoInput[], links: LinkInput[], versaoLinha: string) =>
    request<{ artigoId: number; numeroVersaoAtual: number; versaoLinha: string }>(`/api/admin/artigos/${id}/conteudo`, {
      method: 'PUT', body: JSON.stringify({ secoes, passos, links, versaoLinha }),
    }),
  alterarStatus: (id: number, status: string, versaoLinha: string) =>
    request<{ artigoId: number; status: string; publicadoEm: string | null; arquivadoEm: string | null; numeroVersaoAtual: number; versaoLinha: string }>(`/api/admin/artigos/${id}/status`, {
      method: 'PATCH', body: JSON.stringify({ status, versaoLinha }),
    }),
  criarMidia: (artigoId: number, input: { tipo: string; url: string; textoAlternativo: string | null; legenda: string | null; duracaoSegundos: number | null; ordem: number; versaoLinha: null }) =>
    request<OperacaoMidia>(`/api/admin/artigos/${artigoId}/midias`, { method: 'POST', body: JSON.stringify(input) }),
  criarImagem: (artigoId: number, arquivo: File, textoAlternativo: string, legenda: string, ordem: number) => {
    const formData = new FormData();
    formData.append('arquivo', arquivo);
    formData.append('textoAlternativo', textoAlternativo);
    formData.append('legenda', legenda);
    formData.append('ordem', String(ordem));
    return request<OperacaoMidia>(`/api/admin/artigos/${artigoId}/imagens`, {
      method: 'POST',
      body: formData,
    });
  },
  atualizarMidia: (artigoId: number, midiaId: number, input: { tipo: string; url: string; textoAlternativo: string | null; legenda: string | null; duracaoSegundos: number | null; ordem: number; versaoLinha: string }) =>
    request(`/api/admin/artigos/${artigoId}/midias/${midiaId}`, { method: 'PUT', body: JSON.stringify(input) }),
  desativarMidia: (midiaId: number, versaoLinha: string) =>
    request<void>(`/api/admin/midias/${midiaId}/desativar`, { method: 'POST', body: JSON.stringify({ versaoLinha }) }),
};
