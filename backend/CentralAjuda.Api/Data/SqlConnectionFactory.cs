using Microsoft.Data.SqlClient;

namespace CentralAjuda.Api.Data;

public sealed class SqlConnectionFactory(IConfiguration configuration)
{
    private readonly string _connectionString =
        configuration.GetConnectionString("Suporte")
        ?? throw new InvalidOperationException(
            "A connection string 'Suporte' nao foi configurada. Use dotnet user-secrets no ambiente local.");

    public async Task<SqlConnection> AbrirAsync(CancellationToken cancellationToken)
    {
        var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync(cancellationToken);
        return connection;
    }
}
