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

        var status = sqlException.Number == 50001
            ? StatusCodes.Status400BadRequest
            : StatusCodes.Status503ServiceUnavailable;

        httpContext.Response.StatusCode = status;

        return await problemDetailsService.TryWriteAsync(new ProblemDetailsContext
        {
            HttpContext = httpContext,
            ProblemDetails = new ProblemDetails
            {
                Status = status,
                Title = status == 400
                    ? "A solicitacao nao pode ser processada."
                    : "O banco de dados esta temporariamente indisponivel.",
                Detail = status == 400 ? sqlException.Message : null
            },
            Exception = exception
        });
    }
}
