import React from 'react';
import { ArrowRight, HelpCircle, FileText, CheckCircle2 } from 'lucide-react';
import { Artigo, Sistema } from '../types';

interface ArticleCardProps {
  key?: React.Key;
  artigo: Artigo;
  onSelect: (artigo: Artigo) => void;
  isPopular?: boolean;
}

export function ArticleCard({ artigo, onSelect, isPopular = false }: ArticleCardProps) {
  const getBadgeStyle = (sistema: Sistema) => {
    switch (sistema) {
      case 'PROCEC':
        return 'bg-blue-50 text-blue-800 border-blue-200';
      case 'Agenda Online':
        return 'bg-emerald-50 text-emerald-800 border-emerald-200';
      case 'e-Cidadão':
        return 'bg-indigo-50 text-indigo-800 border-indigo-200';
      case 'Nota Curitibana':
        return 'bg-amber-50 text-amber-900 border-amber-200';
      case 'Geral':
        return 'bg-slate-100 text-slate-800 border-slate-200';
    }
  };

  return (
    <article 
      className="bg-white rounded-xl border border-slate-200/90 hover:border-[#1769AA] p-5 shadow-2xs hover:shadow-md transition-all flex flex-col justify-between group focus-within:ring-2 focus-within:ring-[#1769AA]"
    >
      <div>
        {/* Badges: Sistema & Categoria */}
        <div className="flex flex-wrap items-center gap-2 mb-3">
          <span className={`text-xs font-semibold px-2.5 py-0.5 rounded-full border ${getBadgeStyle(artigo.sistema)}`}>
            {artigo.sistema}
          </span>
          <span className="text-xs text-slate-500 font-medium bg-slate-50 px-2 py-0.5 rounded border border-slate-100">
            {artigo.categoria}
          </span>
          {isPopular && (
            <span className="text-[11px] font-bold text-amber-700 bg-amber-50 px-2 py-0.5 rounded border border-amber-200">
              Dúvida recorrente
            </span>
          )}
        </div>

        {/* Title */}
        <h3 className="text-base sm:text-lg font-bold text-[#172033] group-hover:text-[#1769AA] transition-colors leading-snug">
          {artigo.titulo}
        </h3>

        {/* Summary */}
        <p className="text-sm text-slate-600 mt-2 leading-relaxed line-clamp-3">
          {artigo.resumo}
        </p>

        {/* Symptoms Preview if available */}
        {artigo.sintomas && artigo.sintomas.length > 0 && (
          <div className="mt-3 text-xs text-slate-500">
            <span className="font-semibold text-slate-700">Sintomas comuns:</span>{' '}
            <span>{artigo.sintomas.slice(0, 2).join(' • ')}</span>
          </div>
        )}
      </div>

      {/* Action Footer */}
      <div className="mt-5 pt-3 border-t border-slate-100 flex items-center justify-between">
        <span className="text-xs text-slate-500 font-medium flex items-center gap-1">
          <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600" />
          Passo a passo recomendado
        </span>
        <button
          type="button"
          onClick={() => onSelect(artigo)}
          className="inline-flex items-center gap-1.5 text-sm font-bold text-[#1769AA] group-hover:text-[#123B67] group-hover:translate-x-0.5 transition-all focus:outline-none"
          aria-label={`Ver orientação completa sobre: ${artigo.titulo}`}
        >
          <span>Ver solução</span>
          <ArrowRight className="w-4 h-4" aria-hidden="true" />
        </button>
      </div>
    </article>
  );
}
