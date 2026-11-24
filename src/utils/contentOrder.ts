import type { LinkInput, PassoInput, SecaoInput } from '../api';

export type ContentBlockId = 'passos' | `secao:${number}`;
export type ContentBlock<T> = { kind: 'steps' } | { kind: 'section'; section: T };

export const sectionBlockId = (ordem: number): ContentBlockId => `secao:${ordem}`;

/** Old articles numbered sections and steps independently. Keep their familiar
 * placement until saved with a shared, unambiguous presentation order. */
export function contentBlocks<T extends { ordem: number; tipo: string }>(
  sections: readonly T[], steps: readonly { ordem: number }[], layout?: readonly ContentBlockId[],
): ContentBlock<T>[] {
  const sorted = [...sections].sort((a, b) => a.ordem - b.ordem);
  if (layout) {
    const byId = new Map(sorted.map(section => [sectionBlockId(section.ordem), section]));
    return layout.flatMap<ContentBlock<T>>(id => id === 'passos'
      ? [{ kind: 'steps' }]
      : byId.has(id) ? [{ kind: 'section', section: byId.get(id)! }] : []);
  }
  const stepOrders = new Set(steps.map(step => step.ordem));
  const legacy = sorted.some(section => stepOrders.has(section.ordem));
  if (legacy) {
    const before = (section: T) => ['ANTES_DE_COMECAR', 'SINTOMAS'].includes(section.tipo);
    return [
      ...sorted.filter(before).map(section => ({ kind: 'section' as const, section })),
      { kind: 'steps' },
      ...sorted.filter(section => !before(section)).map(section => ({ kind: 'section' as const, section })),
    ];
  }
  const firstStep = steps.length ? Math.min(...steps.map(step => step.ordem)) : Infinity;
  return [
    ...sorted.filter(section => section.ordem < firstStep).map(section => ({ kind: 'section' as const, section })),
    { kind: 'steps' },
    ...sorted.filter(section => section.ordem >= firstStep).map(section => ({ kind: 'section' as const, section })),
  ];
}

export function initialContentLayout(sections: SecaoInput[], steps: PassoInput[]): ContentBlockId[] {
  return contentBlocks(sections, steps).map(block => block.kind === 'steps' ? 'passos' : sectionBlockId(block.section.ordem));
}

export function moveItem<T>(items: readonly T[], from: number, to: number): T[] {
  const result = [...items];
  if (from < 0 || to < 0 || from >= result.length || to >= result.length || from === to) return result;
  const [item] = result.splice(from, 1);
  result.splice(to, 0, item);
  return result;
}

export interface OrderedContent {
  secoes: SecaoInput[];
  passos: PassoInput[];
  links: LinkInput[];
  layout: ContentBlockId[];
}

/** Existing SQL/API fields accept positive, non-contiguous orders. Share that
 * sequence across sections and steps, remapping links to their original step. */
export function serializeOrderedContent(content: OrderedContent) {
  const expected = ['passos', ...content.secoes.map(section => sectionBlockId(section.ordem))];
  if (content.layout.length !== expected.length || new Set(content.layout).size !== expected.length ||
      expected.some(id => !content.layout.includes(id as ContentBlockId))) {
    throw new Error('Revise a organização dos blocos antes de salvar.');
  }
  let order = 1;
  const secoes: SecaoInput[] = [], passos: PassoInput[] = [];
  const stepOrders = new Map<number, number>();
  for (const block of contentBlocks(content.secoes, content.passos, content.layout)) {
    if (block.kind === 'section') secoes.push({ ...block.section, ordem: order++ });
    else for (const step of content.passos) {
      stepOrders.set(step.ordem, order);
      passos.push({ ...step, ordem: order++ });
    }
  }
  const links = content.links.map((link, index) => ({
    ...link, ordem: index + 1,
    passoOrdem: link.passoOrdem === null ? null : stepOrders.get(link.passoOrdem) ?? null,
  }));
  return { secoes, passos, links };
}
