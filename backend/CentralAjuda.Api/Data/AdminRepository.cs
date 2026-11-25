using System.Data;
using System.Xml.Linq;
using CentralAjuda.Api.Models;
using Microsoft.Data.SqlClient;

namespace CentralAjuda.Api.Data;

public sealed class AdminRepository(SqlConnectionFactory connectionFactory)
{
    public async Task<UsuarioAdminDto?> ObterUsuarioPorLoginAsync(
        string loginInstitucional,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(
            connection,
            "portal.sp_Autenticacao_ObterUsuarioPorLogin");

        command.Parameters.AddNVarChar("@LoginInstitucional", 150, loginInstitucional);
        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);

        if (!await reader.ReadAsync(ct))
        {
            return null;
        }

        return new UsuarioAdminDto(
            reader.GetInt32("UsuarioAdminId"),
            reader.GetString("Nome"),
            reader.GetNullableString("Email"),
            reader.GetString("LoginInstitucional"),
            reader.GetString("TipoAutenticacao"),
            reader.GetString("Perfil"),
            reader.GetBoolean("Ativo"),
            reader.GetNullableDateTime("UltimoAcessoEm"));
    }

    public async Task RegistrarAcessoAsync(int usuarioAdminId, CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(
            connection,
            "portal.sp_Autenticacao_RegistrarAcesso");

        command.Parameters.Add("@UsuarioAdminId", SqlDbType.Int).Value = usuarioAdminId;
        await command.ExecuteNonQueryAsync(ct);
    }

    public async Task<PagedResult<AdminArtigoResumoDto>> ListarArtigosAsync(
        string? status,
        int? sistemaId,
        int? categoriaId,
        string? busca,
        int pagina,
        int tamanhoPagina,
        CancellationToken ct)
    {
        var itens = new List<AdminArtigoResumoDto>();
        var total = 0;

        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_ListarArtigos");

        var statusParameter = command.Parameters.Add("@Status", SqlDbType.VarChar, 20);
        statusParameter.Value = string.IsNullOrWhiteSpace(status)
            ? DBNull.Value
            : status.Trim().ToUpperInvariant();

        command.Parameters.AddNullableInt("@SistemaId", sistemaId);
        command.Parameters.AddNullableInt("@CategoriaId", categoriaId);
        command.Parameters.AddNVarChar("@Busca", 400, busca);
        command.Parameters.Add("@Pagina", SqlDbType.Int).Value = pagina;
        command.Parameters.Add("@TamanhoPagina", SqlDbType.Int).Value = tamanhoPagina;

        await using var reader = await command.ExecuteReaderAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            total = reader.GetInt32("TotalRegistros");
            itens.Add(new AdminArtigoResumoDto(
                reader.GetInt32("ArtigoId"),
                reader.GetString("Titulo"),
                reader.GetString("Slug"),
                reader.GetString("Resumo"),
                reader.GetString("Status"),
                reader.GetBoolean("Destaque"),
                reader.GetInt32("OrdemExibicao"),
                reader.GetInt32("NumeroVersaoAtual"),
                reader.GetDateTime("CriadoEm"),
                reader.GetDateTime("AtualizadoEm"),
                reader.GetNullableDateTime("PublicadoEm"),
                reader.GetNullableDateTime("ArquivadoEm"),
                Convert.ToBase64String(reader.GetBytes("VersaoLinha")),
                reader.GetInt32("SistemaId"),
                reader.GetString("SistemaNome"),
                reader.GetNullableString("SistemaSigla"),
                reader.GetInt32("CategoriaId"),
                reader.GetString("CategoriaNome"),
                reader.GetString("CategoriaSlug")));
        }

        return new PagedResult<AdminArtigoResumoDto>(itens, total, pagina, tamanhoPagina);
    }

    public async Task<ResumoEditorialDto> ObterResumoEditorialAsync(CancellationToken ct)
    {
        var contagens = new Dictionary<string, int>();
        var feedback = new List<FeedbackArtigoDto>();
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_ResumoEditorial");
        await using var reader = await command.ExecuteReaderAsync(ct);

        while (await reader.ReadAsync(ct))
            contagens.Add(reader.GetString("Status"), reader.GetInt32("Quantidade"));

        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            feedback.Add(new FeedbackArtigoDto(
                reader.GetInt32("ArtigoId"), reader.GetString("Titulo"),
                reader.GetString("SistemaNome"), reader.GetInt64("Resolveu"),
                reader.GetInt64("NaoResolveu")));
        }

        return new ResumoEditorialDto(contagens, feedback);
    }

    public async Task<AdminArtigoDetalheDto?> ObterArtigoAsync(int artigoId, CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_ObterArtigo");
        command.Parameters.Add("@ArtigoId", SqlDbType.Int).Value = artigoId;
        await using var reader = await command.ExecuteReaderAsync(ct);

        if (!await reader.ReadAsync(ct))
        {
            return null;
        }

        var artigo = new AdminArtigoCabecalhoDto(
            reader.GetInt32("ArtigoId"),
            reader.GetInt32("SistemaId"),
            reader.GetInt32("CategoriaId"),
            reader.GetString("Titulo"),
            reader.GetString("Slug"),
            reader.GetString("Resumo"),
            reader.GetNullableString("PalavrasChave"),
            reader.GetNullableString("TextoBuscaNormalizado"),
            reader.GetString("Status"),
            reader.GetBoolean("Destaque"),
            reader.GetInt32("OrdemExibicao"),
            reader.GetNullableString("SeoTitulo"),
            reader.GetNullableString("SeoDescricao"),
            reader.GetInt32("NumeroVersaoAtual"),
            reader.GetDateTime("CriadoEm"),
            reader.GetDateTime("AtualizadoEm"),
            reader.GetNullableDateTime("PublicadoEm"),
            reader.GetNullableDateTime("ArquivadoEm"),
            Convert.ToBase64String(reader.GetBytes("VersaoLinha")),
            reader.GetString("SistemaNome"),
            reader.GetNullableString("SistemaSigla"),
            reader.GetString("CategoriaNome"),
            reader.GetString("CategoriaSlug"));

        var secoes = new List<AdminSecaoDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            secoes.Add(new AdminSecaoDto(
                reader.GetInt32("SecaoId"),
                reader.GetString("Tipo"),
                reader.GetNullableString("Titulo"),
                reader.GetString("Conteudo"),
                reader.GetInt32("Ordem"),
                reader.GetBoolean("IniciaRecolhida"),
                reader.GetBoolean("Ativa"),
                Convert.ToBase64String(reader.GetBytes("VersaoLinha"))));
        }

        var passos = new List<AdminPassoDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            passos.Add(new AdminPassoDto(
                reader.GetInt32("PassoId"),
                reader.GetInt32("Ordem"),
                reader.GetString("Titulo"),
                reader.GetString("Instrucao"),
                reader.GetNullableString("Aviso"),
                reader.GetBoolean("Ativo"),
                Convert.ToBase64String(reader.GetBytes("VersaoLinha"))));
        }

        var midias = new List<AdminMidiaDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            midias.Add(new AdminMidiaDto(
                reader.GetInt32("MidiaId"),
                reader.GetNullableInt32("ArtigoId"),
                reader.GetNullableInt32("SecaoId"),
                reader.GetNullableInt32("PassoId"),
                reader.GetString("Tipo"),
                reader.GetString("Origem"),
                reader.GetNullableString("NomeOriginal"),
                reader.GetNullableString("MimeType"),
                reader.GetNullableString("Url"),
                reader.GetNullableInt64("TamanhoBytes"),
                reader.GetNullableString("TextoAlternativo"),
                reader.GetNullableString("Legenda"),
                reader.GetNullableInt32("DuracaoSegundos"),
                reader.GetInt32("Ordem"),
                reader.GetBoolean("Ativa"),
                Convert.ToBase64String(reader.GetBytes("VersaoLinha")),
                reader.GetInt32("PossuiConteudoBinario") == 1));
        }

        var links = new List<AdminLinkDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            links.Add(new AdminLinkDto(
                reader.GetInt32("LinkId"),
                reader.GetNullableInt32("PassoId"),
                reader.GetString("Titulo"),
                reader.GetString("Url"),
                reader.GetInt32("Ordem"),
                reader.GetBoolean("Ativo")));
        }

        var versoes = new List<AdminVersaoDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            versoes.Add(new AdminVersaoDto(
                reader.GetInt64("ArtigoVersaoId"),
                reader.GetInt32("NumeroVersao"),
                reader.GetNullableString("Motivo"),
                reader.GetNullableInt32("CriadaPorId"),
                reader.GetDateTime("CriadaEm")));
        }

        return new AdminArtigoDetalheDto(artigo, secoes, passos, midias, links, versoes);
    }

    public async Task<EstadoEdicaoArtigoDto?> ObterEstadoEdicaoAsync(
        int? artigoId,
        int? midiaId,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_ObterEstadoEdicao");
        command.Parameters.AddNullableInt("@ArtigoId", artigoId);
        command.Parameters.AddNullableInt("@MidiaId", midiaId);

        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        if (!await reader.ReadAsync(ct))
        {
            return null;
        }

        return new EstadoEdicaoArtigoDto(
            reader.GetInt32("ArtigoId"),
            reader.GetString("Status"));
    }

    public async Task<OperacaoArtigoDto> SalvarArtigoAsync(
        int? artigoId,
        SalvarArtigoRequest request,
        int usuarioAdminId,
        byte[]? versaoLinha,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_SalvarArtigo");

        command.Parameters.AddNullableInt("@ArtigoId", artigoId);
        command.Parameters.Add("@SistemaId", SqlDbType.Int).Value = request.SistemaId;
        command.Parameters.Add("@CategoriaId", SqlDbType.Int).Value = request.CategoriaId;
        command.Parameters.AddNVarChar("@Titulo", 220, request.Titulo);
        command.Parameters.AddNVarChar("@Slug", 220, request.Slug);
        command.Parameters.AddNVarChar("@Resumo", 1000, request.Resumo);
        command.Parameters.AddNVarChar("@PalavrasChave", 1000, request.PalavrasChave);
        command.Parameters.AddNVarChar("@TextoBuscaNormalizado", 2000, request.TextoBuscaNormalizado);
        command.Parameters.Add("@Destaque", SqlDbType.Bit).Value = request.Destaque;
        command.Parameters.Add("@OrdemExibicao", SqlDbType.Int).Value = request.OrdemExibicao;
        command.Parameters.AddNVarChar("@SeoTitulo", 70, request.SeoTitulo);
        command.Parameters.AddNVarChar("@SeoDescricao", 170, request.SeoDescricao);
        command.Parameters.Add("@UsuarioAdminId", SqlDbType.Int).Value = usuarioAdminId;
        command.Parameters.AddRowVersion("@VersaoLinha", versaoLinha);

        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        await reader.ReadAsync(ct);
        return new OperacaoArtigoDto(
            reader.GetInt32("ArtigoId"),
            reader.GetString("Status"),
            reader.GetInt32("NumeroVersaoAtual"),
            Convert.ToBase64String(reader.GetBytes("VersaoLinha")));
    }

    public async Task<OperacaoConteudoDto> SalvarConteudoAsync(
        int artigoId,
        SalvarConteudoRequest request,
        int usuarioAdminId,
        byte[] versaoLinha,
        CancellationToken ct)
    {
        var xml = CriarConteudoXml(request);
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_SalvarConteudoArtigo");

        command.Parameters.Add("@ArtigoId", SqlDbType.Int).Value = artigoId;
        command.Parameters.Add("@Conteudo", SqlDbType.Xml).Value = xml;
        command.Parameters.Add("@UsuarioAdminId", SqlDbType.Int).Value = usuarioAdminId;
        command.Parameters.AddRowVersion("@VersaoLinha", versaoLinha);

        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        await reader.ReadAsync(ct);
        return new OperacaoConteudoDto(
            reader.GetInt32("ArtigoId"),
            reader.GetInt32("NumeroVersaoAtual"),
            Convert.ToBase64String(reader.GetBytes("VersaoLinha")));
    }

    public async Task<OperacaoStatusDto> AlterarStatusAsync(
        int artigoId,
        string status,
        int usuarioAdminId,
        byte[] versaoLinha,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_AlterarStatusArtigo");

        command.Parameters.Add("@ArtigoId", SqlDbType.Int).Value = artigoId;
        command.Parameters.Add("@StatusDestino", SqlDbType.VarChar, 20).Value = status;
        command.Parameters.Add("@UsuarioAdminId", SqlDbType.Int).Value = usuarioAdminId;
        command.Parameters.AddRowVersion("@VersaoLinha", versaoLinha);

        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        await reader.ReadAsync(ct);
        return new OperacaoStatusDto(
            reader.GetInt32("ArtigoId"),
            reader.GetString("Status"),
            reader.GetNullableDateTime("PublicadoEm"),
            reader.GetNullableDateTime("ArquivadoEm"),
            reader.GetInt32("NumeroVersaoAtual"),
            Convert.ToBase64String(reader.GetBytes("VersaoLinha")));
    }

    public async Task<OperacaoMidiaDto> SalvarMidiaUrlAsync(
        int? midiaId,
        int artigoId,
        SalvarMidiaUrlRequest request,
        int usuarioAdminId,
        byte[]? versaoLinha,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_SalvarMidiaUrl");

        command.Parameters.AddNullableInt("@MidiaId", midiaId);
        command.Parameters.Add("@ArtigoId", SqlDbType.Int).Value = artigoId;
        command.Parameters.Add("@Tipo", SqlDbType.VarChar, 20).Value = request.Tipo.Trim().ToUpperInvariant();
        command.Parameters.AddNVarChar("@Url", 2048, request.Url);
        command.Parameters.AddNVarChar("@TextoAlternativo", 500, request.TextoAlternativo);
        command.Parameters.AddNVarChar("@Legenda", 1000, request.Legenda);
        command.Parameters.AddNullableInt("@DuracaoSegundos", request.DuracaoSegundos);
        command.Parameters.Add("@Ordem", SqlDbType.Int).Value = request.Ordem;
        command.Parameters.Add("@UsuarioAdminId", SqlDbType.Int).Value = usuarioAdminId;
        command.Parameters.AddRowVersion("@VersaoLinha", versaoLinha);

        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        await reader.ReadAsync(ct);
        return new OperacaoMidiaDto(
            reader.GetInt32("MidiaId"),
            reader.GetInt32("ArtigoId"),
            reader.GetString("Tipo"),
            reader.GetNullableString("Url"),
            reader.GetBoolean("Ativa"),
            Convert.ToBase64String(reader.GetBytes("VersaoLinha")));
    }

    public async Task<OperacaoMidiaDto> SalvarImagemBancoAsync(
        int artigoId,
        string nomeOriginal,
        string mimeType,
        byte[] conteudo,
        string textoAlternativo,
        string? legenda,
        int ordem,
        int usuarioAdminId,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_SalvarImagemBanco");
        command.Parameters.Add("@ArtigoId", SqlDbType.Int).Value = artigoId;
        command.Parameters.AddNVarChar("@NomeOriginal", 260, nomeOriginal);
        command.Parameters.AddNVarChar("@MimeType", 100, mimeType);
        command.Parameters.Add("@Conteudo", SqlDbType.VarBinary, -1).Value = conteudo;
        command.Parameters.Add("@TamanhoBytes", SqlDbType.BigInt).Value = conteudo.LongLength;
        command.Parameters.AddNVarChar("@TextoAlternativo", 500, textoAlternativo);
        command.Parameters.AddNVarChar("@Legenda", 1000, legenda);
        command.Parameters.Add("@Ordem", SqlDbType.Int).Value = ordem;
        command.Parameters.Add("@UsuarioAdminId", SqlDbType.Int).Value = usuarioAdminId;

        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        await reader.ReadAsync(ct);
        return new OperacaoMidiaDto(
            reader.GetInt32("MidiaId"),
            reader.GetInt32("ArtigoId"),
            reader.GetString("Tipo"),
            reader.GetNullableString("Url"),
            reader.GetBoolean("Ativa"),
            Convert.ToBase64String(reader.GetBytes("VersaoLinha")));
    }

    public async Task<ConteudoMidiaDto?> ObterConteudoMidiaAsync(
        int midiaId,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_ObterConteudoMidia");
        command.Parameters.Add("@MidiaId", SqlDbType.Int).Value = midiaId;
        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);

        if (!await reader.ReadAsync(ct))
        {
            return null;
        }

        return new ConteudoMidiaDto(
            reader.GetString("NomeOriginal"),
            reader.GetString("MimeType"),
            reader.GetBytes("Conteudo"),
            reader.GetInt64("TamanhoBytes"),
            reader.GetDateTime("AtualizadaEm"),
            Convert.ToBase64String(reader.GetBytes("VersaoLinha")));
    }

    public async Task DesativarMidiaAsync(
        int midiaId,
        int usuarioAdminId,
        byte[] versaoLinha,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Admin_DesativarMidia");
        command.Parameters.Add("@MidiaId", SqlDbType.Int).Value = midiaId;
        command.Parameters.Add("@UsuarioAdminId", SqlDbType.Int).Value = usuarioAdminId;
        command.Parameters.AddRowVersion("@VersaoLinha", versaoLinha);
        await command.ExecuteNonQueryAsync(ct);
    }

    private static string CriarConteudoXml(SalvarConteudoRequest request)
    {
        var documento = new XDocument(
            new XElement("conteudo",
                new XElement("secoes",
                    request.Secoes.Select(item =>
                        new XElement("secao",
                            new XAttribute("ordem", item.Ordem),
                            new XAttribute("tipo", item.Tipo.Trim().ToUpperInvariant()),
                            new XAttribute("recolhida", item.IniciaRecolhida ? 1 : 0),
                            new XElement("titulo", item.Titulo ?? string.Empty),
                            new XElement("conteudo", item.Conteudo)))),
                new XElement("passos",
                    request.Passos.Select(item =>
                        new XElement("passo",
                            new XAttribute("ordem", item.Ordem),
                            new XElement("titulo", item.Titulo),
                            new XElement("instrucao", item.Instrucao),
                            new XElement("aviso", item.Aviso ?? string.Empty)))),
                new XElement("links",
                    request.Links.Select(item =>
                    {
                        var elemento = new XElement("link",
                            new XAttribute("ordem", item.Ordem),
                            new XElement("titulo", item.Titulo),
                            new XElement("url", item.Url));
                        if (item.PassoOrdem.HasValue)
                        {
                            elemento.Add(new XAttribute("passoOrdem", item.PassoOrdem.Value));
                        }
                        return elemento;
                    }))));

        return documento.ToString(SaveOptions.DisableFormatting);
    }

    private static SqlCommand CriarProcedure(SqlConnection connection, string nome) =>
        new(nome, connection)
        {
            CommandType = CommandType.StoredProcedure,
            CommandTimeout = 30
        };
}

internal static class AdminSqlExtensions
{
    public static SqlParameter AddNullableInt(
        this SqlParameterCollection parameters,
        string name,
        int? value)
    {
        var parameter = parameters.Add(name, SqlDbType.Int);
        parameter.Value = value.HasValue ? value.Value : DBNull.Value;
        return parameter;
    }

    public static byte[] GetBytes(this SqlDataReader reader, string name) =>
        (byte[])reader.GetValue(reader.GetOrdinal(name));

    public static SqlParameter AddRowVersion(
        this SqlParameterCollection parameters,
        string name,
        byte[]? value)
    {
        var parameter = parameters.Add(name, SqlDbType.VarBinary, 8);
        parameter.Value = value is null ? DBNull.Value : value;
        return parameter;
    }
}
