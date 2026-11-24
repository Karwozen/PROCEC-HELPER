/* Sessao B: execute durante a espera do arquivo 19, em outra conexao.
   SQL Server 2014. Chama procedure de escrita, protegida por rollback.
   Espera timeout 1222 no bloqueio do artigo. Nao testa mudanca de status.
   Nao executar junto com outras edicoes do portal. */
USE [Suporte];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'Suporte' OR @@TRANCOUNT <> 0
    THROW 50000, N'Use Suporte e uma sessao sem transacao aberta.', 1;
DECLARE @Versao VARBINARY(8), @Erro INT = NULL, @Mensagem NVARCHAR(4000);
DECLARE @ProcedureErro NVARCHAR(128);
-- SET LOCK_TIMEOUT exige valor literal. Somente executar com o padrao -1,
-- para restaura-lo explicitamente ao terminar, sem mudar outra configuracao.
IF @@LOCK_TIMEOUT <> -1
    THROW 50000, N'Use uma nova conexao com LOCK_TIMEOUT padrao (-1).', 1;
SELECT @Versao = VersaoLinha FROM portal.Midias
WHERE MidiaId = 1 AND ArtigoId = 28 AND Ativa = 0;
IF @Versao IS NULL
    THROW 50000, N'Midia esperada nao encontrada.', 1;
IF NOT EXISTS (SELECT 1 FROM portal.UsuariosAdmin
               WHERE UsuarioAdminId = 1 AND Ativo = 1 AND Perfil = 'ADMINISTRADOR')
    THROW 50000, N'Administrador esperado nao encontrado.', 1;
BEGIN TRY
    SET LOCK_TIMEOUT 3000;
    BEGIN TRANSACTION;
    BEGIN TRY
        EXEC portal.sp_Admin_DesativarMidia
            @MidiaId = 1, @UsuarioAdminId = 1, @VersaoLinha = @Versao;
    END TRY
    BEGIN CATCH
        SELECT @Erro = ERROR_NUMBER(), @Mensagem = ERROR_MESSAGE(),
               @ProcedureErro = ERROR_PROCEDURE();
    END CATCH;
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SET LOCK_TIMEOUT -1;
    IF @Erro IS NULL OR @Erro <> 1222
        THROW 50000, N'TESTE NAO CONFIRMADO: esperado timeout 1222. Confira se a sessao A estava bloqueando.', 1;
    IF @ProcedureErro IS NULL OR @ProcedureErro NOT LIKE N'%sp_Admin_DesativarMidia'
        THROW 50000, N'TESTE NAO CONFIRMADO: timeout fora da procedure esperada.', 1;
    SELECT N'ESPERA PELO BLOQUEIO CONFIRMADA' AS ResultadoFinal,
           @Erro AS ErroEsperado, @Mensagem AS Mensagem, @ProcedureErro AS ProcedureErro,
           @@SPID AS SessaoB, @@TRANCOUNT AS TransacoesAbertas;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SET LOCK_TIMEOUT -1;
    THROW;
END CATCH;
GO
