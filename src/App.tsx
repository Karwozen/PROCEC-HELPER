import React, { useCallback, useEffect, useMemo, useState } from 'react';
import { ArrowRight, BookOpen, RefreshCw, Search, X } from 'lucide-react';
import { api } from './api';
import { detalheApiParaArtigo, resumoApiParaArtigo } from './apiAdapters';
import { Artigo, Sistema, ViewMode } from './types';
import { filterArtigos, getTopDuvidasFrequentes } from './utils/search';
import { Header } from './components/Header';
import { SystemCardsSection } from './components/SystemCard';
import { ArticleCard } from './components/ArticleCard';
import { ArticleDetail } from './components/ArticleDetail';
import { OfficialChannels } from './components/OfficialChannels';
import { NotFoundArticle } from './components/NotFoundArticle';
import { NoResults } from './components/NoResults';
import { Footer } from './components/Footer';
import { AdminPage } from './components/AdminPage';

function LoadingState() {
  return (
    <div className="mx-auto flex min-h-[45vh] max-w-xl flex-col items-center justify-center gap-3 px-4 text-center" role="status">
      <RefreshCw className="h-7 w-7 animate-spin text-[#1769AA]" />
      <strong className="text-slate-800">Carregando a Central de Ajuda…</strong>
      <span className="text-sm text-slate-500">Consultando os artigos publicados no SQL Server.</span>
    </div>
  );
}

function ErrorState({ message, onRetry }: { message: string; onRetry: () => void }) {
  return (
    <div className="mx-auto my-12 max-w-xl rounded-2xl border border-rose-200 bg-white p-6 text-center shadow-sm">
      <h1 className="text-lg font-extrabold text-slate-900">Não foi possível acessar a base de ajuda</h1>
      <p className="mt-2 text-sm text-slate-600">{message}</p>
      <p className="mt-2 text-xs text-slate-500">Confirme se a API está em execução em http://localhost:5080.</p>
      <button type="button" onClick={onRetry} className="mt-5 rounded-xl bg-[#1769AA] px-4 py-2 text-sm font-bold text-white hover:bg-[#123B67]">Tentar novamente</button>
    </div>
  );
}

export default function App() {
  const [isAdmin, setIsAdmin] = useState(() => window.location.pathname.replace(/\/$/, '') === '/admin');
  const [viewMode, setViewMode] = useState<ViewMode>('inicio');
  const [artigos, setArtigos] = useState<Artigo[]>([]);
  const [selectedArticle, setSelectedArticle] = useState<Artigo | null>(null);
  const [missingSlug, setMissingSlug] = useState('');
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedSistema, setSelectedSistema] = useState<Sistema | 'Todos'>('Todos');
  const [selectedCategoria, setSelectedCategoria] = useState<string | 'Todas'>('Todas');
  const [highContrast, setHighContrast] = useState(false);
  const [fontSizeMultiplier, setFontSizeMultiplier] = useState(1);
  const [loading, setLoading] = useState(true);
  const [articleLoading, setArticleLoading] = useState(false);
  const [error, setError] = useState('');

  const navigate = useCallback((path: string) => {
    window.history.pushState({}, '', path);
    window.dispatchEvent(new PopStateEvent('popstate'));
  }, []);

  const loadArticles = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const result = await api.listarArtigos({ pagina: 1, tamanhoPagina: 100, somenteDestaques: false });
      setArtigos(result.itens.map(resumoApiParaArtigo));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Falha inesperada ao consultar a API.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { void loadArticles(); }, [loadArticles]);

  const openArticleBySlug = useCallback(async (slug: string) => {
    setArticleLoading(true);
    try {
      const detail = await api.obterArtigo(slug);
      setSelectedArticle(detalheApiParaArtigo(detail));
      setMissingSlug('');
      setViewMode('artigo');
    } catch {
      setSelectedArticle(null);
      setMissingSlug(slug);
      setViewMode('404');
    } finally {
      setArticleLoading(false);
    }
  }, []);

  const parseRoute = useCallback(() => {
    const route = window.location.pathname.replace(/^\/+|\/+$/g, '');
    if (route === 'admin') {
      setIsAdmin(true);
      return;
    }
    setIsAdmin(false);
    if (!route || route === 'inicio' || route === 'index.html') {
      setViewMode('inicio'); setSelectedArticle(null); setMissingSlug('');
    } else if (route === 'canais') {
      setViewMode('canais'); setSelectedArticle(null);
    } else if (route.startsWith('artigo/')) {
      void openArticleBySlug(decodeURIComponent(route.slice(7)));
    } else if (route.startsWith('sistema/')) {
      setSelectedSistema(decodeURIComponent(route.slice(8)) as Sistema);
      setSelectedCategoria('Todas'); setSearchQuery(''); setViewMode('artigos');
    } else if (route === 'artigos') {
      setViewMode('artigos'); setSelectedArticle(null);
    } else {
      setViewMode('404'); setMissingSlug(route);
    }
  }, [openArticleBySlug]);

  useEffect(() => {
    parseRoute();
    window.addEventListener('popstate', parseRoute);
    return () => window.removeEventListener('popstate', parseRoute);
  }, [parseRoute]);

  useEffect(() => {
    let title = 'Central de Ajuda — Sistemas Digitais | Prefeitura de Curitiba';
    if (viewMode === 'artigo' && selectedArticle) title = `${selectedArticle.titulo} — Central de Ajuda COPI`;
    if (isAdmin) title = 'Administração — Central de Ajuda COPI';
    document.title = title;
  }, [viewMode, selectedArticle, isAdmin]);

  const selectArticle = useCallback((article: Artigo) => navigate(`/artigo/${article.slug}`), [navigate]);
  const selectSistema = useCallback((sistema: Sistema | 'Todos') => {
    setSelectedSistema(sistema); setSelectedCategoria('Todas'); setSearchQuery('');
    navigate(sistema === 'Todos' ? '/artigos' : `/sistema/${encodeURIComponent(sistema)}`);
  }, [navigate]);
  const goHome = useCallback(() => {
    setSelectedSistema('Todos'); setSelectedCategoria('Todas'); setSearchQuery(''); navigate('/');
  }, [navigate]);

  const filteredArticles = useMemo(() => filterArtigos(artigos, searchQuery, selectedSistema, selectedCategoria), [artigos, searchQuery, selectedSistema, selectedCategoria]);
  const topArticles = useMemo(() => getTopDuvidasFrequentes(artigos, 6), [artigos]);
  const categories = useMemo(() => Array.from(new Set(artigos.filter((item) => selectedSistema === 'Todos' || item.sistema === selectedSistema).map((item) => item.categoria))).sort(), [artigos, selectedSistema]);
  const systemCounts = useMemo(() => artigos.reduce<Partial<Record<Sistema, number>>>((acc, item) => {
    acc[item.sistema] = (acc[item.sistema] ?? 0) + 1;
    return acc;
  }, {}), [artigos]);

  if (isAdmin) return <AdminPage onExit={goHome} />;

  return (
    <div className={`min-h-screen flex flex-col font-sans ${highContrast ? 'bg-slate-900 text-white contrast-125' : 'bg-[#F8FAFC] text-[#172033]'}`} style={{ fontSize: `${fontSizeMultiplier * 100}%` }}>
      <a href="#main-content" className="sr-only focus:not-sr-only focus:absolute focus:z-50 focus:m-2 focus:rounded bg-amber-300 p-2 font-bold text-slate-900">Pular para o conteúdo principal</a>
      <Header activeSistema={selectedSistema} onSelectSistema={selectSistema} onNavigateHome={goHome} onNavigateCanais={() => navigate('/canais')} onNavigateAllArticles={() => navigate('/artigos')} isArticleView={viewMode === 'artigo' || viewMode === '404'} highContrast={highContrast} setHighContrast={setHighContrast} fontSizeMultiplier={fontSizeMultiplier} setFontSizeMultiplier={setFontSizeMultiplier} />
      <main id="main-content" className="flex-1" tabIndex={-1}>
        {loading ? <LoadingState /> : error ? <ErrorState message={error} onRetry={() => void loadArticles()} /> : (
          <>
            {viewMode === 'inicio' && (
              <div className="mx-auto max-w-5xl space-y-10 px-4 py-8 sm:py-10">
                <div className="mx-auto max-w-2xl space-y-4 text-center">
                  <h1 className="text-2xl font-extrabold tracking-tight text-[#123B67] sm:text-3xl">Como podemos ajudar você hoje?</h1>
                  <p className="text-sm text-slate-600 sm:text-base">Encontre soluções passo a passo para erros, protocolos e serviços municipais.</p>
                  <div className="relative flex items-center rounded-2xl border border-slate-200 bg-white shadow-md focus-within:border-[#1769AA] focus-within:ring-4 focus-within:ring-blue-100">
                    <Search className="ml-4 h-5 w-5 text-slate-400" />
                    <input type="search" value={searchQuery} onChange={(event) => { setSearchQuery(event.target.value); if (event.target.value) navigate('/artigos'); }} placeholder="Digite sua dúvida ou erro…" className="w-full bg-transparent px-3 py-3.5 text-sm outline-none sm:text-base" />
                    {searchQuery && <button type="button" onClick={() => setSearchQuery('')} className="mr-4 text-slate-400" aria-label="Limpar busca"><X className="h-4 w-4" /></button>}
                  </div>
                </div>

                <section className="space-y-4">
                  <div className="flex items-center gap-2.5 border-b border-slate-200 pb-2.5"><span className="flex h-6 w-6 items-center justify-center rounded-full bg-[#123B67] text-xs font-bold text-white">1</span><h2 className="font-bold">Qual sistema você está usando?</h2></div>
                  <SystemCardsSection selectedSistema={selectedSistema} onSelectSistema={selectSistema} counts={systemCounts} />
                </section>

                <section className="space-y-4">
                  <div className="flex items-center justify-between gap-3 border-b border-slate-200 pb-2.5">
                    <div className="flex items-center gap-2.5"><span className="flex h-6 w-6 items-center justify-center rounded-full bg-[#123B67] text-xs font-bold text-white">2</span><h2 className="font-bold">Problemas mais frequentes</h2></div>
                    <button type="button" onClick={() => navigate('/artigos')} className="inline-flex items-center gap-1 text-xs font-bold text-[#1769AA]">Ver todos os {artigos.length} artigos <ArrowRight className="h-4 w-4" /></button>
                  </div>
                  {topArticles.length ? <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">{topArticles.map((item) => <ArticleCard key={item.id} artigo={item} onSelect={selectArticle} isPopular />)}</div> : <div className="rounded-2xl border border-amber-200 bg-amber-50 p-5 text-sm text-amber-900"><strong>Nenhum artigo está publicado ainda.</strong><p className="mt-1">Os 29 artigos permanecem seguros como rascunho. Acesse Administração para revisar e publicar.</p></div>}
                </section>

                <section className="flex flex-col justify-between gap-4 rounded-2xl border border-blue-200 bg-blue-50/70 p-5 sm:flex-row sm:items-center">
                  <div className="flex gap-3"><span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-[#1769AA] text-xs font-bold text-white">3</span><div><h2 className="font-bold">Siga a solução passo a passo</h2><p className="mt-1 text-sm text-slate-600">Cada orientação pode incluir passos, imagens, vídeos e links oficiais.</p></div></div>
                  <button type="button" onClick={() => navigate('/artigos')} className="inline-flex items-center justify-center gap-2 rounded-xl bg-[#1769AA] px-4 py-2.5 text-sm font-bold text-white"><BookOpen className="h-4 w-4" />Explorar soluções</button>
                </section>
              </div>
            )}

            {viewMode === 'artigos' && (
              <div className="mx-auto max-w-5xl space-y-5 px-4 py-7">
                <div className="border-b border-slate-200 pb-3"><h1 className="text-2xl font-extrabold">{selectedSistema === 'Todos' ? 'Todas as orientações' : `Orientações de ${selectedSistema}`}</h1><p className="mt-1 text-sm text-slate-600">Use a busca ou selecione um filtro.</p></div>
                <div className="relative flex items-center rounded-xl border border-slate-200 bg-white"><Search className="ml-3 h-4 w-4 text-slate-400" /><input type="search" value={searchQuery} onChange={(event) => setSearchQuery(event.target.value)} placeholder="Buscar nesta lista…" className="w-full bg-transparent px-3 py-2.5 text-sm outline-none" /></div>
                <div className="flex flex-wrap gap-2">{(['Todos', 'PROCEC', 'Agenda Online', 'e-Cidadão', 'Nota Curitibana', 'Geral'] as const).map((sistema) => <button type="button" key={sistema} onClick={() => selectSistema(sistema)} className={`rounded-lg border px-3 py-1.5 text-xs font-semibold ${selectedSistema === sistema ? 'border-[#123B67] bg-[#123B67] text-white' : 'border-slate-200 bg-white text-slate-700'}`}>{sistema === 'Todos' ? 'Todos os sistemas' : sistema}</button>)}</div>
                {categories.length > 0 && <div className="flex flex-wrap gap-2"><button type="button" onClick={() => setSelectedCategoria('Todas')} className={`rounded-md px-2.5 py-1 text-xs ${selectedCategoria === 'Todas' ? 'bg-[#1769AA] text-white' : 'border bg-white'}`}>Todas as categorias</button>{categories.map((category) => <button type="button" key={category} onClick={() => setSelectedCategoria(category)} className={`rounded-md px-2.5 py-1 text-xs ${selectedCategoria === category ? 'bg-[#1769AA] text-white' : 'border bg-white'}`}>{category}</button>)}</div>}
                <p className="text-xs font-bold text-slate-600" role="status">{filteredArticles.length} orientações encontradas</p>
                {filteredArticles.length ? <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">{filteredArticles.map((item) => <ArticleCard key={item.id} artigo={item} onSelect={selectArticle} />)}</div> : <NoResults query={searchQuery || selectedSistema} onClearSearch={() => { setSearchQuery(''); setSelectedSistema('Todos'); setSelectedCategoria('Todas'); }} />}
              </div>
            )}

            {articleLoading && <LoadingState />}
            {!articleLoading && viewMode === 'artigo' && selectedArticle && <ArticleDetail artigo={selectedArticle} allArtigos={artigos} onBack={() => navigate('/artigos')} onSelectArticle={selectArticle} onSelectSistema={(sistema) => selectSistema(sistema)} onNavigateHome={goHome} />}
            {!articleLoading && viewMode === '404' && <NotFoundArticle slug={missingSlug} popularArticles={topArticles} onNavigateHome={goHome} onSelectArticle={selectArticle} onSearch={(query) => { setSearchQuery(query); navigate('/artigos'); }} />}
            {viewMode === 'canais' && <OfficialChannels onBack={goHome} />}
          </>
        )}
      </main>
      <Footer onNavigateAdmin={() => navigate('/admin')} />
    </div>
  );
}
