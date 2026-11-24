/* Sessao A: bloqueio temporario sem UPDATE. SQL Server 2014.
   Abra o arquivo 20 em OUTRA conexao antes de executar este arquivo.
   Execute o 20 durante os 20 segundos de espera deste arquivo.
   Execute inteiro; nao interrompa nem selecione trechos. */
USE [Suporte];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'Suporte' OR @@TRANCOUNT <> 0
    THROW 50000, N'Use Suporte e uma sessao sem transacao aberta.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @ArtigoId INT;
    SELECT @ArtigoId = ArtigoId
    FROM portal.Artigos WITH (UPDLOCK, HOLDLOCK)
    WHERE ArtigoId = 28 AND Status = 'PUBLICADO';
    IF @ArtigoId IS NULL
        THROW 50000, N'O artigo 28 deve continuar publicado.', 1;
    RAISERROR(N'BLOQUEIO ATIVO: execute agora o arquivo 20 na outra consulta.', 10, 1) WITH NOWAIT;
    WAITFOR DELAY '00:00:20';
    ROLLBACK TRANSACTION;
    SELECT N'BLOQUEIO LIBERADO' AS ResultadoFinal,
           @@SPID AS SessaoA, @@TRANCOUNT AS TransacoesAbertas;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
