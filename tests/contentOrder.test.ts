import { strict as assert } from 'node:assert';
import { test } from 'node:test';
import { contentBlocks, initialContentLayout, moveItem, serializeOrderedContent, type OrderedContent } from '../src/utils/contentOrder';
import { detalheApiParaArtigo } from '../src/apiAdapters';
import type { ArtigoDetalheApi, SecaoInput } from '../src/api';
import React from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { ArticleDetail } from '../src/components/ArticleDetail';
import { AdminArticlePreview } from '../src/components/AdminArticlePreview';
import { ArticleContentEditor } from '../src/components/ArticleContentEditor';

const section = (ordem: number, tipo = 'OBSERVACOES', titulo = `Seção ${ordem}`): SecaoInput => ({ ordem, tipo, titulo, conteudo: `Conteúdo ${ordem}`, iniciaRecolhida: true });
const steps = [1, 2].map(ordem => ({ ordem, titulo: `Título ${ordem}`, instrucao: `Ação ${ordem}`, aviso: null }));
const titles = (sections: SecaoInput[], items = steps) => contentBlocks(sections, items).map(block => block.kind === 'steps' ? 'Passo a passo' : block.section.titulo);

test('artigos antigos com ordens independentes mantêm preparativos antes dos passos', () => {
  assert.deepEqual(titles([section(1, 'SINTOMAS'), section(2, 'ANTES_DE_COMECAR'), section(3, 'CAUSAS'), section(4)]), ['Seção 1', 'Seção 2', 'Passo a passo', 'Seção 3', 'Seção 4']);
});

test('a ordem compartilhada sobrevive à gravação e leitura, em todas as posições', () => {
  for (let index = 0; index < 4; index++) {
    const layout: OrderedContent['layout'] = ['secao:1', 'secao:2', 'secao:3'];
    layout.splice(index, 0, 'passos');
    const editor: OrderedContent = { secoes: [section(1), section(2), section(3)], passos: steps, links: [], layout };
    const saved = serializeOrderedContent(editor);
    const expected = layout.map(id => id === 'passos' ? 'Passo a passo' : `Seção ${id.split(':')[1]}`);
    assert.deepEqual(titles(saved.secoes, saved.passos), expected);
    const reopened = { ...saved, layout: initialContentLayout(saved.secoes, saved.passos) };
    assert.deepEqual(serializeOrderedContent(reopened), saved);
    assert.equal(new Set([...saved.secoes, ...saved.passos].map(item => item.ordem)).size, 5);
    assert.ok([...saved.secoes, ...saved.passos].every(item => item.ordem > 0));
  }
});

test('inverter passos mantém cada link associado à mesma instrução', () => {
  const original: OrderedContent = {
    secoes: [section(1)], passos: steps,
    links: [{ ordem: 1, passoOrdem: 1, titulo: 'Primeiro', url: 'https://example.invalid/primeiro' }, { ordem: 2, passoOrdem: 2, titulo: 'Segundo', url: 'https://example.invalid/segundo' }],
    layout: ['secao:1', 'passos'],
  };
  const before = JSON.stringify(original);
  const saved = serializeOrderedContent({ ...original, passos: moveItem(original.passos, 0, 1) });
  for (const link of saved.links) {
    const step = saved.passos.find(item => item.ordem === link.passoOrdem);
    assert.equal(step?.instrucao, link.titulo === 'Primeiro' ? 'Ação 1' : 'Ação 2');
  }
  assert.equal(JSON.stringify(original), before);
});

test('o adaptador público preserva títulos, seções repetidas e estado recolhido', () => {
  const saved = serializeOrderedContent({ secoes: [section(1), section(2)], passos: steps, links: [], layout: ['secao:2', 'secao:1', 'passos'] });
  const input = { artigo: { artigoId: 9, sistemaNome: 'PROCEC', atualizadoEm: '2026-10-28' }, ...saved, midias: [] } as unknown as ArtigoDetalheApi;
  const before = JSON.stringify(input);
  const article = detalheApiParaArtigo(input);
  assert.deepEqual(article.blocos_conteudo?.map(block => block.kind === 'section' ? block.section.titulo : 'Passo a passo'), ['Seção 2', 'Seção 1', 'Passo a passo']);
  assert.equal(article.blocos_conteudo?.filter(block => block.kind === 'section').length, 2);
  assert.equal(article.blocos_conteudo?.[0].kind === 'section' && article.blocos_conteudo[0].section.iniciaRecolhida, true);
  assert.equal(JSON.stringify(input), before);
});

test('uma organização incompleta é recusada antes de qualquer gravação', () => {
  assert.throws(() => serializeOrderedContent({ secoes: [section(1)], passos: steps, links: [], layout: ['passos'] }), /organização/);
});

test('um artigo sem seções e movimentos fora dos limites são tratados', () => {
  const saved = serializeOrderedContent({ secoes: [], passos: steps, links: [], layout: ['passos'] });
  assert.deepEqual(initialContentLayout(saved.secoes, saved.passos), ['passos']);
  assert.deepEqual(moveItem(['a', 'b'], 0, -1), ['a', 'b']);
  assert.deepEqual(moveItem(['a', 'b'], 1, 2), ['a', 'b']);
});

test('portal e prévia renderizam a mesma sequência escolhida no editor', () => {
  const editor: OrderedContent = { secoes: [section(1), section(2)], passos: steps, links: [], layout: ['secao:2', 'passos', 'secao:1'] };
  const saved = serializeOrderedContent(editor);
  const article = detalheApiParaArtigo({ artigo: { artigoId: 9, sistemaNome: 'PROCEC', atualizadoEm: '2026-10-28', titulo: 'Artigo de teste' }, ...saved, midias: [] } as unknown as ArtigoDetalheApi);
  const noop = () => {};
  const portal = renderToStaticMarkup(React.createElement(ArticleDetail, { artigo: article, allArtigos: [], onBack: noop, onSelectArticle: noop, onSelectSistema: noop, onNavigateHome: noop }));
  const preview = renderToStaticMarkup(React.createElement(AdminArticlePreview, { artigo: { ...editor, titulo: 'Artigo de teste', resumo: 'Resumo', status: 'RASCUNHO' }, sistemaNome: 'PROCEC', categoriaNome: 'Teste', midias: [], mediaUrl: () => null, onClose: noop }));
  for (const html of [portal, preview]) {
    assert.ok(html.indexOf('Seção 2') < html.indexOf('Passo a passo'));
    assert.ok(html.indexOf('Passo a passo') < html.indexOf('Seção 1'));
    assert.equal((html.match(/Seção 2/g) ?? []).length, 1);
  }
});

test('editor protegido desativa alças e controles de organização', () => {
  const html = renderToStaticMarkup(React.createElement(ArticleContentEditor, {
    value: { secoes: [section(1)], passos: steps, links: [], layout: ['passos', 'secao:1'] },
    disabled: true, onChange: () => { throw Error('Não deve editar'); }, fieldClass: '',
  }));
  assert.ok(!html.includes('draggable="true"'));
  assert.match(html, /disabled="" aria-label="Subir/);
});
