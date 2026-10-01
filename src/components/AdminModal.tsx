import React, { useState } from 'react';
import { 
  ShieldCheck, 
  X, 
  Database, 
  CheckCircle2, 
  Lock, 
  FileText, 
  Globe, 
  Layers, 
  Info,
  Server
} from 'lucide-react';
import { BASE_COPI_DATA } from '../data/baseCopi';

interface AdminModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export function AdminModal({ isOpen, onClose }: AdminModalProps) {
  if (!isOpen) return null;

  const totalArtigos = BASE_COPI_DATA.artigos.length;
  const sistemas = ['PROCEC', 'Agenda Online', 'e-Cidadão', 'Nota Curitibana', 'Geral'] as const;

  return (
    <div 
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-slate-900/60 backdrop-blur-xs"
      role="dialog"
      aria-modal="true"
      aria-labelledby="admin-modal-title"
    >
      <div className="bg-white rounded-2xl border border-slate-200 shadow-2xl w-full max-w-lg overflow-hidden animate-in fade-in zoom-in-95 duration-150">
        {/* Header */}
        <div className="bg-[#123B67] text-white px-6 py-4 flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <div className="p-1.5 rounded-lg bg-white/10 text-blue-200">
              <ShieldCheck className="w-5 h-5" aria-hidden="true" />
            </div>
            <div>
              <h2 id="admin-modal-title" className="text-base font-bold text-white leading-tight">
                Painel Administrativo da Base COPI
              </h2>
              <p className="text-xs text-blue-200">
                COPI — Prefeitura de Curitiba
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="p-1.5 rounded-lg text-blue-200 hover:text-white hover:bg-white/10 transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300"
            aria-label="Fechar painel administrativo"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Content */}
        <div className="p-6 space-y-5 text-slate-700 text-sm max-h-[80vh] overflow-y-auto">
          {/* Status Badge */}
          <div className="flex items-center justify-between p-3 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-900">
            <div className="flex items-center gap-2">
              <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
              <span className="text-xs font-bold">Portal de Autoatendimento Ativo</span>
            </div>
            <span className="text-[11px] font-semibold bg-emerald-100 text-emerald-800 px-2 py-0.5 rounded">
              v1.2 Produção
            </span>
          </div>

          {/* Metrics summary */}
          <div className="grid grid-cols-2 gap-3">
            <div className="p-3.5 rounded-xl bg-slate-50 border border-slate-200">
              <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 block">
                Artigos Ativos
              </span>
              <span className="text-2xl font-extrabold text-[#123B67] mt-1 block">
                {totalArtigos}
              </span>
              <span className="text-xs text-slate-500 mt-0.5 block">
                100% homologados
              </span>
            </div>

            <div className="p-3.5 rounded-xl bg-slate-50 border border-slate-200">
              <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 block">
                Sistemas Cobertos
              </span>
              <span className="text-2xl font-extrabold text-[#123B67] mt-1 block">
                5
              </span>
              <span className="text-xs text-slate-500 mt-0.5 block">
                PROCEC, Agenda, e-Cidadão...
              </span>
            </div>
          </div>

          {/* System Breakdown */}
          <div className="space-y-2">
            <span className="text-xs font-bold text-slate-700 uppercase tracking-wider block">
              Distribuição de Guias por Sistema
            </span>
            <div className="space-y-1.5">
              {sistemas.map((sys) => {
                const count = BASE_COPI_DATA.artigos.filter(a => a.sistema === sys).length;
                return (
                  <div key={sys} className="flex items-center justify-between text-xs p-2 rounded-lg bg-slate-50 border border-slate-100">
                    <span className="font-semibold text-slate-800">{sys}</span>
                    <span className="font-bold text-slate-600 bg-white px-2 py-0.5 rounded border border-slate-200">
                      {count} {count === 1 ? 'guia' : 'guias'}
                    </span>
                  </div>
                );
              })}
            </div>
          </div>

          {/* Privacy and Security Compliance */}
          <div className="p-3.5 rounded-xl bg-blue-50/70 border border-blue-200/80 space-y-1.5">
            <div className="flex items-center gap-1.5 text-blue-900 font-bold text-xs">
              <Lock className="w-3.5 h-3.5 text-blue-700" />
              <span>Conformidade com Privacidade e LGPD</span>
            </div>
            <p className="text-xs text-blue-800 leading-relaxed">
              A base pública é exclusivamente de autoatendimento técnico. Não armazena dados de identificação pessoal de cidadãos, números de protocolo sensíveis ou conversas particulares.
            </p>
          </div>
        </div>

        {/* Footer */}
        <div className="bg-slate-50 px-6 py-3.5 border-t border-slate-200 flex justify-end">
          <button
            type="button"
            onClick={onClose}
            className="px-4 py-2 bg-[#123B67] hover:bg-[#0d2847] text-white text-xs font-bold rounded-lg transition-colors focus:outline-none focus:ring-2 focus:ring-amber-300"
          >
            Fechar Painel
          </button>
        </div>
      </div>
    </div>
  );
}
