import React from 'react';
import { ShieldAlert, Info } from 'lucide-react';
import { BASE_COPI_DATA } from '../data/baseCopi';

export function NoticeBanner() {
  return (
    <aside aria-label="Avisos e Segurança" className="bg-[#f0f4f8] border-y border-slate-200 text-slate-700 text-xs sm:text-sm">
      <div className="max-w-7xl mx-auto px-4 py-2.5 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-2">
        <div className="flex items-center gap-2 font-medium text-slate-700">
          <Info className="w-4 h-4 text-[#1769AA] shrink-0" aria-hidden="true" />
          <span>{BASE_COPI_DATA.configuracao_site.aviso_global}</span>
        </div>
        <div className="flex items-center gap-1.5 text-amber-800 bg-amber-50/80 px-2.5 py-1 rounded border border-amber-200/70 font-semibold text-xs shrink-0">
          <ShieldAlert className="w-3.5 h-3.5 text-amber-700" aria-hidden="true" />
          <span>Não informe dados pessoais em áreas públicas.</span>
        </div>
      </div>
    </aside>
  );
}
