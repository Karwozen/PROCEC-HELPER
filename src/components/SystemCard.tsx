import { Layers, ChevronRight } from 'lucide-react';
import { Sistema } from '../types';

interface SystemCardsSectionProps {
  selectedSistema: Sistema | 'Todos';
  onSelectSistema: (sistema: Sistema) => void;
  counts?: Partial<Record<Sistema, number>>;
}

const SYSTEMS_INFO: Array<{
  id: Sistema;
  nome: string;
  descricao: string;
  logo?: string;
}> = [
  {
    id: 'PROCEC',
    nome: 'PROCEC',
    logo: new URL('../assets/systems/procec.png', import.meta.url).href,
    descricao: 'Processos e protocolos eletrônicos, anexos e complementações.',
  },
  {
    id: 'Agenda Online',
    nome: 'Agenda Online',
    logo: new URL('../assets/systems/agenda-online.png', import.meta.url).href,
    descricao: 'Agendamento e cancelamento de atendimento presencial.',
  },
  {
    id: 'e-Cidadão',
    nome: 'e-Cidadão',
    logo: new URL('../assets/systems/e-cidadao.png', import.meta.url).href,
    descricao: 'Cadastro único municipal, login e recuperação de acesso.',
  },
  {
    id: 'Nota Curitibana',
    nome: 'Nota Curitibana',
    logo: new URL('../assets/systems/nota-curitibana.png', import.meta.url).href,
    descricao: 'Créditos no IPTU, resgates bancários e sorteios.',
  },
  {
    id: 'Geral',
    nome: 'Geral',
    descricao: 'Navegadores, arquivos pesados e orientações transversais.',
  }
];

export function SystemCardsSection({ selectedSistema, onSelectSistema, counts = {} }: SystemCardsSectionProps) {
  return (
    <div className="crystal-system-grid">
      {SYSTEMS_INFO.map((sys) => {
        const articleCount = counts[sys.id] ?? 0;
        const isSelected = selectedSistema === sys.id;

        return (
          <button
            key={sys.id}
            type="button"
            onClick={() => onSelectSistema(sys.id)}
            aria-pressed={isSelected}
            data-system={sys.id}
            className={`crystal-system-card system-card relative flex flex-col rounded-2xl border p-5 text-left transition-all group focus:outline-none focus:ring-2 focus:ring-blue-700 focus:ring-offset-2 sm:p-6 ${
              isSelected 
                ? 'bg-blue-50/80 border-[#1769AA] ring-1 ring-[#1769AA] shadow-xs' 
                : 'bg-white border-slate-200 hover:border-blue-300 hover:shadow-lg hover:shadow-blue-900/5'
            }`}
          >
            <div className="flex w-full flex-col items-start gap-4">
              <div className="crystal-system-brand" aria-hidden="true">
                {sys.logo ? <img src={sys.logo} alt="" width={240} height={90} draggable={false} /> : <span className="crystal-icon crystal-icon-blue"><Layers aria-hidden="true" /></span>}
              </div>
              <div>
                <div>
                  <h3 className="text-base font-extrabold text-slate-900 group-hover:text-blue-700 transition-colors">
                    {sys.nome}
                  </h3>
                </div>
                <p className="mt-2 text-sm leading-relaxed text-slate-600">
                  {sys.descricao}
                </p>
              </div>
            </div>

            <div className="mt-auto flex w-full items-center justify-between pt-5"><span className="text-xs font-semibold text-slate-500">{articleCount ? `${articleCount} ${articleCount === 1 ? 'orientação disponível' : 'orientações disponíveis'}` : 'Nenhuma orientação publicada'}</span><ChevronRight className="h-4 w-4 text-slate-400 transition-transform group-hover:translate-x-1 group-hover:text-blue-700" aria-hidden="true" /></div>
          </button>
        );
      })}
    </div>
  );
}
