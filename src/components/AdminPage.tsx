import React, { useCallback, useEffect, useMemo, useState } from 'react';
import {
  AlertTriangle, ArrowLeft, CheckCircle2, ExternalLink, FilePlus2, ImagePlus,
  Loader2, LogOut, Plus, RefreshCw, Save, Search, Trash2, Upload,
} from 'lucide-react';
import {
  AdminArtigoDetalhe, AdminArtigoResumo, AdminSessao, ApiError, CategoriaApi,
  LinkInput, PassoInput, SalvarArtigoInput, SecaoInput, SistemaApi, api,
  urlConteudoMidiaAdmin,
} from '../api';

interface EditorState {
  artigoId: number;
  versaoLinha: string | null;
  status: 'RASCUNHO' | 'PUBLICADO' | 'ARQUIVADO';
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
}

const fieldClass = 'w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 outline-none focus:border-[#1769AA] focus:ring-2 focus:ring-blue-100';
const labelClass = 'mb-1 block text-xs font-bold text-slate-700';

function fromDetail(detail: AdminArtigoDetalhe): EditorState {
  return {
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
  };
}

function slugify(value: string) {
  return value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase()
    .replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 220);
}

function messageFrom(error: unknown) {
  if (error instanceof ApiError && error.status === 409) return 'Este artigo foi alterado em outra tela. Recarregue-o antes de salvar novamente.';
  return error instanceof Error ? error.message : 'Ocorreu um erro inesperado.';
}

export function AdminPage({ onExit }: { onExit: () => void }) {
  const [session, setSession] = useState<AdminSessao | null>(null);
  const [articles, setArticles] = useState<AdminArtigoResumo[]>([]);
  const [systems, setSystems] = useState<SistemaApi[]>([]);
  const [categories, setCategories] = useState<CategoriaApi[]>([]);
  const [detail, setDetail] = useState<AdminArtigoDetalhe | null>(null);
  const [editor, setEditor] = useState<EditorState | null>(null);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [tab, setTab] = useState<'dados' | 'conteudo' | 'midias'>('dados');
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [notice, setNotice] = useState<{ type: 'ok' | 'error'; text: string } | null>(null);
  const [mediaForm, setMediaForm] = useState({ tipo: 'VIDEO', url: '', textoAlternativo: '', legenda: '', duracaoSegundos: '', ordem: 1 });
  const [imageForm, setImageForm] = useState<{ arquivo: File | null; textoAlternativo: string; legenda: string; ordem: number }>({
    arquivo: null, textoAlternativo: '', legenda: '', ordem: 1,
  });

  const loadList = useCallback(async (query = search, status = statusFilter) => {
    const result = await api.listarArtigosAdmin({ busca: query || undefined, status: status || undefined, pagina: 1, tamanhoPagina: 100 });
    setArticles(result.itens);
  }, [search, statusFilter]);

  const bootstrap = useCallback(async () => {
    setLoading(true); setNotice(null);
    try {
      const [currentSession, currentSystems, currentCategories, list] = await Promise.all([
        api.sessaoAdmin(), api.listarSistemas(), api.listarCategorias(),
        api.listarArtigosAdmin({ pagina: 1, tamanhoPagina: 100 }),
      ]);
      setSession(currentSession); setSystems(currentSystems); setCategories(currentCategories); setArticles(list.itens);
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { void bootstrap(); }, [bootstrap]);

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
    if (!editor.titulo.trim() || !editor.slug.trim() || !editor.resumo.trim()) {
      setNotice({ type: 'error', text: 'Preencha título, slug e resumo antes de salvar.' }); return;
    }
    if (!editor.passos.length) {
      setNotice({ type: 'error', text: 'Todo artigo precisa ter pelo menos um passo.' }); return;
    }
    setSaving(true); setNotice(null);
    try {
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
        editor.secoes.map((item, index) => ({ ...item, ordem: index + 1 })),
        editor.passos.map((item, index) => ({ ...item, ordem: index + 1, titulo: item.titulo || `Passo ${index + 1}` })),
        editor.links.map((item, index) => ({ ...item, ordem: index + 1 })),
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

  const changeStatus = async (status: 'RASCUNHO' | 'PUBLICADO' | 'ARQUIVADO') => {
    if (!editor?.artigoId || !editor.versaoLinha) return;
    if (status === 'PUBLICADO' && !window.confirm('Publicar este artigo agora? Ele ficará visível no portal público.')) return;
    setSaving(true); setNotice(null);
    try {
      await api.alterarStatus(editor.artigoId, status, editor.versaoLinha);
      await loadList('', statusFilter); await selectArticle(editor.artigoId);
      setNotice({ type: 'ok', text: status === 'ARQUIVADO' ? 'Artigo arquivado. O histórico foi preservado.' : `Status alterado para ${status}.` });
    } catch (error) {
      setNotice({ type: 'error', text: messageFrom(error) });
    } finally {
      setSaving(false);
    }
  };

  const addMedia = async () => {
    if (!editor?.artigoId) { setNotice({ type: 'error', text: 'Salve o artigo antes de adicionar mídia.' }); return; }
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
    if (!editor?.artigoId || !window.confirm('Remover esta mídia do artigo?')) return;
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

  const filteredCount = useMemo(() => articles.reduce<Record<string, number>>((acc, item) => {
    acc[item.status] = (acc[item.status] ?? 0) + 1; return acc;
  }, {}), [articles]);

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
    <div className="min-h-screen bg-slate-100 text-slate-900">
      <header className="sticky top-0 z-30 border-b border-blue-900 bg-[#123B67] text-white shadow">
        <div className="mx-auto flex max-w-[1500px] items-center justify-between gap-4 px-4 py-3">
          <div className="flex items-center gap-3"><button type="button" onClick={onExit} className="rounded-lg p-2 hover:bg-white/10" aria-label="Voltar ao portal"><ArrowLeft className="h-5 w-5" /></button><div><h1 className="text-base font-extrabold sm:text-lg">Administração da Central de Ajuda</h1><p className="text-xs text-blue-200">Conteúdo armazenado no SQL Server • autenticação Windows</p></div></div>
          <div className="hidden text-right text-xs sm:block"><strong>{session.nome}</strong><p className="text-blue-200">{session.loginInstitucional} • {session.perfil}</p></div>
          <button type="button" onClick={onExit} className="rounded-lg border border-white/20 px-3 py-2 text-xs font-bold hover:bg-white/10"><LogOut className="mr-1 inline h-3.5 w-3.5" />Sair</button>
        </div>
      </header>

      {notice && <div className={`mx-auto mt-4 flex max-w-[1500px] items-start gap-2 rounded-xl border px-4 py-3 text-sm ${notice.type === 'ok' ? 'border-emerald-200 bg-emerald-50 text-emerald-900' : 'border-rose-200 bg-rose-50 text-rose-900'}`}>{notice.type === 'ok' ? <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0" /> : <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0" />}<span>{notice.text}</span></div>}

      <main className="mx-auto grid max-w-[1500px] gap-4 p-4 lg:grid-cols-[360px_1fr]">
        <aside className="h-fit rounded-2xl border border-slate-200 bg-white shadow-sm lg:sticky lg:top-20">
          <div className="border-b p-4">
            <div className="flex items-center justify-between"><div><h2 className="font-extrabold">Artigos</h2><p className="text-xs text-slate-500">{articles.length} resultados • {filteredCount.RASCUNHO ?? 0} rascunhos</p></div><button type="button" onClick={beginNew} className="rounded-lg bg-[#1769AA] p-2 text-white" title="Novo artigo"><FilePlus2 className="h-4 w-4" /></button></div>
            <div className="mt-3 flex gap-2"><div className="relative flex-1"><Search className="absolute left-2.5 top-2.5 h-4 w-4 text-slate-400" /><input value={search} onChange={(event) => setSearch(event.target.value)} onKeyDown={(event) => { if (event.key === 'Enter') void loadList(); }} placeholder="Buscar artigo…" className="w-full rounded-lg border py-2 pl-8 pr-2 text-xs" /></div><button type="button" onClick={() => void loadList()} className="rounded-lg border p-2" title="Pesquisar"><RefreshCw className="h-4 w-4" /></button></div>
            <select value={statusFilter} onChange={(event) => { setStatusFilter(event.target.value); void loadList(search, event.target.value); }} className="mt-2 w-full rounded-lg border px-2 py-2 text-xs"><option value="">Todos os status</option><option value="RASCUNHO">Rascunhos</option><option value="PUBLICADO">Publicados</option><option value="ARQUIVADO">Arquivados</option></select>
          </div>
          <div className="max-h-[calc(100vh-270px)] overflow-y-auto p-2">
            {articles.map((item) => <button type="button" key={item.artigoId} onClick={() => void selectArticle(item.artigoId)} className={`mb-1 w-full rounded-xl border p-3 text-left transition ${editor?.artigoId === item.artigoId ? 'border-blue-300 bg-blue-50' : 'border-transparent hover:bg-slate-50'}`}><div className="flex items-start justify-between gap-2"><strong className="line-clamp-2 text-sm">{item.titulo}</strong><span className={`shrink-0 rounded px-1.5 py-0.5 text-[9px] font-extrabold ${item.status === 'PUBLICADO' ? 'bg-emerald-100 text-emerald-800' : item.status === 'ARQUIVADO' ? 'bg-slate-200 text-slate-700' : 'bg-amber-100 text-amber-800'}`}>{item.status}</span></div><p className="mt-1 text-[11px] text-slate-500">{item.sistemaNome} • {item.categoriaNome}</p></button>)}
          </div>
        </aside>

        <section className="min-w-0">
          {!editor ? (
            <div className="flex min-h-[500px] flex-col items-center justify-center rounded-2xl border border-dashed border-slate-300 bg-white p-8 text-center"><FilePlus2 className="h-10 w-10 text-slate-300" /><h2 className="mt-3 font-extrabold">Selecione um artigo</h2><p className="mt-1 text-sm text-slate-500">Escolha um item da lista ou crie um novo artigo.</p></div>
          ) : (
            <div className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm">
              <div className="flex flex-col justify-between gap-3 border-b p-4 sm:flex-row sm:items-center">
                <div><div className="flex items-center gap-2"><h2 className="line-clamp-1 text-lg font-extrabold">{editor.artigoId ? editor.titulo : 'Novo artigo'}</h2><span className="rounded bg-slate-100 px-2 py-0.5 text-[10px] font-bold">{editor.status}</span></div>{editor.artigoId > 0 && <p className="text-xs text-slate-500">ID {editor.artigoId} • versão protegida por controle de concorrência</p>}</div>
                <div className="flex flex-wrap gap-2"><button type="button" disabled={saving} onClick={() => void saveAll()} className="inline-flex items-center gap-1.5 rounded-lg bg-[#1769AA] px-4 py-2 text-xs font-bold text-white disabled:opacity-50">{saving ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}Salvar tudo</button>{editor.artigoId > 0 && editor.status !== 'PUBLICADO' && <button type="button" disabled={saving} onClick={() => void changeStatus('PUBLICADO')} className="rounded-lg bg-emerald-700 px-3 py-2 text-xs font-bold text-white">Publicar</button>}{editor.artigoId > 0 && editor.status === 'PUBLICADO' && <button type="button" disabled={saving} onClick={() => void changeStatus('RASCUNHO')} className="rounded-lg border px-3 py-2 text-xs font-bold">Voltar a rascunho</button>}{editor.artigoId > 0 && editor.status !== 'ARQUIVADO' && <button type="button" disabled={saving} onClick={() => void changeStatus('ARQUIVADO')} className="rounded-lg border border-rose-200 px-3 py-2 text-xs font-bold text-rose-700">Arquivar</button>}</div>
              </div>

              <nav className="flex overflow-x-auto border-b px-4" aria-label="Seções do editor">{(['dados', 'conteudo', 'midias'] as const).map((item) => <button type="button" key={item} onClick={() => setTab(item)} className={`border-b-2 px-4 py-3 text-xs font-extrabold uppercase tracking-wide ${tab === item ? 'border-[#1769AA] text-[#1769AA]' : 'border-transparent text-slate-500'}`}>{item === 'dados' ? 'Dados principais' : item === 'conteudo' ? 'Seções, passos e links' : 'Fotos e vídeos'}</button>)}</nav>

              <div className="p-4 sm:p-6">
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
                  <EditorCollection title="Seções complementares" onAdd={() => updateEditor('secoes', [...editor.secoes, { ordem: editor.secoes.length + 1, tipo: 'OBSERVACOES', titulo: '', conteudo: '', iniciaRecolhida: true }])}>
                    {editor.secoes.map((section, index) => <div key={index} className="rounded-xl border bg-slate-50 p-4"><div className="grid gap-3 sm:grid-cols-[180px_1fr_auto]"><select value={section.tipo} onChange={(event) => updateEditor('secoes', editor.secoes.map((item, i) => i === index ? { ...item, tipo: event.target.value } : item))} className={fieldClass}><option value="SINTOMAS">Sintomas</option><option value="ANTES_DE_COMECAR">Antes de começar</option><option value="CAUSAS">Possíveis causas</option><option value="OBSERVACOES">Observações/atendimento</option></select><input value={section.titulo ?? ''} onChange={(event) => updateEditor('secoes', editor.secoes.map((item, i) => i === index ? { ...item, titulo: event.target.value || null } : item))} placeholder="Título da seção" className={fieldClass} /><button type="button" onClick={() => updateEditor('secoes', editor.secoes.filter((_, i) => i !== index))} className="rounded-lg border border-rose-200 p-2 text-rose-700" title="Remover seção"><Trash2 className="h-4 w-4" /></button></div><textarea value={section.conteudo} onChange={(event) => updateEditor('secoes', editor.secoes.map((item, i) => i === index ? { ...item, conteudo: event.target.value } : item))} rows={4} placeholder="Conteúdo. Use uma linha para cada item quando for uma lista." className={`${fieldClass} mt-3`} /><label className="mt-2 flex items-center gap-2 text-xs"><input type="checkbox" checked={section.iniciaRecolhida} onChange={(event) => updateEditor('secoes', editor.secoes.map((item, i) => i === index ? { ...item, iniciaRecolhida: event.target.checked } : item))} />Iniciar recolhida no portal</label></div>)}
                  </EditorCollection>

                  <EditorCollection title="Passo a passo" onAdd={() => updateEditor('passos', [...editor.passos, { ordem: editor.passos.length + 1, titulo: `Passo ${editor.passos.length + 1}`, instrucao: '', aviso: null }])}>
                    {editor.passos.map((step, index) => <div key={index} className="rounded-xl border bg-slate-50 p-4"><div className="flex items-center gap-3"><span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-[#123B67] text-xs font-bold text-white">{index + 1}</span><input value={step.titulo} onChange={(event) => updateEditor('passos', editor.passos.map((item, i) => i === index ? { ...item, titulo: event.target.value } : item))} placeholder="Título do passo" className={fieldClass} /><button type="button" disabled={editor.passos.length === 1} onClick={() => updateEditor('passos', editor.passos.filter((_, i) => i !== index))} className="rounded-lg border border-rose-200 p-2 text-rose-700 disabled:opacity-30"><Trash2 className="h-4 w-4" /></button></div><textarea value={step.instrucao} onChange={(event) => updateEditor('passos', editor.passos.map((item, i) => i === index ? { ...item, instrucao: event.target.value } : item))} rows={3} placeholder="Instrução detalhada" className={`${fieldClass} mt-3`} /><input value={step.aviso ?? ''} onChange={(event) => updateEditor('passos', editor.passos.map((item, i) => i === index ? { ...item, aviso: event.target.value || null } : item))} placeholder="Aviso opcional" className={`${fieldClass} mt-3`} /></div>)}
                  </EditorCollection>

                  <EditorCollection title="Links oficiais" onAdd={() => updateEditor('links', [...editor.links, { ordem: editor.links.length + 1, passoOrdem: null, titulo: '', url: 'https://' }])}>
                    {editor.links.map((link, index) => <div key={index} className="grid gap-3 rounded-xl border bg-slate-50 p-4 sm:grid-cols-[1fr_1.5fr_120px_auto]"><input value={link.titulo} onChange={(event) => updateEditor('links', editor.links.map((item, i) => i === index ? { ...item, titulo: event.target.value } : item))} placeholder="Nome do link" className={fieldClass} /><input value={link.url} onChange={(event) => updateEditor('links', editor.links.map((item, i) => i === index ? { ...item, url: event.target.value } : item))} placeholder="https://…" className={fieldClass} /><select value={link.passoOrdem ?? ''} onChange={(event) => updateEditor('links', editor.links.map((item, i) => i === index ? { ...item, passoOrdem: event.target.value ? Number(event.target.value) : null } : item))} className={fieldClass}><option value="">Artigo</option>{editor.passos.map((_, i) => <option key={i} value={i + 1}>Passo {i + 1}</option>)}</select><button type="button" onClick={() => updateEditor('links', editor.links.filter((_, i) => i !== index))} className="rounded-lg border border-rose-200 p-2 text-rose-700"><Trash2 className="h-4 w-4" /></button></div>)}
                  </EditorCollection>
                </div>}

                {tab === 'midias' && <div className="space-y-6">
                  {!editor.artigoId && <div className="rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-900">Salve o artigo antes de adicionar imagens ou vídeos.</div>}
                  <div className="rounded-xl border border-blue-200 bg-blue-50/50 p-4"><h3 className="flex items-center gap-2 font-extrabold"><Upload className="h-4 w-4 text-[#1769AA]" />Enviar imagem do computador</h3><p className="mt-1 text-xs text-slate-600">A imagem será guardada no SQL Server. Formatos aceitos: JPG, PNG e WebP, com até 5 MB.</p><div className="mt-4 grid gap-3 md:grid-cols-2"><label className="md:col-span-2"><span className={labelClass}>Arquivo *</span><input key={imageForm.arquivo?.name ?? 'sem-arquivo'} type="file" accept="image/jpeg,image/png,image/webp,.jpg,.jpeg,.png,.webp" onChange={(event) => setImageForm({ ...imageForm, arquivo: event.target.files?.[0] ?? null })} className={`${fieldClass} file:mr-3 file:rounded-md file:border-0 file:bg-blue-100 file:px-3 file:py-1 file:text-xs file:font-bold file:text-blue-900`} /></label><label><span className={labelClass}>Texto alternativo * (acessibilidade)</span><input value={imageForm.textoAlternativo} maxLength={500} onChange={(event) => setImageForm({ ...imageForm, textoAlternativo: event.target.value })} placeholder="Ex.: Tela de consulta de protocolo com o botão Buscar destacado" className={fieldClass} /></label><label><span className={labelClass}>Ordem</span><input type="number" min={1} value={imageForm.ordem} onChange={(event) => setImageForm({ ...imageForm, ordem: Number(event.target.value) })} className={fieldClass} /></label><label className="md:col-span-2"><span className={labelClass}>Legenda opcional</span><input value={imageForm.legenda} maxLength={1000} onChange={(event) => setImageForm({ ...imageForm, legenda: event.target.value })} className={fieldClass} /></label></div><button type="button" disabled={!editor.artigoId || !imageForm.arquivo || saving} onClick={() => void uploadImage()} className="mt-4 inline-flex items-center gap-1.5 rounded-lg bg-[#1769AA] px-4 py-2 text-xs font-bold text-white disabled:opacity-40">{saving ? <Loader2 className="h-4 w-4 animate-spin" /> : <Upload className="h-4 w-4" />}Enviar imagem</button></div>
                  <details className="rounded-xl border bg-slate-50 p-4"><summary className="cursor-pointer font-extrabold">Adicionar vídeo ou mídia por URL HTTPS</summary><p className="mt-2 text-xs text-slate-500">Use este modo para vídeos e conteúdos hospedados em endereço institucional aprovado.</p><div className="mt-4 grid gap-3 md:grid-cols-2"><label><span className={labelClass}>Tipo</span><select value={mediaForm.tipo} onChange={(event) => setMediaForm({ ...mediaForm, tipo: event.target.value })} className={fieldClass}><option value="VIDEO">Vídeo</option><option value="IMAGEM">Imagem externa</option><option value="ARQUIVO">Arquivo</option></select></label><label><span className={labelClass}>Ordem</span><input type="number" min={1} value={mediaForm.ordem} onChange={(event) => setMediaForm({ ...mediaForm, ordem: Number(event.target.value) })} className={fieldClass} /></label><label className="md:col-span-2"><span className={labelClass}>URL HTTPS</span><input value={mediaForm.url} onChange={(event) => setMediaForm({ ...mediaForm, url: event.target.value })} placeholder="https://…" className={fieldClass} /></label><label><span className={labelClass}>Texto alternativo</span><input value={mediaForm.textoAlternativo} onChange={(event) => setMediaForm({ ...mediaForm, textoAlternativo: event.target.value })} className={fieldClass} /></label><label><span className={labelClass}>Legenda</span><input value={mediaForm.legenda} onChange={(event) => setMediaForm({ ...mediaForm, legenda: event.target.value })} className={fieldClass} /></label></div><button type="button" disabled={!editor.artigoId || saving} onClick={() => void addMedia()} className="mt-4 inline-flex items-center gap-1.5 rounded-lg border border-blue-300 bg-white px-4 py-2 text-xs font-bold text-blue-900 disabled:opacity-40"><Plus className="h-4 w-4" />Adicionar por URL</button></details>
                  <div><h3 className="mb-3 font-extrabold">Mídias do artigo</h3><div className="grid gap-3 sm:grid-cols-2">{detail?.midias.filter((item) => item.ativa).map((media) => { const mediaUrl = media.url ?? (media.possuiConteudoBinario ? urlConteudoMidiaAdmin(media.midiaId) : null); return <article key={media.midiaId} className="overflow-hidden rounded-xl border bg-white"><div className="flex items-start justify-between gap-2 p-4"><div><span className="rounded bg-blue-50 px-2 py-0.5 text-[10px] font-extrabold text-blue-800">{media.tipo} • {media.origem}</span><h4 className="mt-2 font-bold">{media.legenda || media.textoAlternativo || `Mídia ${media.midiaId}`}</h4>{media.tamanhoBytes && <p className="mt-1 text-[11px] text-slate-500">{(media.tamanhoBytes / 1024 / 1024).toFixed(2)} MB</p>}</div><button type="button" onClick={() => void deleteMedia(media.midiaId, media.versaoLinha)} className="rounded-lg border border-rose-200 p-2 text-rose-700"><Trash2 className="h-4 w-4" /></button></div>{media.tipo === 'IMAGEM' && mediaUrl && <img src={mediaUrl} alt={media.textoAlternativo || media.legenda || 'Imagem do artigo'} className="max-h-64 w-full border-t bg-slate-50 object-contain" loading="lazy" />}{media.tipo !== 'IMAGEM' && mediaUrl && <a href={mediaUrl} target="_blank" rel="noreferrer" className="mx-4 mb-4 inline-flex items-center gap-1 break-all text-xs font-bold text-[#1769AA]">Abrir mídia <ExternalLink className="h-3 w-3" /></a>}</article>; })}</div></div>
                </div>}
              </div>
            </div>
          )}
        </section>
      </main>
    </div>
  );
}

function EditorCollection({ title, onAdd, children }: { title: string; onAdd: () => void; children: React.ReactNode }) {
  return <section><div className="mb-3 flex items-center justify-between"><h3 className="font-extrabold">{title}</h3><button type="button" onClick={onAdd} className="inline-flex items-center gap-1 rounded-lg border border-blue-200 bg-blue-50 px-3 py-1.5 text-xs font-bold text-blue-800"><Plus className="h-3.5 w-3.5" />Adicionar</button></div><div className="space-y-3">{children}</div></section>;
}
