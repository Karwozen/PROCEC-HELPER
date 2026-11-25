import React, { useEffect, useRef, useState } from 'react';
import { 
  ArrowLeft, 
  ArrowRight,
  ChevronRight, 
  ChevronDown,
  AlertCircle, 
  CheckCircle2, 
  HelpCircle, 
  ExternalLink, 
  Tag, 
  BookOpen, 
  PhoneCall, 
  Info,
  Calendar,
  Copy,
  Check,
  Printer,
  Video,
  List,
  Compass,
  ThumbsUp,
  ThumbsDown,
  RotateCcw,
  Sparkles
} from 'lucide-react';
import { Artigo, Sistema } from '../types';
import { getFontesForArtigo, getArtigosRelacionados, getVideoTutorialForArtigo } from '../utils/search';
import { api, ApiError } from '../api';
import { ArticleContentSection } from './ArticleContentSection';

interface ArticleDetailProps {
  key?: React.Key;
  artigo: Artigo;
  allArtigos: Artigo[];
  onBack: () => void;
  onSelectArticle: (artigo: Artigo) => void;
  onSelectSistema: (sistema: Sistema) => void;
  onNavigateHome: () => void;
}

const articleDate = new Intl.DateTimeFormat('pt-BR', { dateStyle: 'long', timeZone: 'America/Sao_Paulo' });

function parseArticleDate(value?: string) {
  if (!value) return null;
  const date = new Date(/^\d{4}-\d{2}-\d{2}T[\d:.]+$/.test(value) ? `${value}Z` : value);
  return Number.isNaN(date.getTime()) ? null : date;
}

export function ArticleDetail({
  artigo,
  allArtigos,
  onBack,
  onSelectArticle,
  onSelectSistema,
  onNavigateHome,
}: ArticleDetailProps) {
  const [currentStep, setCurrentStep] = useState(0);
  const [showAllSteps, setShowAllSteps] = useState(false);
  const [feedback, setFeedback] = useState<'sim' | 'nao' | null>(null);
  const [feedbackRead, setFeedbackRead] = useState<'loading' | 'ready' | 'error'>('loading');
  const [feedbackRetry, setFeedbackRetry] = useState(0);
  const [feedbackSending, setFeedbackSending] = useState(false);
  const [feedbackError, setFeedbackError] = useState('');
  const feedbackInFlight = useRef(false);
  const [copyStatus, setCopyStatus] = useState<'success' | 'error' | null>(null);

  useEffect(() => {
    if (copyStatus !== 'success') return;
    const timer = window.setTimeout(() => setCopyStatus(null), 2500);
    return () => window.clearTimeout(timer);
  }, [copyStatus]);

  // Accordion state for secondary info
  const [openAccordion, setOpenAccordion] = useState<{
    causas: boolean;
    atendimento: boolean;
    fontes: boolean;
    tags: boolean;
  }>({
    causas: false,
    atendimento: false,
    fontes: true,
    tags: false,
  });

  // Reset stepper when article changes
  useEffect(() => {
    setCurrentStep(0);
    setShowAllSteps(false);
    setCopyStatus(null);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }, [artigo.id]);

  useEffect(() => {
    const controller = new AbortController();
    api.consultarFeedback(artigo.slug, controller.signal)
      .then(({ resolvido }) => {
        if (controller.signal.aborted) return;
        setFeedback(resolvido === null ? null : resolvido ? 'sim' : 'nao');
        setFeedbackRead('ready');
      })
      .catch(() => {
        if (!controller.signal.aborted) setFeedbackRead('error');
      });
    return () => controller.abort();
  }, [artigo.slug, feedbackRetry]);

  const fontesResolvidas = getFontesForArtigo(artigo);
  const videoTutorial = getVideoTutorialForArtigo(artigo);
  const relacionados = getArtigosRelacionados(artigo, allArtigos, 3);
  const totalPassos = artigo.passos.length;
  const progressPercent = totalPassos ? Math.round(((currentStep + 1) / totalPassos) * 100) : 0;
  const imagens = artigo.midias?.filter((midia) => midia.tipo === 'IMAGEM' && midia.url) ?? [];
  const updatedAt = parseArticleDate(artigo.atualizado_em);
  const reviewedAt = parseArticleDate(artigo.revisado_em);

  const enviarFeedback = async (resolvido: boolean) => {
    if (feedbackRead !== 'ready' || feedback !== null || feedbackInFlight.current) return;
    feedbackInFlight.current = true;
    setFeedbackSending(true);
    setFeedbackError('');
    const largura = window.innerWidth;
    const dispositivo = largura < 768 ? 'MOBILE' : largura < 1024 ? 'TABLET' : 'DESKTOP';
    try {
      const resposta = await api.registrarFeedback(artigo.slug, resolvido, dispositivo);
      setFeedback(resposta.resolvido ? 'sim' : 'nao');
    } catch (error) {
      if (error instanceof ApiError && error.status === 429) {
        setFeedbackError('Muitas tentativas em pouco tempo. Aguarde um minuto e tente novamente.');
      } else if (error instanceof ApiError && error.status === 400) {
        setFeedbackError(error.message);
      } else {
        setFeedbackError('Não foi possível registrar sua resposta. Tente novamente.');
      }
    } finally {
      feedbackInFlight.current = false;
      setFeedbackSending(false);
    }
  };

  const handleCopyLink = async () => {
    try {
      await navigator.clipboard.writeText(window.location.href);
      setCopyStatus('success');
    } catch {
      setCopyStatus('error');
    }
  };

  const handlePrint = () => {
    window.print();
  };

  const getBadgeStyle = (sistema: Sistema) => {
    switch (sistema) {
      case 'PROCEC':
        return 'bg-blue-50 text-blue-800 border-blue-200';
      case 'Agenda Online':
        return 'bg-emerald-50 text-emerald-800 border-emerald-200';
      case 'e-Cidadão':
        return 'bg-blue-50 text-blue-800 border-blue-200';
      case 'Nota Curitibana':
        return 'bg-amber-50 text-amber-900 border-amber-200';
      case 'Geral':
        return 'bg-slate-100 text-slate-800 border-slate-200';
    }
  };

  const handleNextStep = () => {
    if (currentStep < totalPassos - 1) {
      setCurrentStep((prev) => prev + 1);
    }
  };

  const handlePrevStep = () => {
    if (currentStep > 0) {
      setCurrentStep((prev) => prev - 1);
    }
  };

  // Structured Data Schema for SEO
  const structuredData = {
    '@context': 'https://schema.org',
    '@graph': [
      {
        '@type': 'BreadcrumbList',
        'itemListElement': [
          {
            '@type': 'ListItem',
            'position': 1,
            'name': 'Início',
            'item': 'https://copi.curitiba.pr.gov.br/'
          },
          {
            '@type': 'ListItem',
            'position': 2,
            'name': artigo.sistema,
            'item': `https://copi.curitiba.pr.gov.br/sistema/${encodeURIComponent(artigo.sistema)}`
          },
          {
            '@type': 'ListItem',
            'position': 3,
            'name': artigo.titulo,
            'item': `https://copi.curitiba.pr.gov.br/artigo/${artigo.slug}`
          }
        ]
      },
      {
        '@type': 'TechArticle',
        'headline': artigo.titulo,
        'description': artigo.resumo,
        'articleSection': artigo.categoria,
        ...(updatedAt && { dateModified: updatedAt.toISOString() }),
        'author': {
          '@type': 'Organization',
          'name': 'COPI — Prefeitura de Curitiba'
        },
        'publisher': {
          '@type': 'Organization',
          'name': 'Prefeitura Municipal de Curitiba',
          'url': 'https://www.curitiba.pr.gov.br/'
        }
      }
    ]
  };

  const stepContent = (totalPassos > 0 ? <section aria-labelledby="solucao-heading" className="bg-white rounded-2xl border border-slate-200 p-5 sm:p-7 shadow-xs space-y-6">
        <div className="flex items-center justify-between border-b border-slate-100 pb-4">
          <div>
            <span className="text-[11px] font-bold uppercase tracking-wider text-[#1769AA] block">
              Passo a passo recomendado
            </span>
            <h2 id="solucao-heading" className="text-base sm:text-lg font-bold text-slate-900">
              {showAllSteps ? 'Todos os passos da solução' : `Passo ${currentStep + 1} de ${totalPassos}`}
            </h2>
          </div>

          <button
            type="button"
            onClick={() => setShowAllSteps((prev) => !prev)}
            className="inline-flex items-center gap-1 text-xs font-bold text-blue-700 hover:text-blue-900 bg-blue-50 hover:bg-blue-100 px-3 py-1.5 rounded-lg transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300"
          >
            {showAllSteps ? (
              <>
                <Compass className="w-3.5 h-3.5" />
                <span>Modo guiado (passo a passo)</span>
              </>
            ) : (
              <>
                <List className="w-3.5 h-3.5" />
                <span>Ver todos os passos</span>
              </>
            )}
          </button>
        </div>

        {/* Visual Progress Bar in Stepper Mode */}
        {!showAllSteps && (
          <div className="space-y-2" aria-hidden="true">
            <div className="w-full h-2 bg-slate-100 rounded-full overflow-hidden">
              <div
                className="h-full bg-[#1769AA] transition-all duration-300 rounded-full"
                style={{ width: `${progressPercent}%` }}
              />
            </div>
            <div className="flex justify-between text-[11px] font-semibold text-slate-500">
              <span>Início</span>
              <span>{progressPercent}% concluído</span>
              <span>Conclusão</span>
            </div>
          </div>
        )}

        {/* STEPPER MODE: Mostra um passo por vez */}
        {!showAllSteps ? (
          <div className="space-y-6">
            <div className="p-5 sm:p-6 rounded-xl bg-slate-50/80 border border-slate-200 min-h-[140px] flex items-start gap-4">
              <span className="flex items-center justify-center w-8 h-8 rounded-full bg-[#123B67] text-white text-sm font-bold shrink-0 mt-0.5 shadow-xs">
                {currentStep + 1}
              </span>
              <div className="space-y-3 flex-1">
                <p className="text-base sm:text-lg text-slate-900 font-medium leading-relaxed">
                  {artigo.passos[currentStep]}
                </p>
                <div className="text-xs text-slate-500 flex items-center gap-1.5 pt-1">
                  <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600" />
                  <span>Siga a instrução acima e clique em avançar quando concluir.</span>
                </div>
              </div>
            </div>

            {/* Desktop Navigation Controls */}
            <div className="hidden md:flex items-center justify-between pt-2">
              <button
                type="button"
                onClick={handlePrevStep}
                disabled={currentStep === 0}
                className={`inline-flex items-center gap-2 px-4 py-2.5 rounded-xl text-sm font-bold transition-colors ${
                  currentStep === 0
                    ? 'text-slate-300 bg-slate-50 border border-slate-200 cursor-not-allowed'
                    : 'text-slate-700 bg-white border border-slate-300 hover:bg-slate-50'
                }`}
              >
                <ArrowLeft className="w-4 h-4" />
                <span>Passo anterior</span>
              </button>

              {currentStep < totalPassos - 1 ? (
                <button
                  type="button"
                  onClick={handleNextStep}
                  className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl text-sm font-bold bg-[#1769AA] hover:bg-[#123B67] text-white shadow-xs transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300"
                >
                  <span>Próximo passo</span>
                  <ArrowRight className="w-4 h-4" />
                </button>
              ) : (
                <button
                  type="button"
                  onClick={() => {
                    const el = document.getElementById('feedback-section');
                    el?.scrollIntoView({ behavior: 'smooth' });
                  }}
                  className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl text-sm font-bold bg-[#1E612D] hover:bg-[#164D23] text-white shadow-xs transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300"
                >
                  <CheckCircle2 className="w-4 h-4" />
                  <span>Concluir passos</span>
                </button>
              )}
            </div>
          </div>
        ) : (
          /* MODO LISTA COMPLETA */
          <ol className="space-y-3">
            {artigo.passos.map((passo, index) => (
              <li
                key={index}
                className="flex items-start gap-3.5 p-4 rounded-xl bg-slate-50/70 border border-slate-200"
              >
                <span className="flex items-center justify-center w-7 h-7 rounded-full bg-[#123B67] text-white text-xs font-bold shrink-0 mt-0.5">
                  {index + 1}
                </span>
                <div className="text-sm sm:text-base text-slate-800 leading-relaxed font-medium">
                  {passo}
                </div>
              </li>
            ))}
          </ol>
        )}
      </section> : (
        <section className="rounded-2xl border border-amber-200 bg-amber-50 p-5 text-sm text-amber-900">
          Este artigo ainda não possui passos cadastrados. Utilize os links oficiais abaixo ou procure o atendimento da Prefeitura.
        </section>
      ));

  return (
    <div className="max-w-3xl mx-auto px-4 py-5 sm:py-7 space-y-6 pb-24 md:pb-8">
      {/* Inject Structured Data */}
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(structuredData).replace(/</g, '\\u003c') }}
      />

      {/* 1. Trilha de Navegação (Breadcrumb) & Botão Voltar */}
      <div className="flex items-center justify-between gap-3 text-xs text-slate-600 no-print border-b border-slate-200 pb-3">
        <nav aria-label="Navegação estrutural" className="flex items-center flex-wrap gap-1.5">
          <button
            type="button"
            onClick={onNavigateHome}
            className="hover:text-[#1769AA] font-semibold focus:outline-none focus:underline"
          >
            Início
          </button>
          <ChevronRight className="w-3 h-3 text-slate-400" aria-hidden="true" />
          <button
            type="button"
            onClick={() => onSelectSistema(artigo.sistema)}
            className="hover:text-[#1769AA] font-semibold focus:outline-none focus:underline"
          >
            {artigo.sistema}
          </button>
          <ChevronRight className="w-3 h-3 text-slate-400" aria-hidden="true" />
          <span className="text-slate-500 line-clamp-1 max-w-[150px] sm:max-w-none" aria-current="page">
            {artigo.titulo}
          </span>
        </nav>

        <button
          type="button"
          onClick={onBack}
          className="inline-flex items-center gap-1 text-xs font-bold text-slate-700 hover:text-[#1769AA] px-2.5 py-1 rounded-md border border-slate-200 bg-white hover:bg-slate-50 transition-colors"
        >
          <ArrowLeft className="w-3.5 h-3.5" />
          <span>Voltar</span>
        </button>
      </div>

      {/* 2. Cabeçalho do Artigo (Único H1 da página) */}
      <header className="bg-white rounded-2xl border border-slate-200 p-5 sm:p-6 space-y-4 shadow-2xs">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex items-center gap-2">
            <span className={`text-xs font-bold px-2.5 py-0.5 rounded-full border ${getBadgeStyle(artigo.sistema)}`}>
              {artigo.sistema}
            </span>
            <span className="text-xs text-slate-600 font-medium bg-slate-100 px-2 py-0.5 rounded">
              {artigo.categoria}
            </span>
          </div>

          <div className="flex items-center gap-1.5 text-xs text-slate-500 no-print">
            <button
              type="button"
              onClick={handleCopyLink}
              className="inline-flex items-center gap-1 px-2.5 py-1 rounded border border-slate-200 text-slate-700 hover:bg-slate-50 font-medium transition-colors"
              title="Copiar link desta orientação"
            >
              {copyStatus === 'success' ? (
                <>
                  <Check className="w-3.5 h-3.5 text-emerald-600" />
                  <span className="text-emerald-700 font-bold">Copiado!</span>
                </>
              ) : (
                <>
                  <Copy className="w-3.5 h-3.5" />
                  <span>Copiar link</span>
                </>
              )}
            </button>

            <button
              type="button"
              onClick={handlePrint}
              className="inline-flex items-center gap-1 px-2.5 py-1 rounded border border-slate-200 text-slate-700 hover:bg-slate-50 font-medium transition-colors hidden sm:inline-flex"
              title="Imprimir orientação"
            >
              <Printer className="w-3.5 h-3.5" />
              <span>Imprimir</span>
            </button>
          </div>
        </div>

        <h1 className="text-xl sm:text-2xl font-extrabold text-[#172033] tracking-tight leading-snug">
          {artigo.titulo}
        </h1>

        {(updatedAt || reviewedAt) && (
          <div className="flex flex-wrap gap-x-4 gap-y-1 text-sm text-slate-600">
            {updatedAt && <span>Última atualização em <time dateTime={updatedAt.toISOString()}>{articleDate.format(updatedAt)}</time></span>}
            {reviewedAt && <span className="inline-flex items-center gap-1.5 font-medium"><CheckCircle2 size={16} aria-hidden="true" /> Revisão registrada em <time dateTime={reviewedAt.toISOString()}>{articleDate.format(reviewedAt)}</time></span>}
          </div>
        )}
        <span role="status" className="sr-only">{copyStatus === 'success' ? 'Link copiado.' : ''}</span>
        {copyStatus === 'error' && (
          <label className="no-print block text-sm text-rose-800">
            <span role="alert">Não foi possível copiar automaticamente. Selecione o endereço e copie manualmente.</span>
            <input aria-label="Link desta orientação" className="mt-2 block w-full rounded-lg border border-slate-300 bg-white p-2 text-slate-800"
              value={window.location.href} readOnly onFocus={(event) => event.currentTarget.select()} />
          </label>
        )}

        <p className="text-sm sm:text-base text-slate-700 leading-relaxed font-medium bg-slate-50 p-3.5 rounded-xl border-l-4 border-[#1769AA]">
          {artigo.resumo}
        </p>

        {/* 3. Seção "Antes de começar" */}
        {!artigo.blocos_conteudo && artigo.sintomas && artigo.sintomas.length > 0 && (
          <div className="bg-amber-50/70 border border-amber-200/90 rounded-xl p-3.5 text-xs sm:text-sm text-amber-900 space-y-1.5">
            <div className="flex items-center gap-1.5 font-bold text-amber-950">
              <Info className="w-4 h-4 text-amber-700 shrink-0" />
              <span>Antes de começar:</span>
            </div>
            <p className="text-xs text-amber-900 leading-relaxed">
              {artigo.antes_de_comecar || <><span>Verifique se o seu caso corresponde a: </span><strong className="font-semibold text-amber-950">{artigo.sintomas.join(', ')}</strong>.</>}
            </p>
          </div>
        )}
      </header>

      {/* 4. Vídeo Tutorial Oficial (Quando disponível) */}
      {videoTutorial && (
        <section aria-label="Vídeo tutorial oficial" className="bg-blue-50/80 border border-blue-200 rounded-xl p-4 no-print flex items-center justify-between gap-3">
          <div className="flex items-center gap-3">
            <div className="w-9 h-9 rounded-lg bg-[#1769AA] text-white flex items-center justify-center shrink-0">
              <Video className="w-4 h-4" />
            </div>
            <div>
              <span className="text-[10px] font-bold uppercase tracking-wider text-blue-700 block">
                Vídeo Tutorial Oficial
              </span>
              <h2 className="text-xs sm:text-sm font-bold text-slate-900 line-clamp-1">
                {videoTutorial.fonte.titulo}
              </h2>
            </div>
          </div>

          <a
            href={videoTutorial.fonte.url || '#'}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-1.5 px-3 py-1.5 bg-[#1769AA] hover:bg-[#123B67] text-white text-xs font-bold rounded-lg transition-colors shrink-0 shadow-2xs"
          >
            <span>Assistir vídeo</span>
            <ExternalLink className="w-3 h-3 opacity-80" aria-label="(Abre em nova aba)" />
          </a>
        </section>
      )}

      {imagens.length > 0 && (
        <section aria-label="Imagens explicativas" className="grid gap-4 sm:grid-cols-2">
          {imagens.sort((a, b) => a.ordem - b.ordem).map((midia) => (
            <figure key={midia.id} className="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-2xs">
              <img src={midia.url || ''} alt={midia.textoAlternativo || midia.legenda || 'Imagem explicativa'} className="h-auto w-full object-contain" loading="lazy" />
              {midia.legenda && <figcaption className="px-3 py-2 text-xs text-slate-600">{midia.legenda}</figcaption>}
            </figure>
          ))}
        </section>
      )}

      {/* 5. Stepper Guiado ou Modo Completo */}
      {artigo.blocos_conteudo ? artigo.blocos_conteudo.map((block, index) => block.kind === 'steps'
        ? <React.Fragment key="passos">{stepContent}</React.Fragment>
        : <React.Fragment key={`secao:${index}`}><ArticleContentSection section={block.section} /></React.Fragment>) : stepContent}

      {/* 6. Seções Recolhíveis (Accordions para informações complementares) */}
      <section aria-label="Informações complementares" className="space-y-3">
        {/* Accordion 1: Possíveis Causas */}
        {!artigo.blocos_conteudo && artigo.possiveis_causas && artigo.possiveis_causas.length > 0 && (
          <div className="bg-white rounded-xl border border-slate-200 overflow-hidden">
            <button
              type="button"
              onClick={() => setOpenAccordion((prev) => ({ ...prev, causas: !prev.causas }))}
              className="w-full flex items-center justify-between p-4 text-left font-bold text-sm text-slate-800 hover:bg-slate-50 transition-colors"
              aria-expanded={openAccordion.causas}
            >
              <span className="flex items-center gap-2">
                <HelpCircle className="w-4 h-4 text-[#1769AA]" />
                Por que este erro acontece? (Possíveis causas)
              </span>
              {openAccordion.causas ? <ChevronDown className="w-4 h-4 text-slate-500 rotate-180 transition-transform" /> : <ChevronDown className="w-4 h-4 text-slate-500 transition-transform" />}
            </button>
            {openAccordion.causas && (
              <div className="p-4 pt-1 border-t border-slate-100 text-xs sm:text-sm text-slate-700 space-y-2 bg-slate-50/50">
                <ul className="space-y-1.5 list-disc list-inside">
                  {artigo.possiveis_causas.map((causa, idx) => (
                    <li key={idx} className="leading-relaxed">{causa}</li>
                  ))}
                </ul>
              </div>
            )}
          </div>
        )}

        {/* Accordion 2: Quando procurar atendimento oficial */}
        {!artigo.blocos_conteudo && artigo.quando_procurar_atendimento && (
          <div className="bg-white rounded-xl border border-slate-200 overflow-hidden">
            <button
              type="button"
              onClick={() => setOpenAccordion((prev) => ({ ...prev, atendimento: !prev.atendimento }))}
              className="w-full flex items-center justify-between p-4 text-left font-bold text-sm text-slate-800 hover:bg-slate-50 transition-colors"
              aria-expanded={openAccordion.atendimento}
            >
              <span className="flex items-center gap-2">
                <PhoneCall className="w-4 h-4 text-amber-700" />
                Quando procurar atendimento da Prefeitura?
              </span>
              {openAccordion.atendimento ? <ChevronDown className="w-4 h-4 text-slate-500 rotate-180 transition-transform" /> : <ChevronDown className="w-4 h-4 text-slate-500 transition-transform" />}
            </button>
            {openAccordion.atendimento && (
              <div className="p-4 pt-1 border-t border-slate-100 text-xs sm:text-sm text-slate-700 space-y-2 bg-slate-50/50">
                <p className="leading-relaxed font-medium text-slate-800">{artigo.quando_procurar_atendimento}</p>
                <p className="text-xs text-slate-500">Dica: Ao abrir chamado no 156, anote sempre o número do protocolo para acompanhamento.</p>
              </div>
            )}
          </div>
        )}

        {/* Accordion 3: Fontes e Links Oficiais */}
        {fontesResolvidas.length > 0 && (
          <div className="bg-white rounded-xl border border-slate-200 overflow-hidden">
            <button
              type="button"
              onClick={() => setOpenAccordion((prev) => ({ ...prev, fontes: !prev.fontes }))}
              className="w-full flex items-center justify-between p-4 text-left font-bold text-sm text-slate-800 hover:bg-slate-50 transition-colors"
              aria-expanded={openAccordion.fontes}
            >
              <span className="flex items-center gap-2">
                <BookOpen className="w-4 h-4 text-slate-700" />
                Páginas e links oficiais deste serviço ({fontesResolvidas.length})
              </span>
              {openAccordion.fontes ? <ChevronDown className="w-4 h-4 text-slate-500 rotate-180 transition-transform" /> : <ChevronDown className="w-4 h-4 text-slate-500 transition-transform" />}
            </button>
            {openAccordion.fontes && (
              <div className="p-4 pt-1 border-t border-slate-100 space-y-2.5 bg-slate-50/50">
                {fontesResolvidas.map(({ key, fonte }) => (
                  <div key={key} className="p-2.5 rounded-lg bg-white border border-slate-200 flex items-center justify-between gap-3 text-xs">
                    <div>
                      <strong className="text-slate-800 block font-bold">{fonte.titulo}</strong>
                      {fonte.descricao && <p className="text-slate-500 line-clamp-1">{fonte.descricao}</p>}
                    </div>
                    {fonte.url && (
                      <a
                        href={fonte.url}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1 font-bold text-[#1769AA] hover:underline shrink-0"
                      >
                        <span>Acessar</span>
                        <ExternalLink className="w-3 h-3" aria-label="(Abre em nova aba)" />
                      </a>
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>
        )}
      </section>

      {/* 7. Pergunta de Resolução: "Esta orientação resolveu seu problema?" */}
      <section 
        id="feedback-section" 
        aria-labelledby="feedback-heading"
        className="bg-white rounded-2xl border border-slate-200 p-6 shadow-2xs space-y-4 text-center"
      >
        <h2 id="feedback-heading" className="text-base sm:text-lg font-extrabold text-[#172033]">
          Esta orientação resolveu seu problema?
        </h2>

        {feedbackRead === 'loading' && <p role="status" className="text-sm text-slate-600">Consultando resposta…</p>}
        {feedbackRead === 'error' && (
          <div className="space-y-2">
            <p role="alert" className="text-sm text-slate-700">Não foi possível consultar sua resposta.</p>
            <button type="button" className="rounded-lg border px-3 py-2 text-sm font-semibold" onClick={() => {
              setFeedbackRead('loading');
              setFeedbackRetry((attempt) => attempt + 1);
            }}>Tentar novamente</button>
          </div>
        )}
        {feedbackRead === 'ready' && feedback === null && (
          <div className="flex flex-wrap items-center justify-center gap-3 pt-1">
            <button
              type="button"
              disabled={feedbackSending}
              onClick={() => void enviarFeedback(true)}
              className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-emerald-50 hover:bg-emerald-100 text-emerald-800 border border-emerald-300 font-bold text-sm transition-colors focus:outline-none focus:ring-2 focus:ring-emerald-500 disabled:opacity-60"
            >
              <ThumbsUp className="w-4 h-4 text-emerald-600" />
              <span>Sim, resolveu</span>
            </button>

            <button
              type="button"
              disabled={feedbackSending}
              onClick={() => void enviarFeedback(false)}
              className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-rose-50 hover:bg-rose-100 text-rose-800 border border-rose-300 font-bold text-sm transition-colors focus:outline-none focus:ring-2 focus:ring-rose-500 disabled:opacity-60"
            >
              <ThumbsDown className="w-4 h-4 text-rose-600" />
              <span>Não, preciso de ajuda</span>
            </button>
          </div>
        )}
        {feedbackSending && <p role="status" className="text-sm text-slate-600">Registrando resposta…</p>}
        {feedbackError && <p role="alert" className="text-sm text-rose-800">{feedbackError}</p>}
        {feedback !== null && <p role="status" className="text-sm font-semibold text-slate-700">Sua resposta já foi registrada neste navegador.</p>}

        {/* FEEDBACK: SIM */}
        {feedback === 'sim' && (
          <div className="p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-950 space-y-3 animate-in fade-in">
            <div className="flex items-center justify-center gap-2 text-emerald-800 font-bold text-sm">
              <CheckCircle2 className="w-5 h-5 text-emerald-600" />
              <span>Ficamos felizes em ajudar!</span>
            </div>
            <p className="text-xs text-emerald-900 max-w-md mx-auto">
              Agradecemos a avaliação. A Prefeitura de Curitiba trabalha continuamente para aprimorar os canais de autoatendimento ao cidadão.
            </p>
            <div className="flex items-center justify-center gap-2 pt-1">
              <button
                type="button"
                onClick={onNavigateHome}
                className="px-4 py-2 rounded-lg bg-emerald-700 hover:bg-emerald-800 text-white font-bold text-xs transition-colors"
              >
                Voltar à página inicial
              </button>
              <button
                type="button"
                onClick={handleCopyLink}
                className="px-4 py-2 rounded-lg bg-white border border-emerald-300 text-emerald-900 font-semibold text-xs hover:bg-emerald-50"
              >
                Copiar link do guia
              </button>
            </div>
          </div>
        )}

        {/* FEEDBACK: NÃO (Apresenta canais oficiais) */}
        {feedback === 'nao' && (
          <div className="p-5 rounded-xl bg-amber-50/90 border border-amber-300 text-amber-950 space-y-4 text-left animate-in fade-in">
            <div className="flex items-start gap-2.5">
              <PhoneCall className="w-5 h-5 text-amber-800 shrink-0 mt-0.5" />
              <div>
                <h3 className="text-sm font-bold text-amber-950">
                  Canais Oficiais de Atendimento ao Cidadão
                </h3>
                <p className="text-xs text-amber-900 mt-1 leading-relaxed">
                  Caso a inconsistência persista ou seja necessária análise técnica em sistema, contate a Central 156 para registro e encaminhamento formal da solicitação.
                </p>
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-1">
              <a
                href="https://156.curitiba.pr.gov.br/"
                target="_blank"
                rel="noopener noreferrer"
                className="p-3 bg-white rounded-lg border border-amber-200 hover:border-amber-400 flex items-center justify-between gap-2 text-xs font-bold text-slate-800 shadow-2xs group"
              >
                <div className="flex items-center gap-2">
                  <div className="w-7 h-7 rounded-full bg-[#1E612D] text-white flex items-center justify-center shrink-0">
                    156
                  </div>
                  <span>Portal Web da Central 156</span>
                </div>
                <ExternalLink className="w-3.5 h-3.5 text-slate-400 group-hover:text-slate-700" aria-label="(Abre em nova aba)" />
              </a>

              <a
                href="tel:156"
                className="p-3 bg-white rounded-lg border border-amber-200 hover:border-amber-400 flex items-center justify-between gap-2 text-xs font-bold text-slate-800 shadow-2xs group"
              >
                <div className="flex items-center gap-2">
                  <div className="w-7 h-7 rounded-full bg-[#123B67] text-white flex items-center justify-center shrink-0">
                    <PhoneCall className="w-3.5 h-3.5" />
                  </div>
                  <span>Ligar 156 (Curitiba) ou (41) 3350-6456</span>
                </div>
              </a>
            </div>

            <p className="text-[11px] text-amber-800 text-center">
              Horário de atendimento 156: 24 horas por dia, 7 dias por semana.
            </p>
          </div>
        )}
      </section>

      {/* 8. Artigos Relacionados */}
      {relacionados.length > 0 && (
        <section aria-labelledby="rel-heading" className="space-y-3 pt-2 no-print">
          <h2 id="rel-heading" className="text-sm font-bold text-slate-800 uppercase tracking-wider">
            Outras orientações sobre {artigo.sistema}
          </h2>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            {relacionados.map((rel) => (
              <button
                key={rel.id}
                type="button"
                onClick={() => onSelectArticle(rel)}
                className="p-3.5 rounded-xl bg-white border border-slate-200 hover:border-[#1769AA] text-left transition-all flex flex-col justify-between group shadow-2xs"
              >
                <div>
                  <span className="text-[10px] font-semibold text-slate-500 bg-slate-100 px-1.5 py-0.5 rounded inline-block mb-1">
                    {rel.categoria}
                  </span>
                  <h3 className="text-xs sm:text-sm font-bold text-slate-900 group-hover:text-[#1769AA] line-clamp-2">
                    {rel.titulo}
                  </h3>
                </div>
                <span className="text-xs font-semibold text-[#1769AA] mt-2 inline-flex items-center gap-0.5">
                  <span>Ver guia</span>
                  <ChevronRight className="w-3 h-3" />
                </span>
              </button>
            ))}
          </div>
        </section>
      )}

      {/* 9. Mobile Bottom Fixed Controls during Stepper (Item 2 de Responsividade) */}
      {!showAllSteps && totalPassos > 0 && (
        <div className="md:hidden fixed bottom-0 left-0 right-0 p-3 bg-white/95 backdrop-blur-md border-t border-slate-200 z-40 shadow-xl flex items-center justify-between gap-3 no-print">
          <button
            type="button"
            onClick={handlePrevStep}
            disabled={currentStep === 0}
            className={`flex-1 py-3 px-3 rounded-xl text-xs font-bold flex items-center justify-center gap-1.5 transition-colors ${
              currentStep === 0
                ? 'text-slate-300 bg-slate-100 cursor-not-allowed'
                : 'text-slate-800 bg-slate-100 active:bg-slate-200'
            }`}
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Passo anterior</span>
          </button>

          <span className="text-xs font-extrabold text-slate-700 shrink-0 px-1">
            {currentStep + 1}/{totalPassos}
          </span>

          {currentStep < totalPassos - 1 ? (
            <button
              type="button"
              onClick={handleNextStep}
              className="flex-1 py-3 px-3 rounded-xl text-xs font-bold bg-[#1769AA] active:bg-[#123B67] text-white flex items-center justify-center gap-1.5 shadow-sm"
            >
              <span>Próximo</span>
              <ArrowRight className="w-4 h-4" />
            </button>
          ) : (
            <button
              type="button"
              onClick={() => {
                const el = document.getElementById('feedback-section');
                el?.scrollIntoView({ behavior: 'smooth' });
              }}
              className="flex-1 py-3 px-3 rounded-xl text-xs font-bold bg-[#1E612D] active:bg-[#164D23] text-white flex items-center justify-center gap-1.5 shadow-sm"
            >
              <CheckCircle2 className="w-4 h-4" />
              <span>Concluir</span>
            </button>
          )}
        </div>
      )}
    </div>
  );
}
