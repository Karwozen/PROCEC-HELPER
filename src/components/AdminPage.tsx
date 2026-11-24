import React, { useCallback, useEffect, useMemo, useState } from 'react';
import {
  AlertTriangle, ArrowLeft, CheckCircle2, ExternalLink, Eye, FilePlus2,
  Loader2, LogOut, Plus, RefreshCw, Save, Search, Send, Trash2, Upload,
  Files, Image as ImageIcon, ShieldCheck, BookOpen, ChevronRight, PencilLine,
} from 'lucide-react';
import {
  AdminArtigoDetalhe, AdminArtigoResumo, AdminSessao, ArtigoStatus, CategoriaApi,
  LinkInput, PassoInput, SalvarArtigoInput, SecaoInput, SistemaApi, api,
  urlConteudoMidiaAdmin,
} from '../api';
import { AdminArticlePreview } from './AdminArticlePreview';
import { CrystalBrand } from './CrystalVisuals';
import { ArticleContentEditor } from './ArticleContentEditor';
import { initialContentLayout, serializeOrderedContent, type ContentBlockId } from '../utils/contentOrder';

interface EditorState {
  artigoId: number;
  versaoLinha: string | null;
  status: ArtigoStatus;
  sistemaId: number;
  categoriaId: number;
  titulo: string;
  slug: string;
  resumo: string;
  palavrasChave: string;
  destaque: boolean;
  ordemExibicao: number;
  seoTitulo: string;
  seoDescricao: string;
  secoes: SecaoInput[];
  passos: PassoInput[];
  links: LinkInput[];
  layout: ContentBlockId[];
}

const fieldClass = 'crystal-field w-full rounded-xl border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100';
const labelClass = 'mb-1 block text-xs font-bold text-slate-700';

function fromDetail(detail: AdminArtigoDetalhe): EditorState {
  return {
    layout: initialContentLayout(detail.secoes.filter(item => item.ativa), detail.passos.filter(item => item.ativo)),
    artigoId: detail.artigo.artigoId,
    versaoLinha: detail.artigo.versaoLinha,
    status: detail.artigo.status,
    sistemaId: detail.artigo.sistemaId,
    categoriaId: detail.artigo.categoriaId,
    titulo: detail.artigo.titulo,
    slug: detail.artigo.slug,
    resumo: detail.artigo.resumo,
    palavrasChave: detail.artigo.palavrasChave ?? '',
    destaque: detail.artigo.destaque,
    ordemExibicao: detail.artigo.ordemExibicao,
    seoTitulo: detail.artigo.seoTitulo ?? '',
    seoDescricao: detail.artigo.seoDescricao ?? '',
    secoes: detail.secoes.filter((item) => item.ativa).sort((a, b) => a.ordem - b.ordem).map((item) => ({
      ordem: item.ordem, tipo: item.tipo, titulo: item.titulo, conteudo: item.conteudo, iniciaRecolhida: item.iniciaRecolhida,
    })),
    passos: detail.passos.filter((item) => item.ativo).sort((a, b) => a.ordem - b.ordem).map((item) => ({
      ordem: item.ordem, titulo: item.titulo, instrucao: item.instrucao, aviso: item.aviso,
    })),
    links: detail.links.filter((item) => item.ativo).sort((a, b) => a.ordem - b.ordem).map((item) => ({
      ordem: item.ordem,
      passoOrdem: detail.passos.find((passo) => passo.passoId === item.passoId)?.ordem ?? null,
      titulo: item.titulo,
      url: item.url,
    })),
  };
}

function newEditor(sistemas: SistemaApi[], categorias: CategoriaApi[]): EditorState {
  return {
    artigoId: 0, versaoLinha: null, status: 'RASCUNHO',
    sistemaId: sistemas[0]?.sistemaId ?? 0, categoriaId: categorias[0]?.categoriaId ?? 0,
    titulo: '', slug: '', resumo: '', palavrasChave: '', destaque: false, ordemExibicao: 100,
    seoTitulo: '', seoDescricao: '',
    secoes: [{ ordem: 1, tipo: 'ANTES_DE_COMECAR', titulo: 'Antes de começar', conteudo: 'Revise as informações necessárias antes de iniciar.', iniciaRecolhida: false }],
    passos: [{ ordem: 1, titulo: 'Passo 1', instrucao: 'Descreva aqui a primeira ação que o cidadão deverá realizar.', aviso: null }],
    links: [],
    layout: ['secao:1', 'passos'],
  };
}

function slugify(value: string) {
  return value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase()
    .replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 220);
}

function messageFrom(error: unknown) {
  return error instanceof Error ? error.message : 'Ocorreu um erro inesperado.';
}

const statusLabel: Record<ArtigoStatus, string> = {
  RASCUNHO: 'Rascunho',
  EM_REVISAO: 'Em revisão',
  PUBLICADO: 'Publicado',
  ARQUIVADO: 'Arquivado',
};

function statusClass(status: ArtigoStatus) {
  if (status === 'PUBLICADO') return 'bg-emerald-100 text-emerald-800';
  if (status === 'EM_REVISAO') return 'bg-blue-100 text-blue-800';
  if (status === 'ARQUIVADO') return 'bg-slate-200 text-slate-700';
  return 'bg-amber-100 text-amber-800';
}

function isHttpsUrl(value: string) {
  try {
    return new URL(value).protocol === 'https:';
  } catch {
    return false;
  }
}

function validateEditor(editor: EditorState) {
  const errors: string[] = [];
  if (editor.sistemaId <= 0) errors.push('Selecione o sistema do artigo.');
  if (editor.categoriaId <= 0) errors.push('Selecione a categoria do artigo.');
  if (!editor.titulo.trim()) errors.push('Informe o título do artigo.');
  else if (editor.titulo.length > 220) errors.push('O título deve possuir no máximo 220 caracteres.');
  if (!editor.slug.trim()) errors.push('Informe o endereço amigável (slug).');
  else if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(editor.slug)) errors.push('O slug deve conter somente letras minúsculas, números e hífens.');
  if (!editor.resumo.trim()) errors.push('Informe o resumo do artigo.');
  else if (editor.resumo.length > 1000) errors.push('O resumo deve possuir no máximo 1000 caracteres.');
  if (editor.palavrasChave.length > 1000) errors.push('As palavras-chave devem possuir no máximo 1000 caracteres.');
  if (editor.seoTitulo.length > 70 || editor.seoDescricao.length > 170) errors.push('Revise os limites dos campos de SEO.');
  if (!Number.isInteger(editor.ordemExibicao) || editor.ordemExibicao < 0) errors.push('A ordem de exibição deve ser um número inteiro igual ou maior que zero.');
  if (editor.secoes.length > 30 || editor.passos.length > 100 || editor.links.length > 100) errors.push('O artigo ultrapassou o limite de seções, passos ou links.');
  if (editor.secoes.some((item) => !item.conteudo.trim() || item.conteudo.length > 4000 || (item.titulo?.length ?? 0) > 200)) errors.push('Preencha as seções e respeite os limites de título e conteúdo.');
  if (!editor.passos.length) errors.push('Inclua pelo menos um passo.');
  if (editor.passos.some((item) => !item.titulo.trim() || item.titulo.length > 200 || !item.instrucao.trim() || item.instrucao.length > 4000 || (item.aviso?.length ?? 0) > 1000)) errors.push('Todos os passos precisam de título e instrução dentro dos limites permitidos.');
  if (editor.links.some((item) => !item.titulo.trim() || item.titulo.length > 200 || item.url.length > 2048 || !isHttpsUrl(item.url))) errors.push('Todos os links precisam de nome e endereço HTTPS válido.');
  return errors;
}

export function AdminPage({ onExit }: { onExit: () => void }) {
  const [session, setSession] = useState<AdminSessao | null>(null);
  const [articles, setArticles] = useState<AdminArtigoResumo[]>([]);
  const [overviewArticles, setOverviewArticles] = useState<AdminArtigoResumo[]>([]);
  const [systems, setSystems] = useState<SistemaApi[]>([]);
  const [categories, setCategories] = useState<CategoriaApi[]>([]);
  const [detail, setDetail] = useState<AdminArtigoDetalhe | null>(null);
  const [editor, setEditor] = useState<EditorState | null>(null);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [tab, setTab] = useState<'dados' | 'conteudo' | 'midias'>('dados');
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [showPreview, setShowPreview] = useState(false);
  const [notice, setNotice] = useState<{ type: 'ok' | 'error'; text: string } | null>(null);
  const hasPendingChanges = useMemo(() => Boolean(editor && detail &&
    JSON.stringify(editor) !== JSON.stringify(fromDetail(detail))), [editor, detail]);
  const [mediaForm, setMediaForm] = useState({ tipo: 'VIDEO', url: '', textoAlternativo: '', legenda: '', duracaoSegundos: '', ordem: 1 });
  const [imageForm, setImageForm] = useState<{ arquivo: File | null; textoAlternativo: string; legenda: string; ordem: number }>({
    arquivo: null, textoAlternativo: '', legenda: '', ordem: 1,
  });

  const loadList = useCallback(async (query = search, status = statusFilter) => {
    const [result, overview] = await Promise.all([
      api.listarArtigosAdmin({ busca: query || undefined, status: status || undefined, pagina: 1, tamanhoPagina: 100 }),
      query || status ? api.listarArtigosAdmin({ pagina: 1, tamanhoPagina: 100 }) : Promise.resolve(null),
    ]);
    setArticles(result.itens);
    setOverviewArticles((overview ?? result).itens);
  }, [search, statusFilter]);

  const bootstrap = useCallback(async () => {
    setLoading(true); setNotice(null);
    try {
      const [currentSession, currentSystems, currentCategories, list] = await Promise.all([
        api.sessaoAdmin(), api.listarSistemas(), api.listarCategorias(),
        api.listarArtigosAdmin({ pagina: 1, tamanhoPagina: 100 }),
      ]);
      setSession(currentSession); setSystems(currentSystems); setCategories(currentCategories); setArticles(list.itens); setOverviewArticles(list.itens);
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { void bootstrap(); }, [bootstrap]);

  const editorId = editor?.artigoId;
  useEffect(() => {
    if (editorId !== undefined && window.matchMedia('(max-width: 1000px)').matches) {
      document.getElementById('admin-editor')?.scrollIntoView({ block: 'start', behavior: 'instant' });
    }
  }, [editorId]);

  const selectArticle = async (id: number) => {
    setLoading(true); setNotice(null);
    try {
      const current = await api.obterArtigoAdmin(id);
      setDetail(current); setEditor(fromDetail(current)); setTab('dados');
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setLoading(false);
    }
  };

  const beginNew = () => {
    setDetail(null); setEditor(newEditor(systems, categories)); setTab('dados'); setNotice(null);
  };

  const updateEditor = <K extends keyof EditorState>(key: K, value: EditorState[K]) => {
    setEditor((current) => current ? { ...current, [key]: value } : current);
  };

  const saveAll = async () => {
    if (!editor) return;
    if (editor.status !== 'RASCUNHO') {
      setNotice({ type: 'error', text: 'Devolva o artigo para rascunho antes de editar ou salvar o conteúdo.' });
      return;
    }
    const errors = validateEditor(editor);
    if (errors.length) {
      setNotice({ type: 'error', text: errors[0] });
      return;
    }
    setSaving(true); setNotice(null);
    try {
      const content = serializeOrderedContent(editor);
      const header: SalvarArtigoInput = {
        sistemaId: editor.sistemaId, categoriaId: editor.categoriaId,
        titulo: editor.titulo.trim(), slug: editor.slug.trim(), resumo: editor.resumo.trim(),
        palavrasChave: editor.palavrasChave.trim() || null, textoBuscaNormalizado: null,
        destaque: editor.destaque, ordemExibicao: editor.ordemExibicao,
        seoTitulo: editor.seoTitulo.trim() || null, seoDescricao: editor.seoDescricao.trim() || null,
        versaoLinha: editor.versaoLinha,
      };
      const savedHeader = editor.artigoId
        ? await api.salvarArtigo(editor.artigoId, header)
        : await api.criarArtigo(header);
      await api.salvarConteudo(
        savedHeader.artigoId,
        content.secoes,
        content.passos,
        content.links,
        savedHeader.versaoLinha,
      );
      await loadList('', statusFilter);
      await selectArticle(savedHeader.artigoId);
      setNotice({ type: 'ok', text: 'Artigo e conteúdo salvos no SQL Server com sucesso.' });
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setSaving(false);
    }
  };

  const changeStatus = async (status: ArtigoStatus) => {
    if (!editor?.artigoId || !editor.versaoLinha) return;
    if (hasPendingChanges) {
      setNotice({ type: 'error', text: 'Há alterações não salvas. Use Salvar tudo antes de alterar o status do artigo.' });
      return;
    }
    if ((status === 'EM_REVISAO' || status === 'PUBLICADO') && validateEditor(editor).length) {
      setNotice({ type: 'error', text: `Corrija os campos indicados antes de ${status === 'PUBLICADO' ? 'publicar' : 'enviar para revisão'}.` });
      return;
    }
    if (status === 'PUBLICADO' && !window.confirm('Publicar este artigo agora? Ele ficará visível no portal público.')) return;
    setSaving(true); setNotice(null);
    try {
      await api.alterarStatus(editor.artigoId, status, editor.versaoLinha);
      await loadList('', statusFilter); await selectArticle(editor.artigoId);
      const text = status === 'ARQUIVADO'
        ? 'Artigo arquivado. O histórico foi preservado.'
        : status === 'EM_REVISAO'
          ? 'Artigo enviado para revisão.'
          : `Status alterado para ${statusLabel[status].toLowerCase()}.`;
      setNotice({ type: 'ok', text });
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setSaving(false);
    }
  };

  const addMedia = async () => {
    if (!editor?.artigoId) { setNotice({ type: 'error', text: 'Salve o artigo antes de adicionar mídia.' }); return; }
    if (editor.status !== 'RASCUNHO') { setNotice({ type: 'error', text: 'Devolva o artigo para rascunho antes de alterar mídias.' }); return; }
    if (!mediaForm.url.startsWith('https://')) { setNotice({ type: 'error', text: 'A URL da mídia deve começar com https://.' }); return; }
    setSaving(true);
    try {
      await api.criarMidia(editor.artigoId, {
        tipo: mediaForm.tipo, url: mediaForm.url, textoAlternativo: mediaForm.textoAlternativo || null,
        legenda: mediaForm.legenda || null, duracaoSegundos: mediaForm.duracaoSegundos ? Number(mediaForm.duracaoSegundos) : null,
        ordem: mediaForm.ordem, versaoLinha: null,
      });
      setMediaForm({ tipo: 'VIDEO', url: '', textoAlternativo: '', legenda: '', duracaoSegundos: '', ordem: (detail?.midias.length ?? 0) + 2 });
      await selectArticle(editor.artigoId);
      setNotice({ type: 'ok', text: 'Mídia vinculada ao artigo.' });
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setSaving(false);
    }
  };

  const uploadImage = async () => {
    if (!editor?.artigoId) { setNotice({ type: 'error', text: 'Salve o artigo antes de enviar uma imagem.' }); return; }
    if (editor.status !== 'RASCUNHO') { setNotice({ type: 'error', text: 'Devolva o artigo para rascunho antes de alterar mídias.' }); return; }
    if (!imageForm.arquivo) { setNotice({ type: 'error', text: 'Selecione uma imagem JPG, PNG ou WebP.' }); return; }
    if (imageForm.arquivo.size > 5 * 1024 * 1024) { setNotice({ type: 'error', text: 'A imagem deve possuir no máximo 5 MB.' }); return; }
    if (!imageForm.textoAlternativo.trim()) { setNotice({ type: 'error', text: 'Descreva a imagem no campo de texto alternativo.' }); return; }
    setSaving(true); setNotice(null);
    try {
      await api.criarImagem(
        editor.artigoId,
        imageForm.arquivo,
        imageForm.textoAlternativo.trim(),
        imageForm.legenda.trim(),
        imageForm.ordem,
      );
      setImageForm({ arquivo: null, textoAlternativo: '', legenda: '', ordem: (detail?.midias.length ?? 0) + 2 });
      await selectArticle(editor.artigoId);
      setNotice({ type: 'ok', text: 'Imagem enviada e armazenada no SQL Server com sucesso.' });
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setSaving(false);
    }
  };

  const deleteMedia = async (id: number, version: string) => {
    if (!editor?.artigoId) return;
    if (editor.status !== 'RASCUNHO') { setNotice({ type: 'error', text: 'Devolva o artigo para rascunho antes de alterar mídias.' }); return; }
    if (!window.confirm('Remover esta mídia do artigo?')) return;
    setSaving(true);
    try {
      await api.desativarMidia(id, version); await selectArticle(editor.artigoId);
      setNotice({ type: 'ok', text: 'Mídia removida. O registro de auditoria foi preservado.' });
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setSaving(false);
    }
  };

  const overviewCount = useMemo(() => overviewArticles.reduce<Record<string, number>>((acc, item) => {
    acc[item.status] = (acc[item.status] ?? 0) + 1; return acc;
  }, {}), [overviewArticles]);

  const validationErrors = useMemo(() => editor ? validateEditor(editor) : [], [editor]);
  const isEditable = editor?.status === 'RASCUNHO';
  const canPublish = session?.perfil === 'PUBLICADOR' || session?.perfil === 'ADMINISTRADOR';
  const canArchive = canPublish;
  const selectedSystem = systems.find((item) => item.sistemaId === editor?.sistemaId)?.nome ?? '';
  const selectedCategory = categories.find((item) => item.categoriaId === editor?.categoriaId)?.nome ?? '';

  if (loading && !session) {
    return <div className="flex min-h-screen items-center justify-center bg-slate-100"><div className="text-center"><Loader2 className="mx-auto h-8 w-8 animate-spin text-[#1769AA]" /><p className="mt-3 text-sm font-semibold text-slate-700">Validando sua conta institucional…</p></div></div>;
  }

  if (!session) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-slate-100 p-4">
        <div className="max-w-lg rounded-2xl border border-rose-200 bg-white p-7 text-center shadow-lg">
          <AlertTriangle className="mx-auto h-10 w-10 text-rose-600" />
          <h1 className="mt-3 text-xl font-extrabold text-slate-900">Acesso administrativo indisponível</h1>
          <p className="mt-2 text-sm text-slate-600">{notice?.text || 'Não foi possível validar sua conta Windows.'}</p>
          <div className="mt-5 flex justify-center gap-2"><button onClick={onExit} className="rounded-lg border px-4 py-2 text-sm font-bold">Voltar</button><button onClick={() => void bootstrap()} className="rounded-lg bg-[#1769AA] px-4 py-2 text-sm font-bold text-white">Tentar novamente</button></div>
        </div>
      </div>
    );
  }

  return (
    <div className="crystal-admin text-slate-900">
      <a href="#admin-workspace" className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-50 focus:rounded-xl focus:bg-white focus:p-3">Pular para a gestão de artigos</a>
      <aside className="crystal-admin-sidebar" aria-label="Navegação administrativa">
        <button type="button" onClick={onExit} className="crystal-admin-brand" aria-label="Voltar ao portal"><CrystalBrand compact /><span>Central de Ajuda<small>COPI · Administração</small></span></button>
        <span className="crystal-sidebar-caption">ÁREA DE TRABALHO</span>
        <nav aria-label="Áreas da administração">
          <a href="#admin-list" onClick={() => setTab('dados')} className="crystal-sidebar-link" aria-current={tab !== 'midias' ? 'page' : undefined}><Files size={18} aria-hidden="true" />Artigos<ChevronRight size={14} aria-hidden="true" /></a>
          <button type="button" onClick={() => setTab('midias')} disabled={!editor} className="crystal-sidebar-link" aria-pressed={tab === 'midias'} title={!editor ? 'Selecione um artigo para acessar as mídias' : undefined}><ImageIcon size={18} aria-hidden="true" />Mídias do artigo</button>
          <button type="button" onClick={onExit} className="crystal-sidebar-link"><ExternalLink size={18} aria-hidden="true" />Ver portal público</button>
        </nav>
        <div className="crystal-sidebar-note"><ShieldCheck size={23} aria-hidden="true" /><strong>Conteúdo com cuidado</strong><p>Revise, publique e mantenha as orientações sempre claras.</p></div>
        <div className="crystal-admin-session"><span><ShieldCheck size={15} aria-hidden="true" />Sessão institucional</span><strong>{session.perfil}</strong><button type="button" onClick={onExit}><ArrowLeft size={15} aria-hidden="true" />Voltar ao portal</button></div>
      </aside>
      <div className="crystal-admin-workspace" id="admin-workspace">
        <header className="crystal-admin-heading crystal-enter"><div><p className="crystal-overline">CENTRAL DE AJUDA / ARTIGOS</p><h1>Gestão de artigos</h1><p>Crie, revise e publique orientações para quem precisa.</p></div><button type="button" onClick={beginNew} className="crystal-button" disabled={saving}><Plus size={17} aria-hidden="true" />Novo artigo</button></header>
        <div className="crystal-metrics crystal-enter" aria-label="Resumo dos artigos carregados">
          <div className="crystal-panel"><span className="crystal-icon crystal-icon-blue"><Files aria-hidden="true" /></span><div><span>Artigos carregados</span><strong>{overviewArticles.length}</strong></div></div>
          <div className="crystal-panel"><span className="crystal-icon crystal-icon-blue"><PencilLine aria-hidden="true" /></span><div><span>Rascunhos</span><strong>{overviewCount.RASCUNHO ?? 0}</strong></div></div>
          <div className="crystal-panel"><span className="crystal-icon crystal-icon-mint"><CheckCircle2 aria-hidden="true" /></span><div><span>Publicados</span><strong>{overviewCount.PUBLICADO ?? 0}</strong></div></div>
        </div>

      {notice && <div role={notice.type === 'error' ? 'alert' : 'status'} className={`my-4 flex items-start gap-2 rounded-xl border px-4 py-3 text-sm ${notice.type === 'ok' ? 'border-emerald-200 bg-emerald-50 text-emerald-900' : 'border-rose-200 bg-rose-50 text-rose-900'}`}>{notice.type === 'ok' ? <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0" /> : <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0" />}<span>{notice.text}</span></div>}

      <main className="crystal-admin-grid" aria-busy={loading}>
        <aside id="admin-list" aria-label="Lista de artigos" className="crystal-article-list crystal-panel">
          <div className="border-b p-4">
            <div className="flex items-center justify-between"><div><h2 className="font-extrabold">Seus artigos</h2><p className="text-xs text-slate-500" role="status">{articles.length} {articles.length === 1 ? 'resultado' : 'resultados'} nesta lista</p></div><span className="rounded-lg bg-blue-50 p-2 text-blue-600"><Files size={17} aria-hidden="true" /></span></div>
            <div className="mt-3 flex gap-2"><div className="relative flex-1"><Search className="absolute left-2.5 top-2.5 h-4 w-4 text-slate-400" /><input value={search} onChange={(event) => setSearch(event.target.value)} onKeyDown={(event) => { if (event.key === 'Enter') void loadList(); }} placeholder="Buscar artigo…" aria-label="Buscar artigo" className="w-full rounded-lg border py-2 pl-8 pr-2 text-xs" /></div><button type="button" onClick={() => void loadList()} className="rounded-lg border p-2" title="Pesquisar" aria-label="Pesquisar artigos"><RefreshCw className="h-4 w-4" /></button></div>
            <select aria-label="Filtrar por status" value={statusFilter} onChange={(event) => { setStatusFilter(event.target.value); void loadList(search, event.target.value); }} className="mt-2 w-full rounded-lg border px-2 py-2 text-xs"><option value="">Todos os status</option><option value="RASCUNHO">Rascunhos</option><option value="EM_REVISAO">Em revisão</option><option value="PUBLICADO">Publicados</option><option value="ARQUIVADO">Arquivados</option></select>
          </div>
          <div className="crystal-list-scroll">
            {articles.map((item) => <button type="button" key={item.artigoId} disabled={saving || loading} aria-pressed={editor?.artigoId === item.artigoId} onClick={() => void selectArticle(item.artigoId)} className={`crystal-article-row ${editor?.artigoId === item.artigoId ? 'is-selected' : ''}`}><span className="crystal-row-icon"><BookOpen size={17} aria-hidden="true" /></span><span className="min-w-0 flex-1"><strong className="line-clamp-2 text-sm">{item.titulo}</strong><span className="mt-1 block text-[11px] text-slate-500">{item.sistemaNome} · {new Date(item.atualizadoEm).toLocaleDateString('pt-BR')}</span><span className={`mt-2 inline-flex rounded-full px-2 py-0.5 text-[10px] font-bold ${statusClass(item.status)}`}>{statusLabel[item.status]}</span></span><ChevronRight size={14} className="shrink-0 text-blue-400" aria-hidden="true" /></button>)}
            {!articles.length && <div className="p-6 text-center text-sm text-slate-500"><Search className="mx-auto mb-3 text-blue-400" aria-hidden="true" /><strong className="block text-slate-800">Nenhum artigo encontrado</strong><p className="mt-2">Tente outro termo ou selecione todos os status.</p></div>}
          </div>
        </aside>

        <section id="admin-editor" className="crystal-editor min-w-0" aria-label="Editor de artigo">
          {!editor ? (
            <div className="crystal-panel crystal-editor-empty"><span className="crystal-icon crystal-icon-blue"><PencilLine aria-hidden="true" /></span><p className="crystal-overline mt-6">ESPAÇO DE EDIÇÃO</p><h2>Uma boa orientação<br />começa por aqui.</h2><p>Selecione um artigo na lista para revisar seu conteúdo ou crie uma nova orientação.</p><button type="button" onClick={beginNew} className="crystal-button mt-5"><Plus size={16} aria-hidden="true" />Criar novo artigo</button></div>
          ) : (
            <div className="crystal-editor-panel crystal-panel">
              <div className="flex flex-col justify-between gap-3 border-b p-4 sm:flex-row sm:items-center">
                <div><div className="flex items-center gap-2"><h2 className="line-clamp-1 text-lg font-extrabold">{editor.artigoId ? editor.titulo : 'Novo artigo'}</h2><span className={`rounded px-2 py-0.5 text-[10px] font-bold ${statusClass(editor.status)}`}>{statusLabel[editor.status]}</span></div>{editor.artigoId > 0 && <p className="text-xs text-slate-500">ID {editor.artigoId} • versão protegida por controle de concorrência</p>}</div>
                <div className="flex flex-wrap gap-2">
                  <button type="button" onClick={() => setShowPreview(true)} className="inline-flex items-center gap-1.5 rounded-lg border border-blue-200 bg-blue-50 px-3 py-2 text-xs font-bold text-blue-900"><Eye className="h-4 w-4" />Pré-visualizar</button>
                  <button type="button" disabled={saving || !isEditable} onClick={() => void saveAll()} className="crystal-button inline-flex items-center gap-1.5 rounded-lg bg-[#1769AA] px-4 py-2 text-xs font-bold text-white disabled:opacity-50">{saving ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}Salvar tudo</button>
                  {editor.artigoId > 0 && editor.status === 'RASCUNHO' && <button type="button" disabled={saving || validationErrors.length > 0} onClick={() => void changeStatus('EM_REVISAO')} className="crystal-button inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-3 py-2 text-xs font-bold text-white disabled:opacity-40"><Send className="h-4 w-4" />Enviar para revisão</button>}
                  {editor.artigoId > 0 && editor.status === 'EM_REVISAO' && canPublish && <button type="button" disabled={saving || validationErrors.length > 0} onClick={() => void changeStatus('PUBLICADO')} className="rounded-lg bg-emerald-700 px-3 py-2 text-xs font-bold text-white disabled:opacity-40">Publicar</button>}
                  {editor.artigoId > 0 && editor.status !== 'RASCUNHO' && editor.status !== 'ARQUIVADO' && <button type="button" disabled={saving} onClick={() => void changeStatus('RASCUNHO')} className="rounded-lg border px-3 py-2 text-xs font-bold">Devolver para rascunho</button>}
                  {editor.artigoId > 0 && editor.status === 'ARQUIVADO' && canPublish && <button type="button" disabled={saving} onClick={() => void changeStatus('RASCUNHO')} className="rounded-lg border px-3 py-2 text-xs font-bold">Restaurar como rascunho</button>}
                  {editor.artigoId > 0 && editor.status !== 'ARQUIVADO' && canArchive && <button type="button" disabled={saving} onClick={() => void changeStatus('ARQUIVADO')} className="rounded-lg border border-rose-200 px-3 py-2 text-xs font-bold text-rose-700">Arquivar</button>}
                </div>
              </div>

              {validationErrors.length > 0 && <div className="border-b border-amber-200 bg-amber-50 px-4 py-3 sm:px-6"><div className="flex items-start gap-2 text-sm text-amber-950"><AlertTriangle className="mt-0.5 h-4 w-4 shrink-0" /><div><strong>Antes de enviar para revisão, corrija:</strong><ul className="mt-1 list-disc space-y-0.5 pl-5">{validationErrors.map((error) => <li key={error}>{error}</li>)}</ul></div></div></div>}

              {!isEditable && <div className="border-b border-blue-200 bg-blue-50 px-4 py-3 text-sm text-blue-950 sm:px-6"><strong>Conteúdo protegido.</strong> Para realizar alterações, use o botão <strong>Devolver para rascunho</strong>. A pré-visualização continua disponível.</div>}

              <nav className="crystal-editor-tabs" aria-label="Seções do editor">{(['dados', 'conteudo', 'midias'] as const).map((item) => <button type="button" key={item} aria-pressed={tab === item} onClick={() => setTab(item)}>{item === 'dados' ? 'Dados principais' : item === 'conteudo' ? 'Seções, passos e links' : 'Fotos e vídeos'}</button>)}</nav>

              <fieldset disabled={!isEditable || saving || loading} className={`p-4 sm:p-6 ${!isEditable ? 'opacity-70' : ''}`}>
                {tab === 'dados' && <div className="grid gap-4 md:grid-cols-2">
                  <label className="md:col-span-2"><span className={labelClass}>Título *</span><input value={editor.titulo} onChange={(event) => { const titulo = event.target.value; updateEditor('titulo', titulo); if (!editor.artigoId) updateEditor('slug', slugify(titulo)); }} maxLength={220} className={fieldClass} /></label>
                  <label><span className={labelClass}>Sistema *</span><select value={editor.sistemaId} onChange={(event) => updateEditor('sistemaId', Number(event.target.value))} className={fieldClass}>{systems.map((item) => <option key={item.sistemaId} value={item.sistemaId}>{item.nome}</option>)}</select></label>
                  <label><span className={labelClass}>Categoria *</span><select value={editor.categoriaId} onChange={(event) => updateEditor('categoriaId', Number(event.target.value))} className={fieldClass}>{categories.map((item) => <option key={item.categoriaId} value={item.categoriaId}>{item.nome}</option>)}</select></label>
                  <label className="md:col-span-2"><span className={labelClass}>Endereço amigável (slug) *</span><input value={editor.slug} onChange={(event) => updateEditor('slug', slugify(event.target.value))} maxLength={220} className={fieldClass} /></label>
                  <label className="md:col-span-2"><span className={labelClass}>Resumo * ({editor.resumo.length}/1000)</span><textarea value={editor.resumo} onChange={(event) => updateEditor('resumo', event.target.value)} maxLength={1000} rows={4} className={fieldClass} /></label>
                  <label className="md:col-span-2"><span className={labelClass}>Palavras-chave (separadas por ponto e vírgula)</span><input value={editor.palavrasChave} onChange={(event) => updateEditor('palavrasChave', event.target.value)} className={fieldClass} /></label>
                  <label><span className={labelClass}>Ordem de exibição</span><input type="number" min={0} value={editor.ordemExibicao} onChange={(event) => updateEditor('ordemExibicao', Number(event.target.value))} className={fieldClass} /></label>
                  <label className="flex items-end gap-2 pb-2"><input type="checkbox" checked={editor.destaque} onChange={(event) => updateEditor('destaque', event.target.checked)} className="h-4 w-4" /><span className="text-sm font-semibold">Exibir como destaque</span></label>
                  <label><span className={labelClass}>Título SEO ({editor.seoTitulo.length}/70)</span><input value={editor.seoTitulo} onChange={(event) => updateEditor('seoTitulo', event.target.value)} maxLength={70} className={fieldClass} /></label>
                  <label><span className={labelClass}>Descrição SEO ({editor.seoDescricao.length}/170)</span><textarea value={editor.seoDescricao} onChange={(event) => updateEditor('seoDescricao', event.target.value)} maxLength={170} rows={2} className={fieldClass} /></label>
                </div>}

                {tab === 'conteudo' && <div className="space-y-8">
                  <ArticleContentEditor value={editor} disabled={!isEditable || saving || loading} fieldClass={fieldClass} onChange={content => setEditor(current => current && current.status === 'RASCUNHO' ? { ...current, ...content } : current)} />

                  <EditorCollection title="Links oficiais" onAdd={() => updateEditor('links', [...editor.links, { ordem: editor.links.length + 1, passoOrdem: null, titulo: '', url: 'https://' }])}>
                    {editor.links.map((link, index) => <div key={index} className="grid gap-3 rounded-xl border bg-slate-50 p-4 sm:grid-cols-[1fr_1.5fr_120px_auto]"><input value={link.titulo} onChange={(event) => updateEditor('links', editor.links.map((item, i) => i === index ? { ...item, titulo: event.target.value } : item))} placeholder="Nome do link" className={fieldClass} /><input value={link.url} onChange={(event) => updateEditor('links', editor.links.map((item, i) => i === index ? { ...item, url: event.target.value } : item))} placeholder="https://…" className={fieldClass} /><select value={link.passoOrdem ?? ''} onChange={(event) => updateEditor('links', editor.links.map((item, i) => i === index ? { ...item, passoOrdem: event.target.value ? Number(event.target.value) : null } : item))} className={fieldClass}><option value="">Artigo</option>{editor.passos.map((step, i) => <option key={step.ordem} value={step.ordem}>Passo {i + 1}</option>)}</select><button type="button" onClick={() => updateEditor('links', editor.links.filter((_, i) => i !== index))} className="rounded-lg border border-rose-200 p-2 text-rose-700"><Trash2 className="h-4 w-4" /></button></div>)}
                  </EditorCollection>
                </div>}

                {tab === 'midias' && <div className="space-y-6">
                  {!editor.artigoId && <div className="rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-900">Salve o artigo antes de adicionar imagens ou vídeos.</div>}
                  <div className="rounded-xl border border-blue-200 bg-blue-50/50 p-4"><h3 className="flex items-center gap-2 font-extrabold"><Upload className="h-4 w-4 text-[#1769AA]" />Enviar imagem do computador</h3><p className="mt-1 text-xs text-slate-600">A imagem será guardada no SQL Server. Formatos aceitos: JPG, PNG e WebP, com até 5 MB.</p><div className="mt-4 grid gap-3 md:grid-cols-2"><label className="md:col-span-2"><span className={labelClass}>Arquivo *</span><input key={imageForm.arquivo?.name ?? 'sem-arquivo'} type="file" accept="image/jpeg,image/png,image/webp,.jpg,.jpeg,.png,.webp" onChange={(event) => setImageForm({ ...imageForm, arquivo: event.target.files?.[0] ?? null })} className={`${fieldClass} file:mr-3 file:rounded-md file:border-0 file:bg-blue-100 file:px-3 file:py-1 file:text-xs file:font-bold file:text-blue-900`} /></label><label><span className={labelClass}>Texto alternativo * (acessibilidade)</span><input value={imageForm.textoAlternativo} maxLength={500} onChange={(event) => setImageForm({ ...imageForm, textoAlternativo: event.target.value })} placeholder="Ex.: Tela de consulta de protocolo com o botão Buscar destacado" className={fieldClass} /></label><label><span className={labelClass}>Ordem</span><input type="number" min={1} value={imageForm.ordem} onChange={(event) => setImageForm({ ...imageForm, ordem: Number(event.target.value) })} className={fieldClass} /></label><label className="md:col-span-2"><span className={labelClass}>Legenda opcional</span><input value={imageForm.legenda} maxLength={1000} onChange={(event) => setImageForm({ ...imageForm, legenda: event.target.value })} className={fieldClass} /></label></div><button type="button" disabled={!editor.artigoId || !imageForm.arquivo || saving} onClick={() => void uploadImage()} className="crystal-button mt-4 inline-flex items-center gap-1.5 rounded-lg bg-[#1769AA] px-4 py-2 text-xs font-bold text-white disabled:opacity-40">{saving ? <Loader2 className="h-4 w-4 animate-spin" /> : <Upload className="h-4 w-4" />}Enviar imagem</button></div>
                  <details className="rounded-xl border bg-slate-50 p-4"><summary className="cursor-pointer font-extrabold">Adicionar vídeo ou mídia por URL HTTPS</summary><p className="mt-2 text-xs text-slate-500">Use este modo para vídeos e conteúdos hospedados em endereço institucional aprovado.</p><div className="mt-4 grid gap-3 md:grid-cols-2"><label><span className={labelClass}>Tipo</span><select value={mediaForm.tipo} onChange={(event) => setMediaForm({ ...mediaForm, tipo: event.target.value })} className={fieldClass}><option value="VIDEO">Vídeo</option><option value="IMAGEM">Imagem externa</option><option value="ARQUIVO">Arquivo</option></select></label><label><span className={labelClass}>Ordem</span><input type="number" min={1} value={mediaForm.ordem} onChange={(event) => setMediaForm({ ...mediaForm, ordem: Number(event.target.value) })} className={fieldClass} /></label><label className="md:col-span-2"><span className={labelClass}>URL HTTPS</span><input value={mediaForm.url} onChange={(event) => setMediaForm({ ...mediaForm, url: event.target.value })} placeholder="https://…" className={fieldClass} /></label><label><span className={labelClass}>Texto alternativo</span><input value={mediaForm.textoAlternativo} onChange={(event) => setMediaForm({ ...mediaForm, textoAlternativo: event.target.value })} className={fieldClass} /></label><label><span className={labelClass}>Legenda</span><input value={mediaForm.legenda} onChange={(event) => setMediaForm({ ...mediaForm, legenda: event.target.value })} className={fieldClass} /></label></div><button type="button" disabled={!editor.artigoId || saving} onClick={() => void addMedia()} className="mt-4 inline-flex items-center gap-1.5 rounded-lg border border-blue-300 bg-white px-4 py-2 text-xs font-bold text-blue-900 disabled:opacity-40"><Plus className="h-4 w-4" />Adicionar por URL</button></details>
                  <div><h3 className="mb-3 font-extrabold">Mídias do artigo</h3><div className="grid gap-3 sm:grid-cols-2">{detail?.midias.filter((item) => item.ativa).map((media) => { const mediaUrl = media.url ?? (media.possuiConteudoBinario ? urlConteudoMidiaAdmin(media.midiaId) : null); return <article key={media.midiaId} className="overflow-hidden rounded-xl border bg-white"><div className="flex items-start justify-between gap-2 p-4"><div><span className="rounded bg-blue-50 px-2 py-0.5 text-[10px] font-extrabold text-blue-800">{media.tipo} • {media.origem}</span><h4 className="mt-2 font-bold">{media.legenda || media.textoAlternativo || `Mídia ${media.midiaId}`}</h4>{media.tamanhoBytes && <p className="mt-1 text-[11px] text-slate-500">{(media.tamanhoBytes / 1024 / 1024).toFixed(2)} MB</p>}</div><button type="button" onClick={() => void deleteMedia(media.midiaId, media.versaoLinha)} className="rounded-lg border border-rose-200 p-2 text-rose-700"><Trash2 className="h-4 w-4" /></button></div>{media.tipo === 'IMAGEM' && mediaUrl && <img src={mediaUrl} alt={media.textoAlternativo || media.legenda || 'Imagem do artigo'} className="max-h-64 w-full border-t bg-slate-50 object-contain" loading="lazy" />}{media.tipo !== 'IMAGEM' && mediaUrl && <a href={mediaUrl} target="_blank" rel="noreferrer" className="mx-4 mb-4 inline-flex items-center gap-1 break-all text-xs font-bold text-[#1769AA]">Abrir mídia <ExternalLink className="h-3 w-3" /></a>}</article>; })}</div></div>
                </div>}
              </fieldset>
            </div>
          )}
        </section>
      </main>
      </div>
      {showPreview && editor && <AdminArticlePreview
        artigo={editor}
        sistemaNome={selectedSystem}
        categoriaNome={selectedCategory}
        midias={detail?.midias ?? []}
        mediaUrl={(media) => media.url ?? (media.possuiConteudoBinario ? urlConteudoMidiaAdmin(media.midiaId) : null)}
        onClose={() => setShowPreview(false)}
      />}
    </div>
  );
}

function EditorCollection({ title, onAdd, children }: { title: string; onAdd: () => void; children: React.ReactNode }) {
  return <section><div className="mb-3 flex items-center justify-between"><h3 className="font-extrabold">{title}</h3><button type="button" onClick={onAdd} className="inline-flex items-center gap-1 rounded-lg border border-blue-200 bg-blue-50 px-3 py-1.5 text-xs font-bold text-blue-800"><Plus className="h-3.5 w-3.5" />Adicionar</button></div><div className="space-y-3">{children}</div></section>;
}
