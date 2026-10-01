import React from 'react';
import { FileQuestion, ArrowLeft, Search, BookOpen, ExternalLink } from 'lucide-react';
import { Artigo, Sistema } from '../types';

interface NotFoundArticleProps {
  slug?: string;
  popularArticles: Artigo[];
  onNavigateHome: () => void;
  onSelectArticle: (artigo: Artigo) => void;
  onSearch: (query: string) => void;
}

export function NotFoundArticle({
  slug,
  popularArticles,
  onNavigateHome,
  onSelectArticle,
  onSearch,
}: NotFoundArticleProps) {
  return (
    <div className="max-w-4xl mx-auto px-4 py-12">
      <div className="bg-white rounded-2xl border border-slate-200 shadow-sm p-6 sm:p-10 text-center space-y-6">
        <div className="w-16 h-16 bg-amber-50 text-amber-600 rounded-full flex items-center justify-center mx-auto border border-amber-200">
          <FileQuestion className="w-8 h-8" aria-hidden="true" />
        </div>

        <div className="space-y-2 max-w-lg mx-auto">
          <h1 className="text-2xl sm:text-3xl font-extrabold text-[#172033] tracking-tight">
            Artigo não encontrado
          </h1>
          <p className="text-slate-600 text-sm sm:text-base leading-relaxed">
            A orientação ou artigo solicitado <code className="text-xs bg-slate-100 px-1.5 py-0.5 rounded text-slate-800 font-mono">{slug || 'especificado'}</code> não está disponível ou pode ter sido atualizado.
          </p>
        </div>

        {/* Quick Actions */}
        <div className="flex flex-wrap items-center justify-center gap-3 pt-2">
          <button
            type="button"
            onClick={onNavigateHome}
            className="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-[#1769AA] hover:bg-[#123B67] text-white text-sm font-bold shadow-sm transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300"
          >
            <BookOpen className="w-4 h-4" aria-hidden="true" />
            <span>Ver todas as orientações</span>
          </button>

          <a
            href="https://156.curitiba.pr.gov.br/"
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-[#1E612D] hover:bg-[#164D23] text-white text-sm font-bold shadow-sm transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300"
          >
            <span>Central 156</span>
            <ExternalLink className="w-4 h-4 opacity-80" aria-hidden="true" />
          </a>
        </div>

        {/* Popular Articles Suggestions */}
        {popularArticles.length > 0 && (
          <div className="border-t border-slate-100 pt-8 mt-6 text-left">
            <h2 className="text-sm font-bold text-slate-800 uppercase tracking-wider mb-4 text-center">
              Dúvidas mais frequentes nos sistemas
            </h2>
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
              {popularArticles.slice(0, 3).map((artigo) => (
                <div
                  key={artigo.id}
                  onClick={() => onSelectArticle(artigo)}
                  className="p-4 rounded-xl bg-slate-50 hover:bg-white border border-slate-200 hover:border-[#1769AA] cursor-pointer transition-all flex flex-col justify-between"
                >
                  <div>
                    <span className="text-[10px] font-bold text-slate-600 bg-white px-2 py-0.5 rounded border border-slate-200 inline-block mb-1.5">
                      {artigo.sistema}
                    </span>
                    <h3 className="text-xs sm:text-sm font-bold text-slate-800 line-clamp-2">
                      {artigo.titulo}
                    </h3>
                  </div>
                  <span className="text-xs font-semibold text-[#1769AA] mt-3 inline-block">
                    Acessar guia →
                  </span>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
