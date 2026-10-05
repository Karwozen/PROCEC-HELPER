/*
===============================================================================
 CENTRAL DE AJUDA COPI - VALIDACAO DAS PROCEDURES DA API
 Banco de destino : Suporte
 Compatibilidade  : Microsoft SQL Server 2014

 Este arquivo somente consulta metadados e dados. Nao altera registros.
===============================================================================
*/

USE [Suporte];
GO

SET NOCOUNT ON;
GO

DECLARE @ProceduresEsperadas TABLE
(
    Nome SYSNAME NOT NULL PRIMARY KEY,
    Grupo VARCHAR(20) NOT NULL
);

INSERT INTO @ProceduresEsperadas (Nome, Grupo)
VALUES
    (N'sp_Interno_RegistrarVersaoArtigo', 'INTERNO'),
    (N'sp_Publico_ListarSistemas', 'PUBLICO'),
    (N'sp_Publico_ListarCategorias', 'PUBLICO'),
    (N'sp_Publico_ListarArtigos', 'PUBLICO'),
    (N'sp_Publico_ObterArtigoPorSlug', 'PUBLICO'),
    (N'sp_Publico_RegistrarFeedback', 'PUBLICO'),
    (N'sp_Admin_ListarArtigos', 'ADMIN'),
    (N'sp_Admin_ObterArtigo', 'ADMIN'),
    (N'sp_Admin_SalvarArtigo', 'ADMIN'),
    (N'sp_Admin_SalvarConteudoArtigo', 'ADMIN'),
    (N'sp_Admin_AlterarStatusArtigo', 'ADMIN'),
    (N'sp_Admin_SalvarMidiaUrl', 'ADMIN'),
    (N'sp_Admin_DesativarMidia', 'ADMIN'),
    (N'sp_Autenticacao_ObterUsuarioPorLogin', 'AUTENTICACAO'),
    (N'sp_Autenticacao_RegistrarAcesso', 'AUTENTICACAO');

DECLARE @Problemas TABLE
(
    Item NVARCHAR(200) NOT NULL,
    Esperado INT NOT NULL,
    Encontrado INT NOT NULL
);

DECLARE @ProceduresEncontradas INT;
DECLARE @ProceduresExecuteAsOwner INT;
DECLARE @RolesEncontradas INT;
DECLARE @PermissoesPublicas INT;
DECLARE @PermissoesAdministrativas INT;
DECLARE @VersaoBanco INT;
DECLARE @Artigos INT;
DECLARE @Rascunhos INT;

SELECT @ProceduresEncontradas = COUNT(*)
FROM @ProceduresEsperadas AS e
INNER JOIN sys.procedures AS p ON p.name = e.Nome
INNER JOIN sys.schemas AS s ON s.schema_id = p.schema_id
WHERE s.name = N'portal';

SELECT @ProceduresExecuteAsOwner = COUNT(*)
FROM @ProceduresEsperadas AS e
INNER JOIN sys.procedures AS p ON p.name = e.Nome
INNER JOIN sys.schemas AS s ON s.schema_id = p.schema_id
INNER JOIN sys.sql_modules AS m ON m.object_id = p.object_id
WHERE s.name = N'portal'
  AND m.execute_as_principal_id = -2;

SELECT @RolesEncontradas = COUNT(*)
FROM sys.database_principals
WHERE type = 'R'
  AND name IN (N'portal_publico_execucao', N'portal_admin_execucao');

SELECT @PermissoesPublicas = COUNT(*)
FROM sys.database_permissions AS pe
INNER JOIN sys.database_principals AS pr
    ON pr.principal_id = pe.grantee_principal_id
INNER JOIN sys.objects AS o
    ON o.object_id = pe.major_id
INNER JOIN sys.schemas AS s
    ON s.schema_id = o.schema_id
WHERE pr.name = N'portal_publico_execucao'
  AND pe.permission_name = N'EXECUTE'
  AND pe.state IN ('G', 'W')
  AND s.name = N'portal'
  AND o.name IN
  (
      N'sp_Publico_ListarSistemas',
      N'sp_Publico_ListarCategorias',
      N'sp_Publico_ListarArtigos',
      N'sp_Publico_ObterArtigoPorSlug',
      N'sp_Publico_RegistrarFeedback'
  );

SELECT @PermissoesAdministrativas = COUNT(*)
FROM sys.database_permissions AS pe
INNER JOIN sys.database_principals AS pr
    ON pr.principal_id = pe.grantee_principal_id
INNER JOIN sys.objects AS o
    ON o.object_id = pe.major_id
INNER JOIN sys.schemas AS s
    ON s.schema_id = o.schema_id
WHERE pr.name = N'portal_admin_execucao'
  AND pe.permission_name = N'EXECUTE'
  AND pe.state IN ('G', 'W')
  AND s.name = N'portal'
  AND o.name IN
  (
      N'sp_Publico_ListarSistemas',
      N'sp_Publico_ListarCategorias',
      N'sp_Publico_ListarArtigos',
      N'sp_Publico_ObterArtigoPorSlug',
      N'sp_Publico_RegistrarFeedback',
      N'sp_Admin_ListarArtigos',
      N'sp_Admin_ObterArtigo',
      N'sp_Admin_SalvarArtigo',
      N'sp_Admin_SalvarConteudoArtigo',
      N'sp_Admin_AlterarStatusArtigo',
      N'sp_Admin_SalvarMidiaUrl',
      N'sp_Admin_DesativarMidia',
      N'sp_Autenticacao_ObterUsuarioPorLogin',
      N'sp_Autenticacao_RegistrarAcesso'
  );

SELECT @VersaoBanco = COUNT(*)
FROM portal.VersoesBanco
WHERE NumeroVersao = 3;

SELECT @Artigos = COUNT(*) FROM portal.Artigos;
SELECT @Rascunhos = COUNT(*) FROM portal.Artigos WHERE Status = 'RASCUNHO';

IF @ProceduresEncontradas <> 15
    INSERT INTO @Problemas VALUES (N'Procedures esperadas', 15, @ProceduresEncontradas);

IF @ProceduresExecuteAsOwner <> 15
    INSERT INTO @Problemas VALUES (N'Procedures com EXECUTE AS OWNER', 15, @ProceduresExecuteAsOwner);

IF @RolesEncontradas <> 2
    INSERT INTO @Problemas VALUES (N'Funcoes de acesso', 2, @RolesEncontradas);

IF @PermissoesPublicas <> 5
    INSERT INTO @Problemas VALUES (N'Permissoes da funcao publica', 5, @PermissoesPublicas);

IF @PermissoesAdministrativas <> 14
    INSERT INTO @Problemas VALUES (N'Permissoes da funcao administrativa', 14, @PermissoesAdministrativas);

IF @VersaoBanco <> 1
    INSERT INTO @Problemas VALUES (N'Versao 3 registrada', 1, @VersaoBanco);

IF @Artigos <> 29
    INSERT INTO @Problemas VALUES (N'Artigos preservados', 29, @Artigos);

IF @Rascunhos <> 29
    INSERT INTO @Problemas VALUES (N'Rascunhos preservados', 29, @Rascunhos);

SELECT
    e.Grupo,
    e.Nome AS ProcedureEsperada,
    CASE WHEN p.object_id IS NULL THEN N'AUSENTE' ELSE N'OK' END AS Situacao,
    CASE WHEN m.execute_as_principal_id = -2 THEN N'OWNER' ELSE N'REVISAR' END AS ContextoExecucao
FROM @ProceduresEsperadas AS e
LEFT JOIN
(
    SELECT
        p.object_id,
        p.name
    FROM sys.procedures AS p
    INNER JOIN sys.schemas AS s
        ON s.schema_id = p.schema_id
    WHERE s.name = N'portal'
) AS p
    ON p.name = e.Nome
LEFT JOIN sys.sql_modules AS m ON m.object_id = p.object_id
ORDER BY e.Grupo, e.Nome;

SELECT
    N'Procedures' AS Item,
    15 AS Esperado,
    @ProceduresEncontradas AS Encontrado
UNION ALL
SELECT N'EXECUTE AS OWNER', 15, @ProceduresExecuteAsOwner
UNION ALL
SELECT N'Funcoes de acesso', 2, @RolesEncontradas
UNION ALL
SELECT N'Permissoes publicas', 5, @PermissoesPublicas
UNION ALL
SELECT N'Permissoes administrativas', 14, @PermissoesAdministrativas
UNION ALL
SELECT N'Versao 3 registrada', 1, @VersaoBanco
UNION ALL
SELECT N'Artigos preservados', 29, @Artigos
UNION ALL
SELECT N'Rascunhos preservados', 29, @Rascunhos;

SELECT
    Item,
    Esperado,
    Encontrado
FROM @Problemas
ORDER BY Item;

SELECT
    CASE
        WHEN EXISTS (SELECT 1 FROM @Problemas)
            THEN N'CAMADA SQL DA API COM PROBLEMAS'
        ELSE N'CAMADA SQL DA API APROVADA'
    END AS ResultadoFinal,
    N'Nenhum login foi associado automaticamente as funcoes de acesso.' AS Observacao;
GO
