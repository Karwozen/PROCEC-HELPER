import React from 'react';
import { Search, X, Tag } from 'lucide-react';
import { BASE_COPI_DATA } from '../data/baseCopi';

interface SearchBarProps {
  value: string;
  onChange: (val: string) => void;
  resultCount?: number;
  isSearching: boolean;
}

const QUICK_TAGS = [
  'Anexos',
  'Login',
  'Cadastro',
  'Protocolo',
  'Conta bancária',
  'Cancelamento',
  'Resgate',
  'Instabilidade'
];

export function SearchBar({ value, onChange, resultCount, isSearching }: SearchBarProps) {
  return (
    <section aria-label="Pesquisa rápida" className="bg-[#123B67] pb-8 pt-4 px-4 text-white">
      <div className="max-w-4xl mx-auto">
        <label htmlFor="search-input" className="block text-sm font-semibold text-blue-100 mb-2">
          Pesquisar na Central de Ajuda
        </label>
        
        <div className="relative flex items-center">
          <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none text-slate-400">
            <Search className="w-5 h-5 text-slate-500" aria-hidden="true" />
          </div>

          <input
            id="search-input"
            type="search"
            value={value}
            onChange={(e) => onChange(e.target.value)}
            placeholder={BASE_COPI_DATA.configuracao_site.texto_busca}
            className="w-full pl-12 pr-12 py-3.5 bg-white text-slate-900 placeholder:text-slate-500 rounded-xl shadow-lg border border-slate-200 focus:outline-none focus:ring-4 focus:ring-amber-400 focus:border-transparent text-base sm:text-lg font-medium transition-all"
            autoComplete="off"
            spellCheck="false"
          />

          {value && (
            <button
              onClick={() => onChange('')}
              aria-label="Limpar campo de pesquisa"
              className="absolute inset-y-0 right-0 pr-4 flex items-center text-slate-400 hover:text-slate-700 focus:outline-none focus:ring-2 focus:ring-amber-400 rounded-r-xl"
            >
              <X className="w-5 h-5" />
            </button>
          )}
        </div>

        {/* Quick Suggestion Chips */}
        <div className="mt-3 flex flex-wrap items-center gap-1.5 text-xs text-blue-100">
          <span className="font-semibold text-blue-200 flex items-center gap-1">
            <Tag className="w-3 h-3" />
            Termos comuns:
          </span>
          {QUICK_TAGS.map((tag) => (
            <button
              key={tag}
              type="button"
              onClick={() => onChange(tag)}
              className="bg-white/10 hover:bg-white/20 active:bg-white/30 text-white px-2.5 py-1 rounded-full text-xs font-medium transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300"
            >
              {tag}
            </button>
          ))}
        </div>

        {/* Result Indicator if searching (with aria-live for screen readers) */}
        {isSearching && typeof resultCount === 'number' && (
          <div 
            role="status" 
            aria-live="polite" 
            className="mt-3 text-xs sm:text-sm text-blue-100 bg-white/10 px-3 py-1.5 rounded-md inline-flex items-center gap-2"
          >
            <span>
              {resultCount === 0
                ? 'Nenhum artigo localizado para sua busca'
                : `${resultCount} ${resultCount === 1 ? 'orientação localizada' : 'orientações localizadas'}`}
            </span>
          </div>
        )}
      </div>
    </section>
  );
}
