import React from 'react';
import { 
  FileText, 
  Calendar, 
  UserCheck, 
  Receipt, 
  Layers, 
  ChevronRight 
} from 'lucide-react';
import { Sistema } from '../types';
import { BASE_COPI_DATA } from '../data/baseCopi';

interface SystemCardsSectionProps {
  selectedSistema: Sistema | 'Todos';
  onSelectSistema: (sistema: Sistema) => void;
}

const SYSTEMS_INFO: Array<{
  id: Sistema;
  nome: string;
  descricao: string;
}> = [
  {
    id: 'PROCEC',
    nome: 'PROCEC',
    descricao: 'Processos e protocolos eletrônicos, anexos e complementações.',
  },
  {
    id: 'Agenda Online',
    nome: 'Agenda Online',
    descricao: 'Agendamento e cancelamento de atendimento presencial.',
  },
  {
    id: 'e-Cidadão',
    nome: 'e-Cidadão',
    descricao: 'Cadastro único municipal, login e recuperação de acesso.',
  },
  {
    id: 'Nota Curitibana',
    nome: 'Nota Curitibana',
    descricao: 'Créditos no IPTU, resgates bancários e sorteios.',
  },
  {
    id: 'Geral',
    nome: 'Outros Sistemas & Geral',
    descricao: 'Navegadores, arquivos pesados e orientações transversais.',
  }
];

export function SystemCardsSection({ selectedSistema, onSelectSistema }: SystemCardsSectionProps) {
  const getIcon = (sistema: Sistema) => {
    switch (sistema) {
      case 'PROCEC':
        return <FileText className="w-5 h-5 text-[#1769AA]" aria-hidden="true" />;
      case 'Agenda Online':
        return <Calendar className="w-5 h-5 text-emerald-600" aria-hidden="true" />;
      case 'e-Cidadão':
        return <UserCheck className="w-5 h-5 text-blue-700" aria-hidden="true" />;
      case 'Nota Curitibana':
        return <Receipt className="w-5 h-5 text-amber-700" aria-hidden="true" />;
      case 'Geral':
        return <Layers className="w-5 h-5 text-slate-700" aria-hidden="true" />;
    }
  };

  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3.5">
      {SYSTEMS_INFO.map((sys) => {
        const articleCount = BASE_COPI_DATA.artigos.filter(a => a.sistema === sys.id).length;
        const isSelected = selectedSistema === sys.id;

        return (
          <button
            key={sys.id}
            type="button"
            onClick={() => onSelectSistema(sys.id)}
            aria-pressed={isSelected}
            className={`text-left p-4 rounded-xl border transition-all flex items-start justify-between gap-3 group focus:outline-none focus:ring-2 focus:ring-[#1769AA] ${
              isSelected 
                ? 'bg-blue-50/80 border-[#1769AA] ring-1 ring-[#1769AA] shadow-xs' 
                : 'bg-white border-slate-200 hover:border-slate-300 hover:shadow-xs'
            }`}
          >
            <div className="flex items-start gap-3">
              <div className="p-2 rounded-lg bg-slate-100 group-hover:bg-blue-50 transition-colors shrink-0 mt-0.5">
                {getIcon(sys.id)}
              </div>
              <div>
                <div className="flex items-center gap-2">
                  <h3 className="text-sm font-bold text-slate-900 group-hover:text-[#1769AA] transition-colors">
                    {sys.nome}
                  </h3>
                  <span className="text-[10px] font-semibold text-slate-500 bg-slate-100 px-1.5 py-0.5 rounded">
                    {articleCount} {articleCount === 1 ? 'guia' : 'guias'}
                  </span>
                </div>
                <p className="text-xs text-slate-600 mt-1 line-clamp-2 leading-relaxed">
                  {sys.descricao}
                </p>
              </div>
            </div>

            <ChevronRight className={`w-4 h-4 shrink-0 transition-transform ${isSelected ? 'text-[#1769AA] translate-x-0.5' : 'text-slate-400 group-hover:text-slate-600'}`} aria-hidden="true" />
          </button>
        );
      })}
    </div>
  );
}
