using System.Data;
using CentralAjuda.Api.Models;
using Microsoft.Data.SqlClient;

namespace CentralAjuda.Api.Data;

public sealed class PublicoRepository(SqlConnectionFactory connectionFactory)
{
    public async Task<bool> VerificarConexaoAsync(CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Publico_ListarSistemas");
        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        return true;
    }

    public async Task<IReadOnlyList<SistemaDto>> ListarSistemasAsync(CancellationToken ct)
    {
        var itens = new List<SistemaDto>();
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Publico_ListarSistemas");
        await using var reader = await command.ExecuteReaderAsync(ct);

        while (await reader.ReadAsync(ct))
        {
            itens.Add(new SistemaDto(
                reader.GetInt32("SistemaId"),
                reader.GetString("Nome"),
                reader.GetNullableString("Sigla"),
                reader.GetNullableString("Descricao"),
                reader.GetInt32("OrdemExibicao"),
                reader.GetInt32("QuantidadeArtigosPublicados")));
        }

        return itens;
    }

    public async Task<IReadOnlyList<CategoriaDto>> ListarCategoriasAsync(
        string? sistemaSigla,
        CancellationToken ct)
    {
        var itens = new List<CategoriaDto>();
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Publico_ListarCategorias");
        command.Parameters.AddNVarChar("@SistemaSigla", 30, sistemaSigla);
        await using var reader = await command.ExecuteReaderAsync(ct);

        while (await reader.ReadAsync(ct))
        {
            itens.Add(new CategoriaDto(
                reader.GetInt32("CategoriaId"),
                reader.GetString("Nome"),
                reader.GetString("Slug"),
                reader.GetNullableString("Descricao"),
                reader.GetInt32("OrdemExibicao"),
                reader.GetInt32("QuantidadeArtigosPublicados")));
        }

        return itens;
    }

    public async Task<PagedResult<ArtigoResumoDto>> ListarArtigosAsync(
        string? sistemaSigla,
        string? categoriaSlug,
        string? busca,
        bool somenteDestaques,
        int pagina,
        int tamanhoPagina,
        CancellationToken ct)
    {
        var itens = new List<ArtigoResumoDto>();
        var total = 0;

        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Publico_ListarArtigos");
        command.Parameters.AddNVarChar("@SistemaSigla", 30, sistemaSigla);
        command.Parameters.AddNVarChar("@CategoriaSlug", 180, categoriaSlug);
        command.Parameters.AddNVarChar("@Busca", 400, busca);
        command.Parameters.Add("@SomenteDestaques", SqlDbType.Bit).Value = somenteDestaques;
        command.Parameters.Add("@Pagina", SqlDbType.Int).Value = pagina;
        command.Parameters.Add("@TamanhoPagina", SqlDbType.Int).Value = tamanhoPagina;

        await using var reader = await command.ExecuteReaderAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            total = reader.GetInt32("TotalRegistros");
            itens.Add(new ArtigoResumoDto(
                reader.GetInt32("ArtigoId"),
                reader.GetString("Titulo"),
                reader.GetString("Slug"),
                reader.GetString("Resumo"),
                reader.GetNullableString("PalavrasChave"),
                reader.GetBoolean("Destaque"),
                reader.GetInt32("OrdemExibicao"),
                reader.GetNullableString("SeoTitulo"),
                reader.GetNullableString("SeoDescricao"),
                reader.GetNullableDateTime("PublicadoEm"),
                reader.GetDateTime("AtualizadoEm"),
                reader.GetString("SistemaNome"),
                reader.GetNullableString("SistemaSigla"),
                reader.GetString("CategoriaNome"),
                reader.GetString("CategoriaSlug")));
        }

        return new PagedResult<ArtigoResumoDto>(itens, total, pagina, tamanhoPagina);
    }

    public async Task<ArtigoDetalheDto?> ObterArtigoPorSlugAsync(
        string slug,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Publico_ObterArtigoPorSlug");
        command.Parameters.AddNVarChar("@Slug", 220, slug);
        await using var reader = await command.ExecuteReaderAsync(ct);

        if (!await reader.ReadAsync(ct))
        {
            return null;
        }

        var cabecalho = new ArtigoCabecalhoDto(
            reader.GetInt32("ArtigoId"),
            reader.GetString("Titulo"),
            reader.GetString("Slug"),
            reader.GetString("Resumo"),
            reader.GetNullableString("PalavrasChave"),
            reader.GetBoolean("Destaque"),
            reader.GetNullableString("SeoTitulo"),
            reader.GetNullableString("SeoDescricao"),
            reader.GetNullableDateTime("PublicadoEm"),
            reader.GetDateTime("AtualizadoEm"),
            reader.GetString("SistemaNome"),
            reader.GetNullableString("SistemaSigla"),
            reader.GetString("CategoriaNome"),
            reader.GetString("CategoriaSlug"));

        var secoes = new List<SecaoDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            secoes.Add(new SecaoDto(
                reader.GetInt32("SecaoId"),
                reader.GetString("Tipo"),
                reader.GetNullableString("Titulo"),
                reader.GetString("Conteudo"),
                reader.GetInt32("Ordem"),
                reader.GetBoolean("IniciaRecolhida")));
        }

        var passos = new List<PassoDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            passos.Add(new PassoDto(
                reader.GetInt32("PassoId"),
                reader.GetInt32("Ordem"),
                reader.GetString("Titulo"),
                reader.GetString("Instrucao"),
                reader.GetNullableString("Aviso")));
        }

        var midias = new List<MidiaDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            midias.Add(new MidiaDto(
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
                reader.GetInt32("PossuiConteudoBinario") == 1));
        }

        var links = new List<LinkDto>();
        await reader.NextResultAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            links.Add(new LinkDto(
                reader.GetInt32("LinkId"),
                reader.GetNullableInt32("PassoId"),
                reader.GetString("Titulo"),
                reader.GetString("Url"),
                reader.GetInt32("Ordem")));
        }

        await reader.DisposeAsync();
        await using var revisao = CriarProcedure(connection, "portal.sp_Publico_ObterRevisaoArtigo");
        revisao.Parameters.Add("@ArtigoId", SqlDbType.Int).Value = cabecalho.ArtigoId;
        var resultadoRevisao = await revisao.ExecuteScalarAsync(ct);
        var revisadoEm = resultadoRevisao is DateTime data
            ? DateTime.SpecifyKind(data, DateTimeKind.Utc)
            : (DateTime?)null;

        return new ArtigoDetalheDto(cabecalho, secoes, passos, midias, links, revisadoEm);
    }

    public async Task<bool?> ConsultarFeedbackAsync(string slug, byte[] navegadorHash, CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Publico_ConsultarFeedback");
        command.Parameters.AddNVarChar("@Slug", 220, slug);
        command.Parameters.Add("@NavegadorHash", SqlDbType.Binary, 32).Value = navegadorHash;
        return await command.ExecuteScalarAsync(ct) is bool resolvido ? resolvido : null;
    }

    public async Task<FeedbackRegistradoDto?> RegistrarFeedbackAsync(
        string slug,
        bool resolvido,
        byte[] navegadorHash,
        string origem,
        string? dispositivo,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Publico_RegistrarFeedback");
        command.Parameters.AddNVarChar("@Slug", 220, slug);
        command.Parameters.Add("@Resolvido", SqlDbType.Bit).Value = resolvido;
        command.Parameters.Add("@NavegadorHash", SqlDbType.Binary, 32).Value = navegadorHash;
        command.Parameters.AddNVarChar("@Origem", 50, origem);
        command.Parameters.AddNVarChar("@Dispositivo", 30, dispositivo);

        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        return await reader.ReadAsync(ct)
            ? new FeedbackRegistradoDto(reader.GetInt64("FeedbackId"), reader.GetBoolean("Resolvido"), reader.GetBoolean("Criado"))
            : null;
    }

    public async Task<ConteudoMidiaDto?> ObterConteudoMidiaAsync(
        int midiaId,
        CancellationToken ct)
    {
        await using var connection = await connectionFactory.AbrirAsync(ct);
        await using var command = CriarProcedure(connection, "portal.sp_Publico_ObterConteudoMidia");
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

    private static SqlCommand CriarProcedure(SqlConnection connection, string nome)
    {
        return new SqlCommand(nome, connection)
        {
            CommandType = CommandType.StoredProcedure,
            CommandTimeout = 30
        };
    }
}

internal static class SqlExtensions
{
    public static SqlParameter AddNVarChar(
        this SqlParameterCollection parameters,
        string name,
        int size,
        string? value)
    {
        var parameter = parameters.Add(name, SqlDbType.NVarChar, size);
        parameter.Value = string.IsNullOrWhiteSpace(value) ? DBNull.Value : value.Trim();
        return parameter;
    }

    public static string? GetNullableString(this SqlDataReader reader, string name) =>
        reader.IsDBNull(reader.GetOrdinal(name)) ? null : reader.GetString(reader.GetOrdinal(name));

    public static string GetString(this SqlDataReader reader, string name) =>
        reader.GetString(reader.GetOrdinal(name));

    public static int GetInt32(this SqlDataReader reader, string name) =>
        reader.GetInt32(reader.GetOrdinal(name));

    public static bool GetBoolean(this SqlDataReader reader, string name) =>
        reader.GetBoolean(reader.GetOrdinal(name));

    public static DateTime GetDateTime(this SqlDataReader reader, string name) =>
        reader.GetDateTime(reader.GetOrdinal(name));

    public static int? GetNullableInt32(this SqlDataReader reader, string name) =>
        reader.IsDBNull(reader.GetOrdinal(name)) ? null : reader.GetInt32(reader.GetOrdinal(name));

    public static long? GetNullableInt64(this SqlDataReader reader, string name) =>
        reader.IsDBNull(reader.GetOrdinal(name)) ? null : reader.GetInt64(reader.GetOrdinal(name));

    public static DateTime? GetNullableDateTime(this SqlDataReader reader, string name) =>
        reader.IsDBNull(reader.GetOrdinal(name)) ? null : reader.GetDateTime(reader.GetOrdinal(name));
}
