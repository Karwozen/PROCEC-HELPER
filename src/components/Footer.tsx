import React, { useState } from 'react';
import { ExternalLink, ShieldCheck, Lock } from 'lucide-react';
import { BASE_COPI_DATA } from '../data/baseCopi';
import { AdminModal } from './AdminModal';

export function Footer() {
  const [isAdminOpen, setIsAdminOpen] = useState(false);

  return (
    <>
      <footer className="bg-[#0b2038] text-slate-300 border-t border-blue-900/50 mt-16 text-xs sm:text-sm">
        <div className="max-w-6xl mx-auto px-4 py-10">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
            {/* Col 1: Institutional */}
            <div className="space-y-3">
              <div className="flex items-center gap-2">
                <span className="font-extrabold text-white text-base tracking-tight">
                  COPI — Prefeitura de Curitiba
                </span>
              </div>
              <p className="text-slate-400 text-xs leading-relaxed max-w-sm">
                Central oficial de autoatendimento para orientações, dúvidas frequentes e soluções de erros nos sistemas digitais da Prefeitura Municipal de Curitiba.
              </p>
              <div className="pt-1">
                <div className="inline-flex items-center gap-2 bg-blue-950/80 px-3 py-1 rounded-lg border border-blue-800 text-[11px] text-blue-200">
                  <ShieldCheck className="w-3.5 h-3.5 text-emerald-400 shrink-0" />
                  <span>Portal público de acesso livre</span>
                </div>
              </div>
            </div>

            {/* Col 2: Official Systems */}
            <div className="space-y-3">
              <h4 className="text-xs font-bold uppercase tracking-wider text-slate-100">
                Sistemas Oficiais
              </h4>
              <ul className="space-y-2 text-xs">
                {BASE_COPI_DATA.configuracao_site.links_oficiais.slice(0, 4).map((link) => (
                  <li key={link.rotulo}>
                    <a
                      href={link.url}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="hover:text-white transition-colors inline-flex items-center gap-1 text-slate-300 focus:outline-none focus:underline"
                    >
                      <span>{link.rotulo}</span>
                      <ExternalLink className="w-3 h-3 opacity-60" aria-label="(Abre em nova aba)" />
                    </a>
                  </li>
                ))}
              </ul>
            </div>

            {/* Col 3: Citizen Support */}
            <div className="space-y-3">
              <h4 className="text-xs font-bold uppercase tracking-wider text-slate-100">
                Atendimento ao Cidadão
              </h4>
              <ul className="space-y-2 text-xs">
                {BASE_COPI_DATA.configuracao_site.links_oficiais.slice(4).map((link) => (
                  <li key={link.rotulo}>
                    <a
                      href={link.url}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="hover:text-white transition-colors inline-flex items-center gap-1 text-slate-300 focus:outline-none focus:underline"
                    >
                      <span>{link.rotulo}</span>
                      <ExternalLink className="w-3 h-3 opacity-60" aria-label="(Abre em nova aba)" />
                    </a>
                  </li>
                ))}
              </ul>
            </div>
          </div>

          {/* Bottom Bar: Copyright & Discrete Admin access */}
          <div className="mt-8 pt-6 border-t border-blue-900/60 flex flex-col sm:flex-row items-center justify-between gap-3 text-xs text-slate-400">
            <p>
              © Prefeitura Municipal de Curitiba • COPI — Prefeitura de Curitiba
            </p>

            {/* Discrete Administration Button */}
            <button
              type="button"
              onClick={() => setIsAdminOpen(true)}
              className="inline-flex items-center gap-1.5 text-slate-400 hover:text-slate-200 transition-colors text-[11px] font-medium px-2 py-1 rounded hover:bg-white/5 focus:outline-none focus:ring-1 focus:ring-amber-300"
              title="Acesso administrativo interno"
            >
              <Lock className="w-3 h-3 opacity-70" />
              <span>Administração</span>
            </button>
          </div>
        </div>
      </footer>

      {/* Admin Modal */}
      <AdminModal isOpen={isAdminOpen} onClose={() => setIsAdminOpen(false)} />
    </>
  );
}
