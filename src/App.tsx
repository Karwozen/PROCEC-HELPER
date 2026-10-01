import React, { useState, useEffect, useMemo, useCallback } from 'react';
import { 
  Artigo, 
  Sistema, 
  ViewMode 
} from './types';
import { BASE_COPI_DATA } from './data/baseCopi';
import { 
  filterArtigos, 
  getTopDuvidasFrequentes 
} from './utils/search';
import { Header } from './components/Header';
import { SystemCardsSection } from './components/SystemCard';
import { ArticleCard } from './components/ArticleCard';
import { ArticleDetail } from './components/ArticleDetail';
import { OfficialChannels } from './components/OfficialChannels';
import { NotFoundArticle } from './components/NotFoundArticle';
import { NoResults } from './components/NoResults';
import { Footer } from './components/Footer';
import { 
  Search, 
  X, 
  ArrowRight, 
  Sparkles, 
  Filter, 
  Layers, 
  BookOpen, 
  PhoneCall, 
  ExternalLink,
  CheckCircle2,
  ChevronRight
} from 'lucide-react';

export default function App() {
  // Navigation & View State
  const [viewMode, setViewMode] = useState<ViewMode>('inicio');
  const [selectedArticle, setSelectedArticle] = useState<Artigo | null>(null);
  const [missingSlug, setMissingSlug] = useState<string>('');

  // Filters & Search
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedSistema, setSelectedSistema] = useState<Sistema | 'Todos'>('Todos');
  const [selectedCategoria, setSelectedCategoria] = useState<string | 'Todas'>('Todas');

  // Accessibility State
  const [highContrast, setHighContrast] = useState(false);
  const [fontSizeMultiplier, setFontSizeMultiplier] = useState(1);

  // Helper to parse route from current URL path or hash
  const parseCurrentRoute = useCallback(() => {
    let route = window.location.pathname.replace(/^\/+/, '');
    const hash = window.location.hash.replace(/^#\/?/, '');

    if (!route || route === 'index.html') {
      route = hash;
    }

    if (!route || route === 'inicio') {
      setViewMode('inicio');
      setSelectedArticle(null);
      setMissingSlug('');
    } else if (route === 'canais') {
      setViewMode('canais');
      setSelectedArticle(null);
      setMissingSlug('');
    } else if (route.startsWith('artigo/')) {
      const slug = route.replace('artigo/', '').trim();
      const found = BASE_COPI_DATA.artigos.find((a) => a.slug === slug || a.id === slug);
      if (found) {
        setSelectedArticle(found);
        setViewMode('artigo');
        setMissingSlug('');
      } else {
        setMissingSlug(slug);
        setSelectedArticle(null);
        setViewMode('404');
      }
    } else if (route.startsWith('sistema/')) {
      const sysName = decodeURIComponent(route.replace('sistema/', '')).trim() as Sistema;
      if (['PROCEC', 'Agenda Online', 'e-Cidadão', 'Nota Curitibana', 'Geral'].includes(sysName)) {
        setSelectedSistema(sysName);
        setSelectedCategoria('Todas');
        setSearchQuery('');
        setViewMode('artigos');
        setSelectedArticle(null);
        setMissingSlug('');
      } else {
        setViewMode('artigos');
      }
    } else if (route === 'artigos') {
      setViewMode('artigos');
      setSelectedArticle(null);
      setMissingSlug('');
    }
  }, []);

  // Listen to popstate and hashchange
  useEffect(() => {
    parseCurrentRoute();
    window.addEventListener('popstate', parseCurrentRoute);
    window.addEventListener('hashchange', parseCurrentRoute);
    return () => {
      window.removeEventListener('popstate', parseCurrentRoute);
      window.removeEventListener('hashchange', parseCurrentRoute);
    };
  }, [parseCurrentRoute]);

  // Navigate helper
  const navigateTo = useCallback((path: string, hashAlias?: string) => {
    try {
      window.history.pushState({}, '', path);
    } catch {
      if (hashAlias) {
        window.location.hash = hashAlias;
      }
    }
    parseCurrentRoute();
  }, [parseCurrentRoute]);

  // Dynamic Title, Meta and Canonical updates
  useEffect(() => {
    let title = 'Central de Ajuda — Sistemas Digitais | Prefeitura de Curitiba';
    let description = 'Portal público guiado de autoatendimento para dúvidas e erros dos sistemas digitais da Prefeitura de Curitiba (PROCEC, Agenda Online, e-Cidadão, Nota Curitibana).';
    let canonicalUrl = 'https://copi.curitiba.pr.gov.br/';

    if (viewMode === 'artigo' && selectedArticle) {
      title = `${selectedArticle.titulo} — Central de Ajuda | COPI — Prefeitura de Curitiba`;
      description = selectedArticle.resumo;
      canonicalUrl = `https://copi.curitiba.pr.gov.br/artigo/${selectedArticle.slug}`;
    } else if (viewMode === 'canais') {
      title = 'Canais Oficiais e Suporte — Central de Ajuda COPI | Prefeitura de Curitiba';
      description = 'Canais oficiais de suporte da Prefeitura Municipal de Curitiba: PROCEC, Agenda Online, e-Cidadão, Nota Curitibana e Central 156.';
      canonicalUrl = 'https://copi.curitiba.pr.gov.br/canais';
    } else if (viewMode === 'artigos') {
      if (selectedSistema !== 'Todos') {
        title = `${selectedSistema} — Orientações | Central de Ajuda COPI`;
        canonicalUrl = `https://copi.curitiba.pr.gov.br/sistema/${encodeURIComponent(selectedSistema)}`;
      } else {
        title = 'Todos os Artigos e Orientações — Central de Ajuda COPI | Prefeitura de Curitiba';
        canonicalUrl = 'https://copi.curitiba.pr.gov.br/artigos';
      }
    } else if (viewMode === '404') {
      title = 'Artigo não encontrado — Central de Ajuda COPI | Prefeitura de Curitiba';
    }

    document.title = title;

    let metaDesc = document.querySelector('meta[name="description"]');
    if (!metaDesc) {
      metaDesc = document.createElement('meta');
      metaDesc.setAttribute('name', 'description');
      document.head.appendChild(metaDesc);
    }
    metaDesc.setAttribute('content', description);

    let ogTitle = document.querySelector('meta[property="og:title"]');
    if (ogTitle) ogTitle.setAttribute('content', title);

    let ogDesc = document.querySelector('meta[property="og:description"]');
    if (ogDesc) ogDesc.setAttribute('content', description);

    let canonicalLink = document.getElementById('canonical-link') as HTMLLinkElement | null;
    if (canonicalLink) {
      canonicalLink.href = canonicalUrl;
    }
  }, [viewMode, selectedArticle, selectedSistema]);

  // Action: Select Article
  const handleSelectArticle = useCallback((artigo: Artigo) => {
    setSelectedArticle(artigo);
    setViewMode('artigo');
    setMissingSlug('');
    navigateTo(`/artigo/${artigo.slug}`, `artigo/${artigo.slug}`);
  }, [navigateTo]);

  // Action: Select System (Clears previous search per Item 4)
  const handleSelectSistema = useCallback((sistema: Sistema | 'Todos') => {
    setSelectedSistema(sistema);
    setSelectedCategoria('Todas');
    setSearchQuery('');
    setSelectedArticle(null);
    setMissingSlug('');
    if (sistema === 'Todos') {
      setViewMode('artigos');
      navigateTo('/artigos', 'artigos');
    } else {
      setViewMode('artigos');
      navigateTo(`/sistema/${encodeURIComponent(sistema)}`, `sistema/${encodeURIComponent(sistema)}`);
    }
  }, [navigateTo]);

  // Action: Navigate Home (Clears search & filters)
  const handleNavigateHome = useCallback(() => {
    setViewMode('inicio');
    setSelectedArticle(null);
    setSelectedSistema('Todos');
    setSelectedCategoria('Todas');
    setSearchQuery('');
    setMissingSlug('');
    navigateTo('/', 'inicio');
  }, [navigateTo]);

  // Action: Navigate Channels
  const handleNavigateCanais = useCallback(() => {
    setViewMode('canais');
    setSelectedArticle(null);
    setSearchQuery('');
    setSelectedCategoria('Todas');
    setMissingSlug('');
    navigateTo('/canais', 'canais');
  }, [navigateTo]);

  // Action: Navigate All Articles
  const handleNavigateAllArticles = useCallback(() => {
    setViewMode('artigos');
    setSelectedSistema('Todos');
    setSelectedCategoria('Todas');
    setSearchQuery('');
    setSelectedArticle(null);
    setMissingSlug('');
    navigateTo('/artigos', 'artigos');
  }, [navigateTo]);

  // Search input change handler
  const handleSearchChange = (query: string) => {
    setSearchQuery(query);
    if (query.trim().length > 0 && viewMode !== 'artigos') {
      setViewMode('artigos');
      setSelectedArticle(null);
      setMissingSlug('');
      navigateTo('/artigos', 'artigos');
    }
  };

  // Filtered articles list
  const filteredArtigos = useMemo(() => {
    return filterArtigos(
      BASE_COPI_DATA.artigos,
      searchQuery,
      selectedSistema,
      selectedCategoria
    );
  }, [searchQuery, selectedSistema, selectedCategoria]);

  // 4 a 6 problemas mais acessados na página inicial (Item 5 da Home)
  const topDuvidasHome = useMemo(() => {
    return getTopDuvidasFrequentes(BASE_COPI_DATA.artigos, 6);
  }, []);

  // Available categories for selected system
  const availableCategorias = useMemo(() => {
    const relevantArtigos = selectedSistema === 'Todos'
      ? BASE_COPI_DATA.artigos
      : BASE_COPI_DATA.artigos.filter(a => a.sistema === selectedSistema);
    
    return Array.from(new Set(relevantArtigos.map(a => a.categoria))).sort();
  }, [selectedSistema]);

  return (
    <div 
      className={`min-h-screen flex flex-col font-sans transition-colors ${
        highContrast 
          ? 'bg-slate-900 text-white filter contrast-125' 
          : 'bg-[#F8FAFC] text-[#172033]'
      }`}
      style={{ fontSize: `${fontSizeMultiplier * 100}%` }}
    >
      {/* Skip Link for Accessibility */}
      <a 
        href="#main-content" 
        className="sr-only focus:not-sr-only focus:absolute focus:top-2 focus:left-2 focus:bg-amber-300 focus:text-slate-900 focus:p-2 focus:z-50 focus:rounded-md font-bold"
      >
        Pular para o conteúdo principal
      </a>

      {/* 1. Header Compacto com Acessibilidade e Identidade */}
      <Header
        activeSistema={selectedSistema}
        onSelectSistema={handleSelectSistema}
        onNavigateHome={handleNavigateHome}
        onNavigateCanais={handleNavigateCanais}
        onNavigateAllArticles={handleNavigateAllArticles}
        isArticleView={viewMode === 'artigo' || viewMode === '404'}
        highContrast={highContrast}
        setHighContrast={setHighContrast}
        fontSizeMultiplier={fontSizeMultiplier}
        setFontSizeMultiplier={setFontSizeMultiplier}
      />

      {/* 2. Main Content Area */}
      <main id="main-content" className="flex-1 w-full" tabIndex={-1}>
        
        {/* VIEW 1: NOVA EXPERIÊNCIA DA PÁGINA INICIAL (JORNADA GUIADA EM 3 MOMENTOS) */}
        {viewMode === 'inicio' && (
          <div className="max-w-5xl mx-auto px-4 py-8 sm:py-10 space-y-12">
            
            {/* Apresentação & Busca Principal (Único H1 da página inicial) */}
            <div className="text-center space-y-4 max-w-2xl mx-auto">
              <h1 className="text-2xl sm:text-3xl font-extrabold text-[#123B67] tracking-tight">
                Como podemos ajudar você hoje?
              </h1>
              <p className="text-sm sm:text-base text-slate-600">
                Encontre soluções passo a passo para erros, protocolos e serviços municipais.
              </p>

              {/* Campo de Busca Principal Integrado */}
              <div className="pt-2">
                <div className="relative flex items-center shadow-md rounded-2xl bg-white border border-slate-200 focus-within:border-[#1769AA] focus-within:ring-3 focus-within:ring-blue-100 transition-all">
                  <div className="pl-4 text-slate-400 pointer-events-none">
                    <Search className="w-5 h-5" aria-hidden="true" />
                  </div>
                  <input
                    type="search"
                    value={searchQuery}
                    onChange={(e) => handleSearchChange(e.target.value)}
                    placeholder="Digite sua dúvida ou erro (ex: anexar documento, senha, IPTU...)"
                    className="w-full pl-3 pr-10 py-3.5 bg-transparent text-slate-900 placeholder:text-slate-400 text-sm sm:text-base rounded-2xl focus:outline-none"
                    aria-label="Buscar na central de ajuda"
                  />
                  {searchQuery && (
                    <button
                      type="button"
                      onClick={() => setSearchQuery('')}
                      className="pr-4 text-slate-400 hover:text-slate-700"
                      aria-label="Limpar busca"
                    >
                      <X className="w-4 h-4" />
                    </button>
                  )}
                </div>
              </div>
            </div>

            {/* MOMENTO 1: Qual sistema você está usando? */}
            <section aria-labelledby="momento1-heading" className="space-y-4">
              <div className="flex items-center gap-2.5 border-b border-slate-200 pb-2.5">
                <span className="flex items-center justify-center w-6 h-6 rounded-full bg-[#123B67] text-white text-xs font-bold shrink-0">
                  1
                </span>
                <h2 id="momento1-heading" className="text-base sm:text-lg font-bold text-[#172033]">
                  Qual sistema você está usando?
                </h2>
              </div>

              {/* Cards simples dos sistemas */}
              <SystemCardsSection 
                selectedSistema={selectedSistema}
                onSelectSistema={handleSelectSistema}
              />
            </section>

            {/* MOMENTO 2: O que aconteceu? (4 a 6 problemas mais acessados) */}
            <section aria-labelledby="momento2-heading" className="space-y-4">
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 border-b border-slate-200 pb-2.5">
                <div className="flex items-center gap-2.5">
                  <span className="flex items-center justify-center w-6 h-6 rounded-full bg-[#123B67] text-white text-xs font-bold shrink-0">
                    2
                  </span>
                  <div>
                    <h2 id="momento2-heading" className="text-base sm:text-lg font-bold text-[#172033]">
                      O que aconteceu? (Problemas mais frequentes)
                    </h2>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={handleNavigateAllArticles}
                  className="inline-flex items-center gap-1 text-xs sm:text-sm font-bold text-[#1769AA] hover:text-[#123B67] focus:outline-none focus:underline"
                >
                  <span>Ver todos os {BASE_COPI_DATA.artigos.length} artigos</span>
                  <ArrowRight className="w-4 h-4" />
                </button>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                {topDuvidasHome.map((artigo) => (
                  <ArticleCard
                    key={artigo.id}
                    artigo={artigo}
                    onSelect={handleSelectArticle}
                    isPopular={true}
                  />
                ))}
              </div>
            </section>

            {/* MOMENTO 3: Siga a solução passo a passo (Chamada institucional) */}
            <section aria-label="Passo 3: Siga a solução" className="bg-blue-50/70 border border-blue-200/80 rounded-2xl p-5 sm:p-6">
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div className="flex items-start gap-3">
                  <span className="flex items-center justify-center w-6 h-6 rounded-full bg-[#1769AA] text-white text-xs font-bold shrink-0 mt-0.5">
                    3
                  </span>
                  <div>
                    <h2 className="text-sm sm:text-base font-bold text-slate-900">
                      Siga a solução passo a passo guiada
                    </h2>
                    <p className="text-xs sm:text-sm text-slate-600 mt-0.5">
                      Cada artigo possui instruções passo a passo, vídeos explicativos e links diretos para os canais oficiais.
                    </p>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={handleNavigateAllArticles}
                  className="inline-flex items-center justify-center gap-2 px-4 py-2.5 bg-[#1769AA] hover:bg-[#123B67] text-white text-xs sm:text-sm font-bold rounded-xl shadow-xs transition-colors shrink-0 focus:outline-none focus:ring-2 focus:ring-amber-300"
                >
                  <BookOpen className="w-4 h-4" />
                  <span>Explorar todas as soluções</span>
                </button>
              </div>
            </section>
          </div>
        )}

        {/* VIEW 2: LISTAGEM COMPLETA DE ARTIGOS (FILTRO LIMPO) */}
        {viewMode === 'artigos' && (
          <div className="max-w-5xl mx-auto px-4 py-6 sm:py-8 space-y-6">
            
            {/* Cabeçalho da Listagem */}
            <div className="space-y-4">
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 border-b border-slate-200 pb-3">
                <div>
                  <h1 className="text-xl sm:text-2xl font-extrabold text-[#172033] tracking-tight">
                    {selectedSistema === 'Todos' ? 'Todas as Orientações' : `Orientações de ${selectedSistema}`}
                  </h1>
                  <p className="text-xs sm:text-sm text-slate-600 mt-0.5">
                    Selecione os filtros ou utilize a busca para localizar a solução desejada.
                  </p>
                </div>

                <button
                  type="button"
                  onClick={handleNavigateHome}
                  className="inline-flex items-center gap-1.5 text-xs font-bold text-slate-600 hover:text-slate-900 bg-white border border-slate-200 px-3 py-1.5 rounded-lg transition-colors self-start sm:self-auto"
                >
                  <span>Voltar ao início</span>
                </button>
              </div>

              {/* Barra de Busca na Listagem */}
              <div className="relative flex items-center bg-white rounded-xl border border-slate-200 shadow-2xs">
                <div className="pl-3.5 text-slate-400 pointer-events-none">
                  <Search className="w-4 h-4" />
                </div>
                <input
                  type="search"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="Filtrar nesta lista..."
                  className="w-full pl-3 pr-10 py-2.5 bg-transparent text-slate-900 placeholder:text-slate-400 text-xs sm:text-sm rounded-xl focus:outline-none"
                />
                {searchQuery && (
                  <button
                    type="button"
                    onClick={() => setSearchQuery('')}
                    className="pr-3 text-slate-400 hover:text-slate-700"
                    aria-label="Limpar busca"
                  >
                    <X className="w-4 h-4" />
                  </button>
                )}
              </div>

              {/* Filtros de Sistema */}
              <div className="space-y-2">
                <span className="text-xs font-bold text-slate-600 uppercase tracking-wider block">
                  Filtrar por Sistema:
                </span>
                <div className="flex flex-wrap gap-1.5">
                  {(['Todos', 'PROCEC', 'Agenda Online', 'e-Cidadão', 'Nota Curitibana', 'Geral'] as const).map((sys) => {
                    const isSelected = selectedSistema === sys;
                    return (
                      <button
                        key={sys}
                        type="button"
                        aria-pressed={isSelected}
                        onClick={() => {
                          setSelectedSistema(sys);
                          setSelectedCategoria('Todas');
                          setSearchQuery(''); // Item 4: Limpa a busca anterior
                          if (sys === 'Todos') {
                            navigateTo('/artigos', 'artigos');
                          } else {
                            navigateTo(`/sistema/${encodeURIComponent(sys)}`, `sistema/${encodeURIComponent(sys)}`);
                          }
                        }}
                        className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition-colors focus:outline-none focus:ring-2 focus:ring-[#1769AA] ${
                          isSelected
                            ? 'bg-[#123B67] text-white shadow-xs'
                            : 'bg-white hover:bg-slate-100 text-slate-700 border border-slate-200'
                        }`}
                      >
                        {sys === 'Todos' ? 'Todos os Sistemas' : sys}
                      </button>
                    );
                  })}
                </div>
              </div>

              {/* Filtros de Categoria */}
              {availableCategorias.length > 0 && (
                <div className="space-y-2 pt-2">
                  <span className="text-xs font-bold text-slate-600 uppercase tracking-wider block">
                    Categoria:
                  </span>
                  <div className="flex flex-wrap gap-1.5">
                    <button
                      type="button"
                      aria-pressed={selectedCategoria === 'Todas'}
                      onClick={() => {
                        setSelectedCategoria('Todas');
                        setSearchQuery('');
                      }}
                      className={`px-2.5 py-1 rounded-md text-xs font-medium transition-colors ${
                        selectedCategoria === 'Todas'
                          ? 'bg-[#1769AA] text-white'
                          : 'bg-white hover:bg-slate-50 text-slate-600 border border-slate-200'
                      }`}
                    >
                      Todas as categorias
                    </button>
                    {availableCategorias.map((cat) => {
                      const isSelected = selectedCategoria === cat;
                      return (
                        <button
                          key={cat}
                          type="button"
                          aria-pressed={isSelected}
                          onClick={() => {
                            setSelectedCategoria(isSelected ? 'Todas' : cat);
                            setSearchQuery('');
                          }}
                          className={`px-2.5 py-1 rounded-md text-xs font-medium transition-colors ${
                            isSelected
                              ? 'bg-[#1769AA] text-white'
                              : 'bg-white hover:bg-slate-50 text-slate-600 border border-slate-200'
                          }`}
                        >
                          {cat}
                        </button>
                      );
                    })}
                  </div>
                </div>
              )}
            </div>

            {/* Contador de resultados com aria-live */}
            <div role="status" aria-live="polite" className="text-xs font-bold text-slate-600">
              {filteredArtigos.length} {filteredArtigos.length === 1 ? 'orientação encontrada' : 'orientações encontradas'}
              {selectedSistema !== 'Todos' && ` em ${selectedSistema}`}
            </div>

            {/* Grid de Artigos ou Estado Vazio */}
            {filteredArtigos.length > 0 ? (
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                {filteredArtigos.map((artigo) => (
                  <ArticleCard
                    key={artigo.id}
                    artigo={artigo}
                    onSelect={handleSelectArticle}
                  />
                ))}
              </div>
            ) : (
              <NoResults
                query={searchQuery || `${selectedSistema}`}
                onClearSearch={() => {
                  setSearchQuery('');
                  setSelectedSistema('Todos');
                  setSelectedCategoria('Todas');
                }}
              />
            )}
          </div>
        )}

        {/* VIEW 3: PÁGINA DO ARTIGO (EXPERIÊNCIA GUIADA COM STEPPER) */}
        {viewMode === 'artigo' && selectedArticle && (
          <ArticleDetail
            artigo={selectedArticle}
            allArtigos={BASE_COPI_DATA.artigos}
            onBack={() => {
              setViewMode('artigos');
              navigateTo('/artigos', 'artigos');
            }}
            onSelectArticle={handleSelectArticle}
            onSelectSistema={handleSelectSistema}
            onNavigateHome={handleNavigateHome}
          />
        )}

        {/* VIEW 4: ARTIGO NÃO ENCONTRADO (404) */}
        {viewMode === '404' && (
          <NotFoundArticle
            slug={missingSlug}
            popularArticles={topDuvidasHome}
            onNavigateHome={handleNavigateHome}
            onSelectArticle={handleSelectArticle}
            onSearch={handleSearchChange}
          />
        )}

        {/* VIEW 5: CANAIS OFICIAIS */}
        {viewMode === 'canais' && (
          <OfficialChannels onBack={handleNavigateHome} />
        )}
      </main>

      {/* 3. Rodapé Institucional com Links Oficiais e Acesso Discreto a Administração */}
      <Footer />
    </div>
  );
}
