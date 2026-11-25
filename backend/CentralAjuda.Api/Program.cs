using System.Security.Cryptography;
using System.Threading.RateLimiting;
using CentralAjuda.Api.Data;
using CentralAjuda.Api.Infrastructure;
using CentralAjuda.Api.Models;
using CentralAjuda.Api.Security;
using Microsoft.AspNetCore.Authentication.Negotiate;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http.Features;

const long MaxImageBytes = 5L * 1024 * 1024;
const long MaxUploadRequestBytes = 6L * 1024 * 1024;
const string FeedbackCookie = "copi_feedback";

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<SqlExceptionHandler>();
builder.Services.AddSingleton<SqlConnectionFactory>();
builder.Services.AddScoped<PublicoRepository>();
builder.Services.AddScoped<AdminRepository>();
builder.Services.AddHttpContextAccessor();
builder.Services.Configure<FormOptions>(options =>
{
    options.MultipartBodyLengthLimit = MaxUploadRequestBytes;
});

builder.Services
    .AddAuthentication(NegotiateDefaults.AuthenticationScheme)
    .AddNegotiate();

builder.Services.AddAuthorization(options =>
{
    options.AddPolicy(PortalAdminRequirement.PolicyName, policy =>
    {
        policy.RequireAuthenticatedUser();
        policy.AddRequirements(new PortalAdminRequirement());
    });
});

builder.Services.AddScoped<IAuthorizationHandler, PortalAdminAuthorizationHandler>();

var allowedOrigins = builder.Configuration
    .GetSection("Cors:AllowedOrigins")
    .Get<string[]>() ?? [];

builder.Services.AddCors(options =>
{
    options.AddPolicy("Portal", policy =>
    {
        if (allowedOrigins.Length == 0)
        {
            return;
        }

        policy.WithOrigins(allowedOrigins)
            .AllowAnyHeader()
            .AllowAnyMethod()
            .AllowCredentials();
    });
});

builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.AddPolicy("Feedback", context =>
        RateLimitPartition.GetFixedWindowLimiter(
            context.Connection.RemoteIpAddress?.ToString() ?? "desconhecido",
            _ => new FixedWindowRateLimiterOptions
            {
                PermitLimit = 10,
                Window = TimeSpan.FromMinutes(1),
                QueueLimit = 0,
                AutoReplenishment = true
            }));
});

var app = builder.Build();

app.UseExceptionHandler();
app.Use(async (context, next) =>
{
    context.Response.Headers["X-Content-Type-Options"] = "nosniff";
    await next();
});
app.UseDefaultFiles();
app.UseStaticFiles();
if (!app.Environment.IsDevelopment())
{
    app.UseHsts();
    app.UseHttpsRedirection();
}
app.UseCors("Portal");
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/api/saude", async (PublicoRepository repository, CancellationToken ct) =>
{
    var databaseOk = await repository.VerificarConexaoAsync(ct);
    return Results.Ok(new
    {
        status = databaseOk ? "OK" : "ERRO",
        banco = databaseOk ? "CONECTADO" : "INDISPONIVEL",
        instanteUtc = DateTimeOffset.UtcNow
    });
});

var publico = app.MapGroup("/api/publico");

publico.MapGet("/sistemas", async (PublicoRepository repository, CancellationToken ct) =>
    Results.Ok(await repository.ListarSistemasAsync(ct)));

publico.MapGet("/categorias", async (
    string? sistema,
    PublicoRepository repository,
    CancellationToken ct) =>
    Results.Ok(await repository.ListarCategoriasAsync(sistema, ct)));

publico.MapGet("/artigos", async (
    string? sistema,
    string? categoria,
    string? busca,
    bool? somenteDestaques,
    int? pagina,
    int? tamanhoPagina,
    PublicoRepository repository,
    CancellationToken ct) =>
{
    var paginaNormalizada = pagina is null or < 1 ? 1 : pagina.Value;
    var tamanhoNormalizado = tamanhoPagina is null or < 1 or > 100 ? 20 : tamanhoPagina.Value;

    var resultado = await repository.ListarArtigosAsync(
        sistema,
        categoria,
        busca,
        somenteDestaques ?? false,
        paginaNormalizada,
        tamanhoNormalizado,
        ct);

    return Results.Ok(resultado);
});

publico.MapGet("/artigos/{slug}", async (
    string slug,
    PublicoRepository repository,
    CancellationToken ct) =>
{
    if (string.IsNullOrWhiteSpace(slug) || slug.Length > 220)
    {
        return Results.BadRequest(new { mensagem = "Slug invalido." });
    }

    var artigo = await repository.ObterArtigoPorSlugAsync(slug, ct);
    return artigo is null ? Results.NotFound() : Results.Ok(artigo);
});

publico.MapGet("/midias/{midiaId:int}/conteudo", async (
    int midiaId,
    HttpContext context,
    PublicoRepository repository,
    CancellationToken ct) =>
{
    var midia = await repository.ObterConteudoMidiaAsync(midiaId, ct);
    if (midia is null)
    {
        return Results.NotFound();
    }

    context.Response.Headers.CacheControl = "public, max-age=86400";
    context.Response.Headers.ETag = $"\"{midia.VersaoLinha}\"";
    return Results.File(midia.Conteudo, midia.MimeType, enableRangeProcessing: false);
});

publico.MapGet("/artigos/{slug}/feedback", async (
    string slug,
    HttpContext context,
    PublicoRepository repository,
    CancellationToken ct) =>
{
    if (string.IsNullOrWhiteSpace(slug) || slug.Length > 220)
        return Results.BadRequest(new { mensagem = "Slug invalido." });

    context.Response.Headers.CacheControl = "private, no-store";
    if (!Guid.TryParseExact(context.Request.Cookies[FeedbackCookie], "N", out var navegador))
    {
        context.Response.Cookies.Append(FeedbackCookie, Guid.NewGuid().ToString("N"), new CookieOptions
        {
            HttpOnly = true,
            Secure = context.Request.IsHttps || !app.Environment.IsDevelopment(),
            SameSite = SameSiteMode.Lax,
            MaxAge = TimeSpan.FromDays(365),
            Path = "/api/publico/artigos"
        });
        return Results.Ok(new { resolvido = (bool?)null });
    }

    var resolvido = await repository.ConsultarFeedbackAsync(slug, SHA256.HashData(navegador.ToByteArray()), ct);
    return Results.Ok(new { resolvido });
});

publico.MapPost("/artigos/{slug}/feedback", async (
    string slug,
    FeedbackRequest request,
    HttpContext context,
    PublicoRepository repository,
    CancellationToken ct) =>
{
    if (string.IsNullOrWhiteSpace(slug) || slug.Length > 220)
    {
        return Results.BadRequest(new { mensagem = "Slug invalido." });
    }

    context.Response.Headers.CacheControl = "private, no-store";
    if (!Guid.TryParseExact(context.Request.Cookies[FeedbackCookie], "N", out var navegador))
        return Results.BadRequest(new { mensagem = "Permita os cookies deste site e recarregue a página para responder." });

    var dispositivo = NormalizarDispositivo(request.Dispositivo);
    if (request.Dispositivo is not null && dispositivo is null)
    {
        return Results.BadRequest(new
        {
            mensagem = "Dispositivo deve ser DESKTOP, MOBILE, TABLET ou OUTRO."
        });
    }

    var feedback = await repository.RegistrarFeedbackAsync(
        slug,
        request.Resolvido,
        SHA256.HashData(navegador.ToByteArray()),
        "PORTAL",
        dispositivo,
        ct);

    if (feedback is null) return Results.NotFound();
    var resultado = new { feedback.FeedbackId, feedback.Resolvido };
    return feedback.Criado
        ? Results.Created($"/api/publico/artigos/{Uri.EscapeDataString(slug)}/feedback", resultado)
        : Results.Ok(resultado);
})
.RequireRateLimiting("Feedback");

var admin = app.MapGroup("/api/admin")
    .RequireAuthorization(PortalAdminRequirement.PolicyName);

admin.MapGet("/sessao", async (
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var usuario = UsuarioAutenticado.FromClaims(context.User);
    await repository.RegistrarAcessoAsync(usuario.UsuarioAdminId, ct);

    return Results.Ok(new
    {
        autenticado = true,
        usuarioAdminId = usuario.UsuarioAdminId,
        nome = usuario.Nome,
        email = usuario.Email,
        loginInstitucional = usuario.LoginInstitucional,
        perfil = usuario.Perfil
    });
});

admin.MapGet("/artigos", async (
    string? status,
    int? sistemaId,
    int? categoriaId,
    string? busca,
    int? pagina,
    int? tamanhoPagina,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var paginaNormalizada = pagina is null or < 1 ? 1 : pagina.Value;
    var tamanhoNormalizado = tamanhoPagina is null or < 1 or > 100 ? 30 : tamanhoPagina.Value;

    var resultado = await repository.ListarArtigosAsync(
        status,
        sistemaId,
        categoriaId,
        busca,
        paginaNormalizada,
        tamanhoNormalizado,
        ct);

    return Results.Ok(resultado);
});

admin.MapGet("/resumo-editorial", async (AdminRepository repository, CancellationToken ct) =>
    Results.Ok(await repository.ObterResumoEditorialAsync(ct)));

admin.MapGet("/artigos/{artigoId:int}", async (
    int artigoId,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var artigo = await repository.ObterArtigoAsync(artigoId, ct);
    return artigo is null ? Results.NotFound() : Results.Ok(artigo);
});

admin.MapPost("/artigos", async (
    SalvarArtigoRequest request,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var erro = ValidarArtigo(request);
    if (erro is not null)
    {
        return Results.BadRequest(new { mensagem = erro });
    }

    var usuario = UsuarioAutenticado.FromClaims(context.User);
    var resultado = await repository.SalvarArtigoAsync(
        null,
        request,
        usuario.UsuarioAdminId,
        null,
        ct);

    return Results.Created($"/api/admin/artigos/{resultado.ArtigoId}", resultado);
});

admin.MapPut("/artigos/{artigoId:int}", async (
    int artigoId,
    SalvarArtigoRequest request,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var erro = ValidarArtigo(request);
    if (erro is not null)
    {
        return Results.BadRequest(new { mensagem = erro });
    }

    if (!TryConverterVersao(request.VersaoLinha, out var versaoLinha))
    {
        return Results.BadRequest(new { mensagem = "VersaoLinha invalida." });
    }

    var bloqueioEdicao = await ValidarEdicaoRascunhoAsync(
        artigoId, null, repository, ct);
    if (bloqueioEdicao is not null)
    {
        return bloqueioEdicao;
    }

    var usuario = UsuarioAutenticado.FromClaims(context.User);
    var resultado = await repository.SalvarArtigoAsync(
        artigoId,
        request,
        usuario.UsuarioAdminId,
        versaoLinha,
        ct);

    return Results.Ok(resultado);
});

admin.MapPut("/artigos/{artigoId:int}/conteudo", async (
    int artigoId,
    SalvarConteudoRequest request,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var erroConteudo = ValidarConteudo(request);
    if (erroConteudo is not null)
    {
        return Results.BadRequest(new { mensagem = erroConteudo });
    }

    if (!TryConverterVersao(request.VersaoLinha, out var versaoLinha))
    {
        return Results.BadRequest(new { mensagem = "VersaoLinha invalida." });
    }

    var bloqueioEdicao = await ValidarEdicaoRascunhoAsync(
        artigoId, null, repository, ct);
    if (bloqueioEdicao is not null)
    {
        return bloqueioEdicao;
    }

    var usuario = UsuarioAutenticado.FromClaims(context.User);
    var resultado = await repository.SalvarConteudoAsync(
        artigoId,
        request,
        usuario.UsuarioAdminId,
        versaoLinha,
        ct);

    return Results.Ok(resultado);
});

admin.MapPatch("/artigos/{artigoId:int}/status", async (
    int artigoId,
    AlterarStatusRequest request,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var status = request.Status?.Trim().ToUpperInvariant();
    if (status is not ("RASCUNHO" or "EM_REVISAO" or "PUBLICADO" or "ARQUIVADO"))
    {
        return Results.BadRequest(new { mensagem = "Status invalido." });
    }

    if (!TryConverterVersao(request.VersaoLinha, out var versaoLinha))
    {
        return Results.BadRequest(new { mensagem = "VersaoLinha invalida." });
    }

    var usuario = UsuarioAutenticado.FromClaims(context.User);
    var resultado = await repository.AlterarStatusAsync(
        artigoId,
        status,
        usuario.UsuarioAdminId,
        versaoLinha,
        ct);

    return Results.Ok(resultado);
});

admin.MapPost("/artigos/{artigoId:int}/midias", async (
    int artigoId,
    SalvarMidiaUrlRequest request,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var erro = ValidarMidia(request);
    if (erro is not null)
    {
        return Results.BadRequest(new { mensagem = erro });
    }

    var bloqueioEdicao = await ValidarEdicaoRascunhoAsync(
        artigoId, null, repository, ct);
    if (bloqueioEdicao is not null)
    {
        return bloqueioEdicao;
    }

    var usuario = UsuarioAutenticado.FromClaims(context.User);
    var resultado = await repository.SalvarMidiaUrlAsync(
        null,
        artigoId,
        request,
        usuario.UsuarioAdminId,
        null,
        ct);

    return Results.Created($"/api/admin/artigos/{artigoId}/midias/{resultado.MidiaId}", resultado);
});

admin.MapPost("/artigos/{artigoId:int}/imagens", async (
    int artigoId,
    HttpRequest request,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var bloqueioEdicao = await ValidarEdicaoRascunhoAsync(
        artigoId, null, repository, ct);
    if (bloqueioEdicao is not null)
    {
        return bloqueioEdicao;
    }

    if (!request.HasFormContentType)
    {
        return Results.BadRequest(new { mensagem = "Envie a imagem como formulario multipart/form-data." });
    }

    if (request.ContentLength is > MaxUploadRequestBytes)
    {
        return Results.Json(
            new { mensagem = "O envio ultrapassa o limite permitido de 5 MB para a imagem." },
            statusCode: StatusCodes.Status413PayloadTooLarge);
    }

    IFormCollection formulario;
    try
    {
        formulario = await request.ReadFormAsync(ct);
    }
    catch (InvalidDataException)
    {
        return Results.BadRequest(new { mensagem = "Nao foi possivel ler o arquivo enviado." });
    }

    var arquivo = formulario.Files.GetFile("arquivo");
    if (arquivo is null || arquivo.Length <= 0)
    {
        return Results.BadRequest(new { mensagem = "Selecione uma imagem para enviar." });
    }

    if (arquivo.Length > MaxImageBytes)
    {
        return Results.Json(
            new { mensagem = "A imagem deve possuir no maximo 5 MB." },
            statusCode: StatusCodes.Status413PayloadTooLarge);
    }

    var textoAlternativo = formulario["textoAlternativo"].ToString().Trim();
    var legenda = formulario["legenda"].ToString().Trim();
    if (string.IsNullOrWhiteSpace(textoAlternativo) || textoAlternativo.Length > 500)
    {
        return Results.BadRequest(new
        {
            mensagem = "Informe um texto alternativo com no maximo 500 caracteres."
        });
    }

    if (legenda.Length > 1000)
    {
        return Results.BadRequest(new { mensagem = "A legenda deve ter no maximo 1000 caracteres." });
    }

    if (!int.TryParse(formulario["ordem"].ToString(), out var ordem) || ordem <= 0)
    {
        return Results.BadRequest(new { mensagem = "A ordem da imagem deve ser maior que zero." });
    }

    await using var memoria = new MemoryStream((int)arquivo.Length);
    await arquivo.CopyToAsync(memoria, ct);
    var conteudo = memoria.ToArray();
    var mimeType = IdentificarTipoImagem(conteudo);
    if (mimeType is null)
    {
        return Results.BadRequest(new
        {
            mensagem = "Formato nao permitido. Utilize uma imagem JPG, PNG ou WebP valida."
        });
    }

    var nomeOriginal = Path.GetFileName(arquivo.FileName.Trim());
    if (string.IsNullOrWhiteSpace(nomeOriginal))
    {
        nomeOriginal = "imagem" + ExtensaoImagem(mimeType);
    }
    if (nomeOriginal.Length > 260)
    {
        nomeOriginal = nomeOriginal[..260];
    }

    var usuario = UsuarioAutenticado.FromClaims(context.User);
    var resultado = await repository.SalvarImagemBancoAsync(
        artigoId,
        nomeOriginal,
        mimeType,
        conteudo,
        textoAlternativo,
        string.IsNullOrWhiteSpace(legenda) ? null : legenda,
        ordem,
        usuario.UsuarioAdminId,
        ct);

    return Results.Created(
        $"/api/admin/midias/{resultado.MidiaId}/conteudo",
        resultado);
});

admin.MapGet("/midias/{midiaId:int}/conteudo", async (
    int midiaId,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var midia = await repository.ObterConteudoMidiaAsync(midiaId, ct);
    if (midia is null)
    {
        return Results.NotFound();
    }

    context.Response.Headers.CacheControl = "private, no-store";
    return Results.File(midia.Conteudo, midia.MimeType, enableRangeProcessing: false);
});

admin.MapPut("/artigos/{artigoId:int}/midias/{midiaId:int}", async (
    int artigoId,
    int midiaId,
    SalvarMidiaUrlRequest request,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    var erro = ValidarMidia(request);
    if (erro is not null)
    {
        return Results.BadRequest(new { mensagem = erro });
    }

    if (!TryConverterVersao(request.VersaoLinha, out var versaoLinha))
    {
        return Results.BadRequest(new { mensagem = "VersaoLinha invalida." });
    }

    var bloqueioEdicao = await ValidarEdicaoRascunhoAsync(
        artigoId, null, repository, ct);
    if (bloqueioEdicao is not null)
    {
        return bloqueioEdicao;
    }

    var usuario = UsuarioAutenticado.FromClaims(context.User);
    var resultado = await repository.SalvarMidiaUrlAsync(
        midiaId,
        artigoId,
        request,
        usuario.UsuarioAdminId,
        versaoLinha,
        ct);

    return Results.Ok(resultado);
});

admin.MapPost("/midias/{midiaId:int}/desativar", async (
    int midiaId,
    DesativarMidiaRequest request,
    HttpContext context,
    AdminRepository repository,
    CancellationToken ct) =>
{
    if (!TryConverterVersao(request.VersaoLinha, out var versaoLinha))
    {
        return Results.BadRequest(new { mensagem = "VersaoLinha invalida." });
    }

    var bloqueioEdicao = await ValidarEdicaoRascunhoAsync(
        null, midiaId, repository, ct);
    if (bloqueioEdicao is not null)
    {
        return bloqueioEdicao;
    }

    var usuario = UsuarioAutenticado.FromClaims(context.User);
    await repository.DesativarMidiaAsync(
        midiaId,
        usuario.UsuarioAdminId,
        versaoLinha,
        ct);

    return Results.NoContent();
});

// CENTRAL_AJUDA_SPA_FALLBACK
app.MapFallback(async context =>
{
    if (context.Request.Path.StartsWithSegments("/api"))
    {
        context.Response.StatusCode = StatusCodes.Status404NotFound;
        return;
    }

    var webRoot = app.Environment.WebRootPath
        ?? Path.Combine(app.Environment.ContentRootPath, "wwwroot");
    var indexPath = Path.Combine(webRoot, "index.html");

    if (!File.Exists(indexPath))
    {
        context.Response.StatusCode = StatusCodes.Status404NotFound;
        await context.Response.WriteAsync(
            "Frontend ainda nao foi compilado para a pasta wwwroot.");
        return;
    }

    context.Response.ContentType = "text/html; charset=utf-8";
    await context.Response.SendFileAsync(indexPath);
});

app.Run();

static async Task<IResult?> ValidarEdicaoRascunhoAsync(
    int? artigoId,
    int? midiaId,
    AdminRepository repository,
    CancellationToken ct)
{
    var estado = await repository.ObterEstadoEdicaoAsync(artigoId, midiaId, ct);
    if (estado is null)
    {
        return Results.NotFound(new { mensagem = "Artigo ou midia nao encontrado." });
    }

    if (!string.Equals(estado.Status, "RASCUNHO", StringComparison.OrdinalIgnoreCase))
    {
        return Results.Conflict(new
        {
            mensagem = "Somente artigos em RASCUNHO podem ser editados. Devolva o artigo para rascunho antes de alterar o conteudo."
        });
    }

    return null;
}

static string? NormalizarDispositivo(string? dispositivo)
{
    if (string.IsNullOrWhiteSpace(dispositivo))
    {
        return null;
    }

    var valor = dispositivo.Trim().ToUpperInvariant();
    return valor is "DESKTOP" or "MOBILE" or "TABLET" or "OUTRO" ? valor : null;
}

static bool TryConverterVersao(string? valor, out byte[] versao)
{
    versao = [];
    if (string.IsNullOrWhiteSpace(valor))
    {
        return false;
    }

    try
    {
        versao = Convert.FromBase64String(valor);
        return versao.Length == 8;
    }
    catch (FormatException)
    {
        return false;
    }
}

static string? ValidarArtigo(SalvarArtigoRequest request)
{
    if (request.SistemaId <= 0 || request.CategoriaId <= 0)
        return "Sistema e categoria sao obrigatorios.";
    if (string.IsNullOrWhiteSpace(request.Titulo) || request.Titulo.Length > 220)
        return "Titulo obrigatorio com no maximo 220 caracteres.";
    if (string.IsNullOrWhiteSpace(request.Slug) || request.Slug.Length > 220)
        return "Slug obrigatorio com no maximo 220 caracteres.";
    if (!System.Text.RegularExpressions.Regex.IsMatch(request.Slug, "^[a-z0-9]+(?:-[a-z0-9]+)*$"))
        return "O slug deve conter somente letras minusculas, numeros e hifens.";
    if (string.IsNullOrWhiteSpace(request.Resumo) || request.Resumo.Length > 1000)
        return "Resumo obrigatorio com no maximo 1000 caracteres.";
    if (request.OrdemExibicao < 0)
        return "Ordem de exibicao invalida.";
    if (request.SeoTitulo is { Length: > 70 } || request.SeoDescricao is { Length: > 170 })
        return "Os limites de SEO foram ultrapassados.";
    return null;
}

static string? ValidarMidia(SalvarMidiaUrlRequest request)
{
    var tipo = request.Tipo?.Trim().ToUpperInvariant();
    if (tipo is not ("IMAGEM" or "VIDEO" or "ARQUIVO"))
        return "Tipo de midia invalido.";
    if (!Uri.TryCreate(request.Url, UriKind.Absolute, out var uri) || uri.Scheme != Uri.UriSchemeHttps)
        return "A URL da midia deve ser HTTPS.";
    if (request.Ordem <= 0 || request.DuracaoSegundos is < 0)
        return "Ordem ou duracao invalida.";
    return null;
}

static string? ValidarConteudo(SalvarConteudoRequest request)
{
    if (request.Secoes is null || request.Passos is null || request.Links is null)
        return "As colecoes de secoes, passos e links sao obrigatorias.";
    if (request.Secoes.Count > 30 || request.Passos.Count > 100 || request.Links.Count > 100)
        return "O artigo ultrapassou o limite de secoes, passos ou links.";
    if (request.Passos.Count == 0)
        return "Informe pelo menos um passo.";
    if (request.Secoes.Any(item =>
            item.Ordem <= 0 ||
            string.IsNullOrWhiteSpace(item.Conteudo) ||
            item.Conteudo.Length > 4000 ||
            item.Titulo is { Length: > 200 }))
        return "Uma ou mais secoes possuem dados invalidos.";
    if (request.Passos.Any(item =>
            item.Ordem <= 0 ||
            string.IsNullOrWhiteSpace(item.Titulo) ||
            item.Titulo.Length > 200 ||
            string.IsNullOrWhiteSpace(item.Instrucao) ||
            item.Instrucao.Length > 4000 ||
            item.Aviso is { Length: > 1000 }))
        return "Um ou mais passos possuem dados invalidos.";
    if (request.Links.Any(item =>
            item.Ordem <= 0 ||
            string.IsNullOrWhiteSpace(item.Titulo) ||
            item.Titulo.Length > 200 ||
            item.Url.Length > 2048 ||
            !Uri.TryCreate(item.Url, UriKind.Absolute, out var uri) ||
            uri.Scheme != Uri.UriSchemeHttps))
        return "Um ou mais links possuem dados invalidos ou nao utilizam HTTPS.";
    if (request.Secoes.GroupBy(item => item.Ordem).Any(group => group.Count() > 1) ||
        request.Passos.GroupBy(item => item.Ordem).Any(group => group.Count() > 1) ||
        request.Links.GroupBy(item => item.Ordem).Any(group => group.Count() > 1))
        return "As ordens de secoes, passos e links nao podem ser repetidas.";
    return null;
}

static string? IdentificarTipoImagem(ReadOnlySpan<byte> conteudo)
{
    if (conteudo.Length >= 8 &&
        conteudo[0] == 0x89 && conteudo[1] == 0x50 &&
        conteudo[2] == 0x4E && conteudo[3] == 0x47 &&
        conteudo[4] == 0x0D && conteudo[5] == 0x0A &&
        conteudo[6] == 0x1A && conteudo[7] == 0x0A)
    {
        return "image/png";
    }

    if (conteudo.Length >= 3 &&
        conteudo[0] == 0xFF && conteudo[1] == 0xD8 && conteudo[2] == 0xFF)
    {
        return "image/jpeg";
    }

    if (conteudo.Length >= 12 &&
        conteudo[0] == 0x52 && conteudo[1] == 0x49 &&
        conteudo[2] == 0x46 && conteudo[3] == 0x46 &&
        conteudo[8] == 0x57 && conteudo[9] == 0x45 &&
        conteudo[10] == 0x42 && conteudo[11] == 0x50)
    {
        return "image/webp";
    }

    return null;
}

static string ExtensaoImagem(string mimeType) => mimeType switch
{
    "image/png" => ".png",
    "image/jpeg" => ".jpg",
    "image/webp" => ".webp",
    _ => string.Empty
};
