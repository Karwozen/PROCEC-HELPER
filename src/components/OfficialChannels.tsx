import React from 'react';
import { ExternalLink, Globe, Shield, PhoneCall, Video, FileText, Calendar, UserCheck, Receipt, ArrowLeft } from 'lucide-react';
import { BASE_COPI_DATA } from '../data/baseCopi';

interface OfficialChannelsProps {
  onBack?: () => void;
}

export function OfficialChannels({ onBack }: OfficialChannelsProps) {
  const getIconForLink = (rotulo: string) => {
    switch (rotulo.toLowerCase()) {
      case 'procec':
        return <FileText className="w-5 h-5 text-blue-600" />;
      case 'consulta de protocolo':
        return <FileText className="w-5 h-5 text-indigo-600" />;
      case 'agenda online':
        return <Calendar className="w-5 h-5 text-emerald-600" />;
      case 'e-cidadão':
        return <UserCheck className="w-5 h-5 text-blue-800" />;
      case 'nota curitibana':
        return <Receipt className="w-5 h-5 text-amber-600" />;
      case 'vídeos e manuais':
        return <Video className="w-5 h-5 text-purple-600" />;
      case 'central 156':
        return <PhoneCall className="w-5 h-5 text-emerald-700" />;
      default:
        return <Globe className="w-5 h-5 text-slate-600" />;
    }
  };

  const getDescForLink = (rotulo: string) => {
    switch (rotulo.toLowerCase()) {
      case 'procec':
        return 'Abertura e tramitação eletrônica de protocolos, processos e certidões municipais.';
      case 'consulta de protocolo':
        return 'Acompanhamento do andamento e da unidade responsável por qualquer processo.';
      case 'agenda online':
        return 'Agendamento de atendimento presencial nos postos e secretarias de Curitiba.';
      case 'e-cidadão':
        return 'Portal de autenticação e cadastro único do cidadão nos serviços da Prefeitura.';
      case 'nota curitibana':
        return 'Consulta de notas fiscais de serviço, resgate de créditos e bilhetes para sorteios.';
      case 'vídeos e manuais':
        return 'Tutoriais oficiais em vídeo com o passo a passo de navegação dos sistemas.';
      case 'central 156':
        return 'Canal oficial de atendimento, esclarecimento de dúvidas administrativas e solicitações.';
      default:
        return 'Portal oficial da Prefeitura Municipal de Curitiba.';
    }
  };

  return (
    <section aria-labelledby="canais-heading" className="max-w-6xl mx-auto px-4 py-8 space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-slate-200 pb-5">
        <div>
          <h2 id="canais-heading" className="text-2xl sm:text-3xl font-extrabold text-[#172033] tracking-tight">
            Canais Oficiais da Prefeitura de Curitiba
          </h2>
          <p className="text-sm text-slate-600 mt-1">
            Acesse diretamente os sistemas oficiais e serviços homologados pelo município.
          </p>
        </div>

        {onBack && (
          <button
            type="button"
            onClick={onBack}
            className="inline-flex items-center gap-1.5 px-3.5 py-2 text-xs sm:text-sm font-semibold text-slate-700 bg-white border border-slate-300 rounded-lg hover:bg-slate-50 transition-colors focus:outline-none focus:ring-2 focus:ring-[#1769AA] self-start sm:self-auto"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Voltar ao início</span>
          </button>
        )}
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
        {BASE_COPI_DATA.configuracao_site.links_oficiais.map((link) => (
          <div
            key={link.rotulo}
            className="bg-white rounded-xl border border-slate-200 p-5 shadow-2xs hover:border-[#1769AA] hover:shadow-md transition-all flex flex-col justify-between"
          >
            <div>
              <div className="flex items-center justify-between gap-2 mb-3">
                <div className="p-2.5 rounded-lg bg-slate-50 border border-slate-100">
                  {getIconForLink(link.rotulo)}
                </div>
                <span className="text-[11px] font-bold text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded border border-emerald-200">
                  Canal Oficial
                </span>
              </div>

              <h3 className="text-lg font-bold text-[#172033]">
                {link.rotulo}
              </h3>
              
              <p className="text-xs sm:text-sm text-slate-600 mt-2 leading-relaxed">
                {getDescForLink(link.rotulo)}
              </p>
            </div>

            <div className="mt-5 pt-3 border-t border-slate-100">
              <a
                href={link.url}
                target="_blank"
                rel="noopener noreferrer"
                className="w-full inline-flex items-center justify-center gap-2 py-2.5 px-4 bg-[#F5F7FA] hover:bg-[#1769AA] text-[#123B67] hover:text-white font-bold text-xs sm:text-sm rounded-lg transition-colors focus:outline-none focus:ring-2 focus:ring-[#1769AA]"
              >
                <span>Acessar {link.rotulo}</span>
                <ExternalLink className="w-4 h-4" aria-label="(Abre em nova aba)" />
              </a>
            </div>
          </div>
        ))}
      </div>

      {/* Security alert box */}
      <div className="bg-blue-50 border border-blue-200 rounded-xl p-5 text-xs sm:text-sm text-blue-900 flex items-start gap-3">
        <Shield className="w-5 h-5 text-blue-700 shrink-0 mt-0.5" />
        <div>
          <h4 className="font-bold text-blue-950">Aviso de Segurança e Privacidade</h4>
          <p className="mt-1 text-blue-800 leading-relaxed">
            Certifique-se sempre de que o endereço do navegador termina com <strong>curitiba.pr.gov.br</strong> antes de digitar senhas ou dados cadastrais. Não informe dados pessoais em áreas públicas.
          </p>
        </div>
      </div>
    </section>
  );
}
