import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { RefreshCw } from 'lucide-react';
import { api } from './api';
import { detalheApiParaArtigo, resumoApiParaArtigo } from './apiAdapters';
import { Artigo, Sistema, ViewMode } from './types';
import { filterArtigos, getTopDuvidasFrequentes } from './utils/search';
import { Header } from './components/Header';
import { HomePage } from './components/HomePage';
import { PortalSearch } from './components/PortalSearch';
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
      <span className="text-sm text-slate-500">Preparando as orientações para você.</span>
    </div>
  );
}

function ErrorState({ message, onRetry }: { message: string; onRetry: () => void }) {
  return (
    <div className="mx-auto my-12 max-w-xl rounded-2xl border border-rose-200 bg-white p-6 text-center shadow-sm">
      <h1 className="text-lg font-extrabold text-slate-900">Não foi possível acessar a base de ajuda</h1>
      <p className="mt-2 text-sm text-slate-600">{message}</p>
      <p className="mt-2 text-xs text-slate-500">Tente novamente em instantes ou consulte os canais oficiais de atendimento.</p>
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
  const confirmAdminHistoryExit = useRef<(() => boolean) | null>(null);

  const navigate = useCallback((path: string) => {
    window.history.pushState({}, '', path);
    window.dispatchEvent(new PopStateEvent('popstate'));
    window.scrollTo({ top: 0, behavior: 'instant' });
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

  useEffect(() => {
    if (isAdmin) return;
    const previousSize = document.documentElement.style.fontSize;
    document.documentElement.style.fontSize = `${fontSizeMultiplier * 100}%`;
    return () => { document.documentElement.style.fontSize = previousSize; };
  }, [fontSizeMultiplier, isAdmin]);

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
    const handleHistory = () => {
      if (window.location.pathname.replace(/\/$/, '') !== '/admin' &&
          confirmAdminHistoryExit.current?.() === false) {
        window.history.pushState({}, '', '/admin');
        return;
      }
      parseRoute();
    };
    window.addEventListener('popstate', handleHistory);
    return () => window.removeEventListener('popstate', handleHistory);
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

  if (isAdmin) return <AdminPage onExit={goHome} confirmHistoryExit={confirmAdminHistoryExit} />;

  return (
    <div className={`crystal-public public-portal min-h-screen flex flex-col font-sans ${highContrast ? 'portal-high-contrast bg-slate-900 text-white' : 'bg-[#F8FAFC] text-[#172033]'}`}>
      <a href="#main-content" className="sr-only focus:not-sr-only focus:absolute focus:z-50 focus:m-2 focus:rounded bg-amber-300 p-2 font-bold text-slate-900">Pular para o conteúdo principal</a>
      <Header activeSistema={selectedSistema} onSelectSistema={selectSistema} onNavigateHome={goHome} onNavigateCanais={() => navigate('/canais')} onNavigateAllArticles={() => selectSistema('Todos')} isArticleView={viewMode === 'artigo' || viewMode === '404'} highContrast={highContrast} setHighContrast={setHighContrast} fontSizeMultiplier={fontSizeMultiplier} setFontSizeMultiplier={setFontSizeMultiplier} />
      <main id="main-content" className="flex-1" tabIndex={-1}>
        {loading ? <LoadingState /> : error ? <ErrorState message={error} onRetry={() => void loadArticles()} /> : (
          <>
            {viewMode === 'inicio' && <HomePage searchQuery={searchQuery} onSearchChange={setSearchQuery} onSearch={() => navigate('/artigos')} onQuickSearch={(query) => { setSearchQuery(query); navigate('/artigos'); }} onSelectSistema={selectSistema} systemCounts={systemCounts} topArticles={topArticles} onSelectArticle={selectArticle} onAllArticles={() => selectSistema('Todos')} onChannels={() => navigate('/canais')} />}
            {viewMode === 'artigos' && (
              <div className="mx-auto max-w-6xl space-y-6 px-5 py-10 sm:px-8">
                <div className="border-b border-slate-200 pb-3"><h1 className="text-2xl font-extrabold">{selectedSistema === 'Todos' ? 'Todas as orientações' : `Orientações de ${selectedSistema}`}</h1><p className="mt-1 text-sm text-slate-600">Use a busca ou selecione um filtro.</p></div>
                <PortalSearch value={searchQuery} onChange={setSearchQuery} label="Buscar orientações" />
                <div className="flex flex-wrap gap-2">{(['Todos', 'PROCEC', 'Agenda Online', 'e-Cidadão', 'Nota Curitibana', 'Geral'] as const).map((sistema) => <button type="button" key={sistema} aria-pressed={selectedSistema === sistema} onClick={() => selectSistema(sistema)} className={`rounded-full border px-4 py-2 text-sm font-semibold ${selectedSistema === sistema ? 'border-[#123B67] bg-[#123B67] text-white' : 'border-slate-200 bg-white text-slate-700'}`}>{sistema === 'Todos' ? 'Todos os sistemas' : sistema}</button>)}</div>
                {categories.length > 0 && <div className="flex flex-wrap gap-2"><button type="button" aria-pressed={selectedCategoria === 'Todas'} onClick={() => setSelectedCategoria('Todas')} className={`rounded-full px-3 py-2 text-xs ${selectedCategoria === 'Todas' ? 'bg-[#1769AA] text-white' : 'border bg-white'}`}>Todas as categorias</button>{categories.map((category) => <button type="button" key={category} aria-pressed={selectedCategoria === category} onClick={() => setSelectedCategoria(category)} className={`rounded-full px-3 py-2 text-xs ${selectedCategoria === category ? 'bg-[#1769AA] text-white' : 'border bg-white'}`}>{category}</button>)}</div>}
                <p className="text-xs font-bold text-slate-600" role="status">{filteredArticles.length} {filteredArticles.length === 1 ? 'orientação encontrada' : 'orientações encontradas'}</p>
                {filteredArticles.length ? <div className="grid gap-5 md:grid-cols-2">{filteredArticles.map((item) => <ArticleCard key={item.id} artigo={item} onSelect={selectArticle} />)}</div> : <NoResults query={searchQuery || selectedSistema} onClearSearch={() => selectSistema('Todos')} />}
              </div>
            )}

            {articleLoading && <LoadingState />}
            {!articleLoading && viewMode === 'artigo' && selectedArticle && <ArticleDetail key={selectedArticle.id} artigo={selectedArticle} allArtigos={artigos} onBack={() => navigate('/artigos')} onSelectArticle={selectArticle} onSelectSistema={(sistema) => selectSistema(sistema)} onNavigateHome={goHome} />}
            {!articleLoading && viewMode === '404' && <NotFoundArticle slug={missingSlug} popularArticles={topArticles} onNavigateHome={goHome} onSelectArticle={selectArticle} onSearch={(query) => { setSearchQuery(query); navigate('/artigos'); }} />}
            {viewMode === 'canais' && <OfficialChannels onBack={goHome} />}
          </>
        )}
      </main>
      <Footer onNavigateAdmin={() => navigate('/admin')} />
    </div>
  );
}
