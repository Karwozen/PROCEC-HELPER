import React from 'react';
import { 
  Sun, 
  Moon, 
  ZoomIn, 
  ZoomOut, 
  BookOpen, 
  PhoneCall,
  ExternalLink,
  LifeBuoy
} from 'lucide-react';
import { Sistema } from '../types';
import { CrystalBrand } from './CrystalVisuals';

interface HeaderProps {
  activeSistema: Sistema | 'Todos';
  onSelectSistema: (sistema: Sistema | 'Todos') => void;
  onNavigateHome: () => void;
  onNavigateCanais: () => void;
  onNavigateAllArticles: () => void;
  isArticleView?: boolean;
  highContrast: boolean;
  setHighContrast: (val: boolean | ((prev: boolean) => boolean)) => void;
  fontSizeMultiplier: number;
  setFontSizeMultiplier: (val: number | ((prev: number) => number)) => void;
}

export function Header({
  activeSistema,
  onSelectSistema,
  onNavigateHome,
  onNavigateCanais,
  onNavigateAllArticles,
  isArticleView = false,
  highContrast,
  setHighContrast,
  fontSizeMultiplier,
  setFontSizeMultiplier,
}: HeaderProps) {
  const handleZoomIn = () => {
    setFontSizeMultiplier((prev) => Math.min(prev + 0.1, 1.4));
  };

  const handleZoomOut = () => {
    setFontSizeMultiplier((prev) => Math.max(prev - 0.1, 0.9));
  };

  const handleResetZoom = () => {
    setFontSizeMultiplier(1);
  };

  return (
    <header className="crystal-header w-full border-b border-slate-200 bg-white text-slate-900 sticky top-0 z-30">
      {/* 1. Barra Compacta de Acessibilidade & Identidade */}
      <div className="crystal-accessibility text-slate-200 border-b border-blue-900/40 text-xs">
        <div className="max-w-6xl mx-auto px-4 py-1.5 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <span className="font-semibold text-slate-100">Prefeitura de Curitiba</span>
            <span className="hidden text-slate-400 sm:inline">•</span>
            <span className="hidden text-slate-300 sm:inline">Sistemas digitais · COPI</span>
          </div>

          <div className="flex items-center gap-2 sm:gap-3">
            {/* Alto Contraste */}
            <button
              type="button"
              onClick={() => setHighContrast((prev) => !prev)}
              aria-label={highContrast ? 'Desativar alto contraste' : 'Ativar alto contraste'}
              className="flex items-center gap-1 px-2 py-0.5 rounded hover:bg-white/10 transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300 text-xs font-medium"
            >
              {highContrast ? <Sun className="w-3.5 h-3.5 text-amber-300" /> : <Moon className="w-3.5 h-3.5 text-blue-200" />}
              <span className="hidden sm:inline">Contraste</span>
            </button>

            {/* Controle de Fonte */}
            <div className="flex items-center bg-white/5 rounded px-1 border border-white/10" aria-label="Controle de tamanho de fonte">
              <button
                type="button"
                onClick={handleZoomOut}
                aria-label="Diminuir tamanho do texto"
                className="p-1 hover:text-white text-slate-300 focus:outline-none focus:ring-1 focus:ring-amber-300 rounded"
                title="Diminuir fonte"
              >
                <ZoomOut className="w-3 h-3" />
              </button>
              <button
                type="button"
                onClick={handleResetZoom}
                aria-label="Restaurar tamanho padrão do texto"
                className="px-1.5 py-0.5 text-[11px] font-mono hover:text-white text-slate-300 focus:outline-none focus:ring-1 focus:ring-amber-300"
                title="Tamanho padrão"
              >
                {Math.round(fontSizeMultiplier * 100)}%
              </button>
              <button
                type="button"
                onClick={handleZoomIn}
                aria-label="Aumentar tamanho do texto"
                className="p-1 hover:text-white text-slate-300 focus:outline-none focus:ring-1 focus:ring-amber-300 rounded"
                title="Aumentar fonte"
              >
                <ZoomIn className="w-3 h-3" />
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* 2. Cabeçalho Principal Compacto e Direto */}
      <div className="max-w-6xl mx-auto px-5 py-4 sm:px-8 flex flex-wrap items-center justify-between gap-4">
        <button
          type="button"
          onClick={onNavigateHome}
          className="text-left flex items-center gap-3 focus:outline-none focus:ring-2 focus:ring-amber-300 rounded-lg p-1 transition-opacity hover:opacity-95"
          aria-label="Ir para a página inicial da Central de Ajuda"
        >
          <CrystalBrand />
          <div className="knowledge-wordmark">
            <div className="text-base sm:text-lg font-extrabold tracking-tight text-slate-900 leading-tight">
              Central de Ajuda
            </div>
            <p className="mt-1 text-xs text-slate-500 font-medium">
              <strong>COPI</strong><span aria-hidden="true"> · </span>Prefeitura de Curitiba
            </p>
          </div>
        </button>

        {/* Ações Compactas no Cabeçalho */}
        <nav aria-label="Navegação principal" className="flex flex-wrap items-center gap-2 sm:gap-3">
          <button
            type="button"
            onClick={onNavigateAllArticles}
            className="inline-flex items-center gap-2 px-3 py-2.5 text-sm font-semibold rounded-xl text-slate-600 hover:bg-blue-50 hover:text-blue-700 transition-colors focus:outline-none focus:ring-2 focus:ring-blue-700"
          >
            <BookOpen className="w-4 h-4" aria-hidden="true" />
            <span>Orientações</span>
          </button>

          <button type="button" onClick={onNavigateCanais} className="inline-flex items-center gap-2 rounded-xl px-3 py-2.5 text-sm font-semibold text-slate-600 hover:bg-blue-50 hover:text-blue-700"><LifeBuoy className="h-4 w-4" aria-hidden="true" />Atendimento</button>

          <a
            href="https://156.curitiba.pr.gov.br/"
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 px-3 py-2.5 text-sm font-bold rounded-xl border border-emerald-200 bg-emerald-50 hover:bg-emerald-100 text-emerald-800 transition-colors focus:outline-none focus:ring-2 focus:ring-emerald-700"
            title="Abrir Central 156 em nova aba"
          >
            <PhoneCall className="w-3.5 h-3.5" aria-hidden="true" />
            <span>Central 156</span>
            <ExternalLink className="w-3 h-3 opacity-80 hidden sm:inline" aria-label="(Abre em nova aba)" />
          </a>
        </nav>
      </div>
    </header>
  );
}
