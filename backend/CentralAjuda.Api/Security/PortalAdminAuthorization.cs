using System.Security.Claims;
using CentralAjuda.Api.Data;
using Microsoft.AspNetCore.Authorization;

namespace CentralAjuda.Api.Security;

public sealed class PortalAdminRequirement : IAuthorizationRequirement
{
    public const string PolicyName = "PortalAdmin";
}

public sealed class PortalAdminAuthorizationHandler(
    AdminRepository repository,
    IHttpContextAccessor httpContextAccessor,
    ILogger<PortalAdminAuthorizationHandler> logger)
    : AuthorizationHandler<PortalAdminRequirement>
{
    protected override async Task HandleRequirementAsync(
        AuthorizationHandlerContext context,
        PortalAdminRequirement requirement)
    {
        var login = context.User.Identity?.Name;
        if (context.User.Identity?.IsAuthenticated != true || string.IsNullOrWhiteSpace(login))
        {
            return;
        }

        var cancellationToken = httpContextAccessor.HttpContext?.RequestAborted
            ?? CancellationToken.None;

        var usuario = await repository.ObterUsuarioPorLoginAsync(login, cancellationToken);
        if (usuario is null || !usuario.Ativo || usuario.TipoAutenticacao != "WINDOWS")
        {
            logger.LogWarning(
                "Acesso administrativo recusado para o login Windows {Login}.",
                login);
            return;
        }

        if (context.User.Identity is ClaimsIdentity identity)
        {
            AdicionarSeAusente(identity, PortalClaimTypes.UsuarioAdminId, usuario.UsuarioAdminId.ToString());
            AdicionarSeAusente(identity, PortalClaimTypes.Nome, usuario.Nome);
            AdicionarSeAusente(identity, PortalClaimTypes.Email, usuario.Email);
            AdicionarSeAusente(identity, PortalClaimTypes.LoginInstitucional, usuario.LoginInstitucional);
            AdicionarSeAusente(identity, PortalClaimTypes.Perfil, usuario.Perfil);
        }

        context.Succeed(requirement);
    }

    private static void AdicionarSeAusente(ClaimsIdentity identity, string type, string? value)
    {
        if (!string.IsNullOrWhiteSpace(value) && !identity.HasClaim(claim => claim.Type == type))
        {
            identity.AddClaim(new Claim(type, value));
        }
    }
}

public static class PortalClaimTypes
{
    public const string UsuarioAdminId = "portal:usuario-admin-id";
    public const string Nome = "portal:nome";
    public const string Email = "portal:email";
    public const string LoginInstitucional = "portal:login-institucional";
    public const string Perfil = "portal:perfil";
}

public sealed record UsuarioAutenticado(
    int UsuarioAdminId,
    string Nome,
    string? Email,
    string LoginInstitucional,
    string Perfil)
{
    public static UsuarioAutenticado FromClaims(ClaimsPrincipal principal)
    {
        var idTexto = principal.FindFirstValue(PortalClaimTypes.UsuarioAdminId);
        if (!int.TryParse(idTexto, out var id))
        {
            throw new InvalidOperationException("O identificador do administrador nao foi localizado.");
        }

        return new UsuarioAutenticado(
            id,
            principal.FindFirstValue(PortalClaimTypes.Nome) ?? principal.Identity?.Name ?? "Administrador",
            principal.FindFirstValue(PortalClaimTypes.Email),
            principal.FindFirstValue(PortalClaimTypes.LoginInstitucional) ?? principal.Identity?.Name ?? string.Empty,
            principal.FindFirstValue(PortalClaimTypes.Perfil) ?? "EDITOR");
    }
}
