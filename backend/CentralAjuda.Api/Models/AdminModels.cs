namespace CentralAjuda.Api.Models;

public sealed record FeedbackArtigoDto(int ArtigoId, string Titulo, string SistemaNome, long Resolveu, long NaoResolveu);

public sealed record ResumoEditorialDto(
    IReadOnlyDictionary<string, int> Contagens,
    IReadOnlyList<FeedbackArtigoDto> Feedback);

public sealed record UsuarioAdminDto(
    int UsuarioAdminId,
    string Nome,
    string? Email,
    string LoginInstitucional,
    string TipoAutenticacao,
    string Perfil,
    bool Ativo,
    DateTime? UltimoAcessoEm);

public sealed record AdminArtigoResumoDto(
    int ArtigoId,
    string Titulo,
    string Slug,
    string Resumo,
    string Status,
    bool Destaque,
    int OrdemExibicao,
    int NumeroVersaoAtual,
    DateTime CriadoEm,
    DateTime AtualizadoEm,
    DateTime? PublicadoEm,
    DateTime? ArquivadoEm,
    string VersaoLinha,
    int SistemaId,
    string SistemaNome,
    string? SistemaSigla,
    int CategoriaId,
    string CategoriaNome,
    string CategoriaSlug);

public sealed record AdminArtigoCabecalhoDto(
    int ArtigoId,
    int SistemaId,
    int CategoriaId,
    string Titulo,
    string Slug,
    string Resumo,
    string? PalavrasChave,
    string? TextoBuscaNormalizado,
    string Status,
    bool Destaque,
    int OrdemExibicao,
    string? SeoTitulo,
    string? SeoDescricao,
    int NumeroVersaoAtual,
    DateTime CriadoEm,
    DateTime AtualizadoEm,
    DateTime? PublicadoEm,
    DateTime? ArquivadoEm,
    string VersaoLinha,
    string SistemaNome,
    string? SistemaSigla,
    string CategoriaNome,
    string CategoriaSlug);

public sealed record AdminSecaoDto(
    int SecaoId,
    string Tipo,
    string? Titulo,
    string Conteudo,
    int Ordem,
    bool IniciaRecolhida,
    bool Ativa,
    string VersaoLinha);

public sealed record AdminPassoDto(
    int PassoId,
    int Ordem,
    string Titulo,
    string Instrucao,
    string? Aviso,
    bool Ativo,
    string VersaoLinha);

public sealed record AdminMidiaDto(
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
    bool Ativa,
    string VersaoLinha,
    bool PossuiConteudoBinario);

public sealed record AdminLinkDto(
    int LinkId,
    int? PassoId,
    string Titulo,
    string Url,
    int Ordem,
    bool Ativo);

public sealed record AdminVersaoDto(
    long ArtigoVersaoId,
    int NumeroVersao,
    string? Motivo,
    int? CriadaPorId,
    DateTime CriadaEm);

public sealed record AdminArtigoDetalheDto(
    AdminArtigoCabecalhoDto Artigo,
    IReadOnlyList<AdminSecaoDto> Secoes,
    IReadOnlyList<AdminPassoDto> Passos,
    IReadOnlyList<AdminMidiaDto> Midias,
    IReadOnlyList<AdminLinkDto> Links,
    IReadOnlyList<AdminVersaoDto> Versoes);

public sealed record EstadoEdicaoArtigoDto(
    int ArtigoId,
    string Status);

public sealed record SalvarArtigoRequest(
    int SistemaId,
    int CategoriaId,
    string Titulo,
    string Slug,
    string Resumo,
    string? PalavrasChave,
    string? TextoBuscaNormalizado,
    bool Destaque,
    int OrdemExibicao,
    string? SeoTitulo,
    string? SeoDescricao,
    string? VersaoLinha);

public sealed record SecaoInput(
    int Ordem,
    string Tipo,
    string? Titulo,
    string Conteudo,
    bool IniciaRecolhida);

public sealed record PassoInput(
    int Ordem,
    string Titulo,
    string Instrucao,
    string? Aviso);

public sealed record LinkInput(
    int Ordem,
    int? PassoOrdem,
    string Titulo,
    string Url);

public sealed record SalvarConteudoRequest(
    IReadOnlyList<SecaoInput> Secoes,
    IReadOnlyList<PassoInput> Passos,
    IReadOnlyList<LinkInput> Links,
    string VersaoLinha);

public sealed record AlterarStatusRequest(string Status, string VersaoLinha);

public sealed record SalvarMidiaUrlRequest(
    string Tipo,
    string Url,
    string? TextoAlternativo,
    string? Legenda,
    int? DuracaoSegundos,
    int Ordem,
    string? VersaoLinha);

public sealed record DesativarMidiaRequest(string VersaoLinha);

public sealed record OperacaoArtigoDto(
    int ArtigoId,
    string Status,
    int NumeroVersaoAtual,
    string VersaoLinha);

public sealed record OperacaoConteudoDto(
    int ArtigoId,
    int NumeroVersaoAtual,
    string VersaoLinha);

public sealed record OperacaoStatusDto(
    int ArtigoId,
    string Status,
    DateTime? PublicadoEm,
    DateTime? ArquivadoEm,
    int NumeroVersaoAtual,
    string VersaoLinha);

public sealed record OperacaoMidiaDto(
    int MidiaId,
    int ArtigoId,
    string Tipo,
    string? Url,
    bool Ativa,
    string VersaoLinha);
