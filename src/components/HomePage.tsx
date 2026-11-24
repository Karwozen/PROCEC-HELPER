import { ArrowRight, LifeBuoy, ShieldCheck } from 'lucide-react';
import { Artigo, Sistema } from '../types';
import { ArticleCard } from './ArticleCard';
import { SystemCardsSection } from './SystemCard';
import { PortalSearch } from './PortalSearch';
import { CrystalBrand, KnowledgeMark } from './CrystalVisuals';

interface HomePageProps {
  searchQuery: string;
  onSearchChange: (query: string) => void;
  onSearch: () => void;
  onQuickSearch: (query: string) => void;
  onSelectSistema: (sistema: Sistema) => void;
  systemCounts: Partial<Record<Sistema, number>>;
  topArticles: Artigo[];
  onSelectArticle: (article: Artigo) => void;
  onAllArticles: () => void;
  onChannels: () => void;
}

export function HomePage(props: HomePageProps) {
  return (
    <div className="crystal-home">
      <section className="crystal-hero" aria-labelledby="hero-title">
        <div className="crystal-hero-art knowledge-hero-art" aria-hidden="true"><KnowledgeMark className="knowledge-watermark" /><span className="knowledge-orbit knowledge-orbit-one" /><span className="knowledge-orbit knowledge-orbit-two" /></div>
        <div className="crystal-hero-content crystal-enter">
          <div className="knowledge-hero-brand"><CrystalBrand /><span>Central de Ajuda<strong>COPI</strong></span></div>
          <span className="crystal-eyebrow"><ShieldCheck size={14} aria-hidden="true" /> Orientações para os sistemas de Curitiba</span>
          <h1 id="hero-title">Encontre a solução.<br />Siga em frente.</h1>
          <p>Passos claros, respostas para suas dúvidas e links oficiais.<br className="hidden sm:block" /> Tudo para facilitar o seu próximo passo.</p>
          <div className="crystal-hero-search"><PortalSearch value={props.searchQuery} onChange={props.onSearchChange} onSubmit={props.onSearch} /></div>
          <div className="crystal-quick-search"><span>Buscas rápidas:</span>{['Créditos', 'Atendimento', 'Cadastro'].map((term) => <button key={term} type="button" onClick={() => props.onQuickSearch(term)}>{term}<ArrowRight size={12} aria-hidden="true" /></button>)}</div>
        </div>
      </section>

      <div className="crystal-home-sections">
        <section aria-labelledby="systems-title" className="crystal-enter">
          <div className="crystal-section-heading"><div><h2 id="systems-title">Explore por sistema</h2><p>Escolha o serviço e encontre as orientações que precisa.</p></div><button type="button" onClick={props.onAllArticles}>Ver todas as orientações <ArrowRight size={15} aria-hidden="true" /></button></div>
          <SystemCardsSection selectedSistema="Todos" onSelectSistema={props.onSelectSistema} counts={props.systemCounts} />
        </section>
        <section aria-labelledby="guides-title" className="crystal-enter">
          <div className="crystal-section-heading"><div><h2 id="guides-title">Orientações em destaque</h2><p>Um bom lugar para começar a resolver sua dúvida.</p></div><button type="button" onClick={props.onAllArticles}>Ver todos os artigos <ArrowRight size={15} aria-hidden="true" /></button></div>
          {props.topArticles.length ? <div className="crystal-featured-grid">{props.topArticles.map((article) => <ArticleCard key={article.id} artigo={article} onSelect={props.onSelectArticle} />)}</div> : <div className="crystal-panel p-6"><h3 className="font-bold">Estamos preparando as orientações</h3><p className="mt-2 text-sm text-slate-600">Enquanto isso, consulte os canais oficiais de atendimento.</p></div>}
        </section>
        <section className="crystal-support crystal-panel"><span className="crystal-icon crystal-icon-blue"><LifeBuoy aria-hidden="true" /></span><div><h2>Precisa de uma ajuda a mais?</h2><p>Saiba qual canal oficial procurar quando uma orientação não resolver.</p></div><button type="button" onClick={props.onChannels} className="crystal-button">Canais de atendimento <ArrowRight size={15} aria-hidden="true" /></button></section>
      </div>
    </div>
  );
}
