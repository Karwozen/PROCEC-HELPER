/* Teste funcional de escrita autorizada, SQL Server 2014/compatibilidade 120.
   Executar inteiro, sem outras edicoes simultaneas. Nao e somente leitura.
   Inclui midia, auditoria e historico dentro de transacao externa e desfaz
   os registros com ROLLBACK. Identity/rowversion internos podem avancar;
   nao reseedar nem tentar restaurar esses contadores. Nao acessa a URL.
   Nao comprova upload de imagem ou transicao de status concorrente. */
USE [Suporte];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'Suporte' OR @@TRANCOUNT <> 0
    THROW 50000, N'Use Suporte e uma sessao sem transacao aberta.', 1;

DECLARE @VersaoArtigo VARBINARY(8), @Total INT;
DECLARE @Midias BIGINT, @Auditoria BIGINT, @Historico BIGINT;
DECLARE @UrlTeste NVARCHAR(2048) = N'https://example.invalid/teste-rascunho-rollback.png';
BEGIN TRY
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM portal.UsuariosAdmin
                   WHERE UsuarioAdminId = 1 AND Ativo = 1 AND Perfil = 'ADMINISTRADOR')
        THROW 50000, N'Administrador esperado nao encontrado.', 1;
    SELECT @VersaoArtigo = VersaoLinha
    FROM portal.Artigos WITH (UPDLOCK, HOLDLOCK)
    WHERE ArtigoId = 27 AND Status = 'RASCUNHO';
    IF @VersaoArtigo IS NULL
        THROW 50000, N'O artigo 27 deve estar em RASCUNHO.', 1;
    IF EXISTS (SELECT 1 FROM portal.Midias WHERE ArtigoId = 27 AND Url = @UrlTeste)
        THROW 50000, N'URL de teste ja existente. Interrompa e confira.', 1;

    SELECT @Total = COUNT(*) FROM portal.Artigos;
    SELECT @Midias = COUNT_BIG(*) FROM portal.Midias;
    SELECT @Auditoria = COUNT_BIG(*) FROM portal.Auditoria;
    SELECT @Historico = COUNT_BIG(*) FROM portal.ArtigoVersoes;

    EXEC portal.sp_Admin_SalvarMidiaUrl
        @ArtigoId = 27, @Tipo = 'IMAGEM', @Url = @UrlTeste,
        @TextoAlternativo = N'Teste temporario com rollback',
        @Ordem = 1, @UsuarioAdminId = 1;

    IF @@TRANCOUNT <> 1 OR XACT_STATE() <> 1
        THROW 50000, N'Transacao externa nao esta no estado esperado.', 1;
    IF NOT EXISTS (SELECT 1 FROM portal.Midias
                   WHERE ArtigoId = 27 AND Url = @UrlTeste AND Origem = 'URL' AND Ativa = 1)
       OR (SELECT COUNT_BIG(*) FROM portal.Midias) <> @Midias + 1
       OR (SELECT COUNT_BIG(*) FROM portal.Auditoria) <> @Auditoria + 1
       OR (SELECT COUNT_BIG(*) FROM portal.ArtigoVersoes) <> @Historico + 1
        THROW 50000, N'TESTE REPROVADO: inclusao, auditoria ou historico inesperados.', 1;

    ROLLBACK TRANSACTION;

    IF EXISTS (SELECT 1 FROM portal.Midias WHERE ArtigoId = 27 AND Url = @UrlTeste)
       OR NOT EXISTS (SELECT 1 FROM portal.Artigos WHERE ArtigoId = 27
                       AND Status = 'RASCUNHO' AND VersaoLinha = @VersaoArtigo)
       OR (SELECT COUNT(*) FROM portal.Artigos) <> @Total
       OR (SELECT COUNT_BIG(*) FROM portal.Midias) <> @Midias
       OR (SELECT COUNT_BIG(*) FROM portal.Auditoria) <> @Auditoria
       OR (SELECT COUNT_BIG(*) FROM portal.ArtigoVersoes) <> @Historico
        THROW 50000, N'TESTE REPROVADO: confira rollback ou atividade concorrente.', 1;

    SELECT Status, COUNT(*) AS Quantidade FROM portal.Artigos GROUP BY Status ORDER BY Status;
    SELECT N'INCLUSAO URL EM RASCUNHO APROVADA E DESFEITA' AS ResultadoFinal,
           @Total AS ArtigosPreservados, @@TRANCOUNT AS TransacoesAbertas;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
