namespace CentralAjuda.Api.Models;

public sealed record SistemaDto(
    int SistemaId,
    string Nome,
    string? Sigla,
    string? Descricao,
    int OrdemExibicao,
    int QuantidadeArtigosPublicados);

public sealed record CategoriaDto(
    int CategoriaId,
    string Nome,
    string Slug,
    string? Descricao,
    int OrdemExibicao,
    int QuantidadeArtigosPublicados);

public sealed record ArtigoResumoDto(
    int ArtigoId,
    string Titulo,
    string Slug,
    string Resumo,
    string? PalavrasChave,
    bool Destaque,
    int OrdemExibicao,
    string? SeoTitulo,
    string? SeoDescricao,
    DateTime? PublicadoEm,
    DateTime AtualizadoEm,
    string SistemaNome,
    string? SistemaSigla,
    string CategoriaNome,
    string CategoriaSlug);

public sealed record ArtigoCabecalhoDto(
    int ArtigoId,
    string Titulo,
    string Slug,
    string Resumo,
    string? PalavrasChave,
    bool Destaque,
    string? SeoTitulo,
    string? SeoDescricao,
    DateTime? PublicadoEm,
    DateTime AtualizadoEm,
    string SistemaNome,
    string? SistemaSigla,
    string CategoriaNome,
    string CategoriaSlug);

public sealed record SecaoDto(
    int SecaoId,
    string Tipo,
    string? Titulo,
    string Conteudo,
    int Ordem,
    bool IniciaRecolhida);

public sealed record PassoDto(
    int PassoId,
    int Ordem,
    string Titulo,
    string Instrucao,
    string? Aviso);

public sealed record MidiaDto(
    int MidiaId,
    int? ArtigoId,
    int? SecaoId,
    int? PassoId,
    string Tipo,
    string Origem,
    string? NomeOriginal,
    string? MimeType,
    string? Url,
    long? TamanhoBytes,
    string? TextoAlternativo,
    string? Legenda,
    int? DuracaoSegundos,
    int Ordem,
    bool PossuiConteudoBinario);

public sealed record LinkDto(
    int LinkId,
    int? PassoId,
    string Titulo,
    string Url,
    int Ordem);

public sealed record ArtigoDetalheDto(
    ArtigoCabecalhoDto Artigo,
    IReadOnlyList<SecaoDto> Secoes,
    IReadOnlyList<PassoDto> Passos,
    IReadOnlyList<MidiaDto> Midias,
    IReadOnlyList<LinkDto> Links,
    DateTime? RevisadoEm);

public sealed record PagedResult<T>(
    IReadOnlyList<T> Itens,
    int Total,
    int Pagina,
    int TamanhoPagina);

public sealed record FeedbackRequest(bool Resolvido, string? Dispositivo);

public sealed record FeedbackRegistradoDto(long FeedbackId, bool Resolvido, bool Criado);

public sealed record ConteudoMidiaDto(
    string NomeOriginal,
    string MimeType,
    byte[] Conteudo,
    long TamanhoBytes,
    DateTime AtualizadaEm,
    string VersaoLinha);
