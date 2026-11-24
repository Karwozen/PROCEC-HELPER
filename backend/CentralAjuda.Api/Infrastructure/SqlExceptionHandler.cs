using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace CentralAjuda.Api.Infrastructure;

public sealed class SqlExceptionHandler(
    ILogger<SqlExceptionHandler> logger,
    IProblemDetailsService problemDetailsService) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(
        HttpContext httpContext,
        Exception exception,
        CancellationToken cancellationToken)
    {
        if (exception is not SqlException sqlException)
        {
            return false;
        }

        logger.LogError(sqlException, "Falha ao acessar o banco Suporte.");

        var conflitoDeEdicao = sqlException.Number == 50001 &&
            (sqlException.Message.Contains("alterado por outra pessoa", StringComparison.OrdinalIgnoreCase) ||
             sqlException.Message.Contains("Recarregue", StringComparison.OrdinalIgnoreCase));

        var bloqueioEditorial = sqlException.Number == 50002;
        var status = conflitoDeEdicao || bloqueioEditorial
            ? StatusCodes.Status409Conflict
            : sqlException.Number == 50001
                ? StatusCodes.Status400BadRequest
                : StatusCodes.Status503ServiceUnavailable;

        httpContext.Response.StatusCode = status;

        return await problemDetailsService.TryWriteAsync(new ProblemDetailsContext
        {
            HttpContext = httpContext,
            ProblemDetails = new ProblemDetails
            {
                Status = status,
                Title = status switch
                {
                    StatusCodes.Status409Conflict => bloqueioEditorial
                        ? "O artigo precisa estar em rascunho para editar midias."
                        : "O artigo foi atualizado em outra tela.",
                    StatusCodes.Status400BadRequest => "A solicitacao nao pode ser processada.",
                    _ => "O banco de dados esta temporariamente indisponivel."
                },
                Detail = status == StatusCodes.Status400BadRequest || status == StatusCodes.Status409Conflict
                    ? sqlException.Message
                    : null
            },
            Exception = exception
        });
    }
}
