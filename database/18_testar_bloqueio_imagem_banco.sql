/* Teste funcional, nao migracao. SQL Server 2014/compatibilidade 120.
   Executar inteiro, em sessao sem transacao aberta e sem outras edicoes.
   Chama procedure de escrita: espera recusa 50002 antes de qualquer INSERT.
   Transacao externa sempre desfeita; nao ha COMMIT neste arquivo.
   Rollback nao restaura contadores internos de identity/rowversion caso haja
   escrita inesperada. Nao executar em paralelo com usuarios editando.
   Este teste nao demonstra concorrencia nem testa as outras procedures. */
USE [Suporte];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'Suporte'
    THROW 50000, N'Banco incorreto.', 1;
IF @@TRANCOUNT <> 0
    THROW 50000, N'Existe transacao aberta. Use uma Nova Consulta sem transacao.', 1;

DECLARE @VersaoMidia VARBINARY(8), @VersaoArtigo VARBINARY(8);
DECLARE @Erro INT = NULL, @Mensagem NVARCHAR(4000);
DECLARE @Total INT, @Auditorias BIGINT, @Versoes BIGINT, @Midias BIGINT;
-- PNG minimo de teste; nenhum arquivo externo e lido.
DECLARE @ImagemTeste VARBINARY(MAX) = 0x89504E470D0A1A0A0000000D4948445200000001000000010804000000B51C0C020000000B4944415478DA6364F80F00010501012718E3660000000049454E44AE426082;
DECLARE @BytesImagem BIGINT = DATALENGTH(@ImagemTeste);

BEGIN TRY
    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM portal.UsuariosAdmin
                   WHERE UsuarioAdminId = 1 AND Ativo = 1 AND Perfil = 'ADMINISTRADOR')
        THROW 50000, N'Administrador esperado nao encontrado.', 1;

    SELECT @VersaoArtigo = VersaoLinha
    FROM portal.Artigos WITH (UPDLOCK, HOLDLOCK)
    WHERE ArtigoId = 28 AND Status = 'PUBLICADO';
    IF @VersaoArtigo IS NULL
        THROW 50000, N'O artigo 28 deve continuar PUBLICADO.', 1;

    SELECT @VersaoMidia = VersaoLinha
    FROM portal.Midias WITH (UPDLOCK, HOLDLOCK)
    WHERE MidiaId = 1 AND ArtigoId = 28 AND Ativa = 0;
    IF @VersaoMidia IS NULL
        THROW 50000, N'A midia 1 deve pertencer ao artigo 28 e estar inativa.', 1;

    SELECT @Total = COUNT(*) FROM portal.Artigos;
    SELECT @Auditorias = COUNT_BIG(*) FROM portal.Auditoria;
    SELECT @Versoes = COUNT_BIG(*) FROM portal.ArtigoVersoes;
    SELECT @Midias = COUNT_BIG(*) FROM portal.Midias;

    BEGIN TRY
        EXEC portal.sp_Admin_SalvarImagemBanco
            @ArtigoId = 28,
            @NomeOriginal = N'teste-bloqueio.png',
            @MimeType = N'image/png',
            @Conteudo = @ImagemTeste,
            @TamanhoBytes = @BytesImagem,
            @TextoAlternativo = N'Teste de bloqueio editorial',
            @Ordem = 1,
            @UsuarioAdminId = 1;
    END TRY
    BEGIN CATCH
        SELECT @Erro = ERROR_NUMBER(), @Mensagem = ERROR_MESSAGE();
    END CATCH;

    -- A procedure pode ja ter desfeito toda a transacao ao recusar a escrita.
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

    IF @Erro IS NULL OR @Erro <> 50002
        THROW 50000, N'TESTE REPROVADO: era esperada a recusa editorial 50002.', 1;

    IF NOT EXISTS (SELECT 1 FROM portal.Artigos WHERE ArtigoId = 28
                   AND Status = 'PUBLICADO' AND VersaoLinha = @VersaoArtigo)
       OR NOT EXISTS (SELECT 1 FROM portal.Midias WHERE MidiaId = 1
                       AND ArtigoId = 28 AND Ativa = 0 AND VersaoLinha = @VersaoMidia)
       OR (SELECT COUNT(*) FROM portal.Artigos) <> @Total
       OR (SELECT COUNT_BIG(*) FROM portal.Auditoria) <> @Auditorias
       OR (SELECT COUNT_BIG(*) FROM portal.ArtigoVersoes) <> @Versoes
       OR (SELECT COUNT_BIG(*) FROM portal.Midias) <> @Midias
        THROW 50000, N'TESTE REPROVADO: estado ou contadores diferem. Confira atividade concorrente.', 1;

    SELECT @Erro AS ErroEsperado, @Mensagem AS MensagemDoBloqueio;
    SELECT Status, COUNT(*) AS Quantidade FROM portal.Artigos GROUP BY Status ORDER BY Status;
    SELECT N'BLOQUEIO DE INCLUSAO DE IMAGEM APROVADO' AS ResultadoFinal,
           @Total AS ArtigosPreservados, @@TRANCOUNT AS TransacoesAbertas;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
