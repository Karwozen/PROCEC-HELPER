import { Artigo, Sistema, Fonte } from '../types';
import { BASE_COPI_DATA } from '../data/baseCopi';

/**
 * Normalizes text removing accents, diacritics, and converting to lowercase.
 */
export function normalizeText(text: string): string {
  if (!text) return '';
  return text
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();
}

/**
 * Computes Levenshtein distance between two strings.
 */
export function levenshteinDistance(s1: string, s2: string): number {
  const m = s1.length;
  const n = s2.length;
  if (m === 0) return n;
  if (n === 0) return m;

  const d: number[][] = [];
  for (let i = 0; i <= m; i++) {
    d[i] = [i];
  }
  for (let j = 0; j <= n; j++) {
    d[0][j] = j;
  }

  for (let i = 1; i <= m; i++) {
    for (let j = 1; j <= n; j++) {
      const cost = s1[i - 1] === s2[j - 1] ? 0 : 1;
      d[i][j] = Math.min(
        d[i - 1][j] + 1, // deletion
        d[i][j - 1] + 1, // insertion
        d[i - 1][j - 1] + cost // substitution
      );
    }
  }

  return d[m][n];
}

/**
 * Tests if a query token matches a target word or phrase with fuzzy tolerance.
 * Supports typos such as "protoclo" -> "protocolo", "anxos" -> "anexos", "cadatro" -> "cadastro".
 */
function matchesFuzzyToken(queryToken: string, targetWords: string[], fullText: string): boolean {
  // 1. Direct substring match in full text
  if (fullText.includes(queryToken)) {
    return true;
  }

  // 2. Compressed version without hyphens/spaces (e.g. "ecidadao" vs "e-cidadao")
  const compressedQuery = queryToken.replace(/[-_\s]/g, '');
  const compressedFull = fullText.replace(/[-_\s]/g, '');
  if (compressedFull.includes(compressedQuery)) {
    return true;
  }

  // If token is too short (<= 3 chars), require exact prefix/substring
  if (queryToken.length <= 3) {
    return false;
  }

  // Max allowable edit distance based on token length
  const maxDistance = queryToken.length >= 7 ? 2 : 1;

  for (const word of targetWords) {
    if (word.length < 3) continue;

    // Check direct word-to-word distance
    const dist = levenshteinDistance(queryToken, word);
    if (dist <= maxDistance) {
      return true;
    }

    // Check prefix / substring distance for longer words
    if (word.length > queryToken.length) {
      const prefix = word.substring(0, queryToken.length);
      if (levenshteinDistance(queryToken, prefix) <= 1) {
        return true;
      }
      const prefixPlusOne = word.substring(0, queryToken.length + 1);
      if (levenshteinDistance(queryToken, prefixPlusOne) <= maxDistance) {
        return true;
      }
    }
  }

  return false;
}

/**
 * Filters articles based on search query, system, and category.
 * Fully tolerant to accents, casing, and common typos (e.g. "protoclo").
 */
export function filterArtigos(
  artigos: Artigo[],
  query: string,
  sistema: Sistema | 'Todos',
  categoria: string | 'Todas'
): Artigo[] {
  const normQuery = normalizeText(query);
  const searchTokens = normQuery ? normQuery.split(/\s+/).filter(Boolean) : [];

  return artigos.filter((artigo) => {
    // 1. Sistema filter
    if (sistema !== 'Todos' && artigo.sistema !== sistema) {
      return false;
    }

    // 2. Categoria filter
    if (categoria !== 'Todas' && artigo.categoria !== categoria) {
      return false;
    }

    // 3. Search query filter
    if (searchTokens.length > 0) {
      const searchFields = [
        artigo.titulo,
        artigo.resumo,
        artigo.sistema,
        artigo.categoria,
        ...artigo.sintomas,
        ...artigo.palavras_chave,
        ...artigo.passos,
        artigo.quando_procurar_atendimento
      ];

      const fullText = normalizeText(searchFields.join(' '));
      const targetWords = fullText.split(/[^a-z0-9]+/).filter(Boolean);

      // Match all query tokens with fuzzy allowance
      const allTokensMatch = searchTokens.every(token => 
        matchesFuzzyToken(token, targetWords, fullText)
      );

      if (!allTokensMatch) return false;
    }

    return true;
  });
}

/**
 * Gets the most frequent articles (sorted by historical frequency descending)
 */
export function getTopDuvidasFrequentes(artigos: Artigo[], limit = 6): Artigo[] {
  return [...artigos]
    .sort((a, b) => b.frequencia_historica_estimada - a.frequencia_historica_estimada)
    .slice(0, limit);
}

/**
 * Gets related articles for a given article (same system or category, excluding current)
 */
export function getArtigosRelacionados(currentArtigo: Artigo, allArtigos: Artigo[], limit = 3): Artigo[] {
  return allArtigos
    .filter((a) => a.id !== currentArtigo.id)
    .map((a) => {
      let score = 0;
      if (a.sistema === currentArtigo.sistema) score += 3;
      if (a.categoria === currentArtigo.categoria) score += 2;
      const commonKeywords = a.palavras_chave.filter(k => 
        currentArtigo.palavras_chave.some(ck => normalizeText(ck) === normalizeText(k))
      );
      score += commonKeywords.length;
      return { artigo: a, score };
    })
    .sort((a, b) => b.score - a.score || b.artigo.frequencia_historica_estimada - a.artigo.frequencia_historica_estimada)
    .slice(0, limit)
    .map(item => item.artigo);
}

/**
 * Resolves font keys from article to full Fonte objects.
 * Strict privacy: filters out internal audit sources like "historico_copi" and only returns official sources with public URLs.
 */
export function getFontesForArtigo(artigo: Artigo): { key: string; fonte: Fonte }[] {
  return artigo.fontes
    .filter((key) => key !== 'historico_copi')
    .map((key) => {
      const fonte = BASE_COPI_DATA.fontes[key];
      return fonte && fonte.tipo === 'oficial' ? { key, fonte } : null;
    })
    .filter((item): item is { key: string; fonte: Fonte } => item !== null);
}

/**
 * Retrieves official video tutorial if available for the given article.
 */
export function getVideoTutorialForArtigo(artigo: Artigo): { key: string; fonte: Fonte } | null {
  for (const key of artigo.fontes) {
    if (key === 'historico_copi') continue;
    const fonte = BASE_COPI_DATA.fontes[key];
    if (fonte && fonte.tipo === 'oficial' && fonte.url) {
      if (
        key.includes('video') || 
        fonte.url.includes('/videos/') || 
        fonte.url.includes('/Videos') ||
        fonte.titulo.toLowerCase().includes('vídeo') ||
        fonte.titulo.toLowerCase().includes('video')
      ) {
        return { key, fonte };
      }
    }
  }
  return null;
}
