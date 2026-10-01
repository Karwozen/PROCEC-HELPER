import React from 'react';
import { SearchX, PhoneCall, ExternalLink, RefreshCw } from 'lucide-react';

interface NoResultsProps {
  query: string;
  onClearSearch: () => void;
}

export function NoResults({ query, onClearSearch }: NoResultsProps) {
  return (
    <div className="bg-white rounded-2xl border border-slate-200 p-8 sm:p-12 text-center max-w-2xl mx-auto my-8 shadow-xs">
      <div className="w-16 h-16 bg-slate-100 text-slate-500 rounded-full flex items-center justify-center mx-auto mb-4">
        <SearchX className="w-8 h-8" aria-hidden="true" />
      </div>

      <h3 className="text-xl font-bold text-slate-900 mb-2">
        Nenhum resultado encontrado para &ldquo;{query}&rdquo;
      </h3>

      <p className="text-sm text-slate-600 mb-6 leading-relaxed">
        Não localizamos nenhum artigo ou passo a passo correspondente a essa busca. Tente buscar por termos mais simples (ex.: <em>anexo</em>, <em>senha</em>, <em>login</em>, <em>protocolo</em>) ou verifique a digitação.
      </p>

      <div className="flex flex-col sm:flex-row items-center justify-center gap-3">
        <button
          type="button"
          onClick={onClearSearch}
          className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-4 py-2.5 bg-slate-100 hover:bg-slate-200 text-slate-800 font-semibold text-sm rounded-lg transition-colors focus:outline-none focus:ring-2 focus:ring-[#1769AA]"
        >
          <RefreshCw className="w-4 h-4" />
          <span>Ver todos os artigos</span>
        </button>

        <a
          href="https://156.curitiba.pr.gov.br/"
          target="_blank"
          rel="noopener noreferrer"
          className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-4 py-2.5 bg-[#1E612D] hover:bg-[#164D23] text-white font-semibold text-sm rounded-lg transition-colors shadow-xs focus:outline-none focus:ring-2 focus:ring-amber-300"
        >
          <PhoneCall className="w-4 h-4" />
          <span>Registrar solicitação na Central 156</span>
          <ExternalLink className="w-3.5 h-3.5" aria-label="(Abre em nova aba)" />
        </a>
      </div>
    </div>
  );
}
