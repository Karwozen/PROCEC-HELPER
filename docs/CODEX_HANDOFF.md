# Handoff para Codex — Central de Ajuda COPI

Atualizado em: 25/11/2026

## Limite do feedback público em 25/11/2026

- O portal consulta a resposta por artigo e navegador antes de habilitar os botões. A API usa um cookie anônimo com um ano de duração e o banco guarda só o hash. Repetir ou enviar em paralelo devolve a primeira resposta. O limite de frequência por IP da API continua valendo.
- Aplicados os scripts 24 e 25 no banco configurado. As sete respostas que já existiam permaneceram sem vinculação a navegador. Em outro ambiente, aplicar o 24 e rodar o validador 25 antes de atualizar a aplicação.
- Teste integrado confirmou rejeição sem cookie, uma única resposta para dois envios simultâneos, manutenção da escolha após recarga e possibilidade de responder a outro artigo. Os dois registros temporários do teste foram retirados, com total de sete antes e depois. Lint, build web, oito testes existentes e build .NET passaram.

## Melhorias editoriais em 25/11/2026

- O editor avisa sobre mudanças pendentes antes de trocar de artigo, criar um rascunho ou voltar ao portal. Ao fechar ou atualizar a página, o navegador exibe seu aviso padrão. As ações de mídia que recarregam o artigo exigem salvar o conteúdo pendente primeiro.
- Adicionados barra fixa de pré-visualização e salvamento, estado de gravação, filtro por sistema, páginas de 15 artigos e contador geral de itens em revisão que também aplica esse filtro.
- O painel administrativo mostra até 30 artigos com feedback, ordenados pelo número de respostas negativas. Os artigos públicos exibem a atualização real e a revisão quando a publicação após revisão consta na auditoria. O botão de copiar link oferece cópia manual em caso de falha.
- Executados os scripts 22 e 23 no banco configurado, em uma transação. Antes e depois: 29 artigos (26 rascunhos e 3 publicados) e 4 respostas de feedback. Para instalar em outro ambiente, aplicar o script 22 e rodar o validador 23 antes de atualizar a API.
- Lint, build web, 8 testes de ordenação e build .NET passaram, com avisos NuGet já existentes. A API anônima retornou 401 ao pedir o painel. No navegador foram conferidos paginação, filtro por sistema e revisão, feedback real, proteção do editor, erro de validação preservando o formulário, data e cópia do link. As verificações do editor não gravaram artigos.

## Recuperação após formatação em 24/11/2026

- A cópia integral mais recente do projeto foi encontrada no HD antigo, na árvore de trabalho `CentralAjudaCOPI_Etapa3/PROCEC-HELPER`. Ela estava baseada no commit `ad44f85`, com mudanças locais posteriores e arquivos novos até 28/10/2026. Os ZIPs antigos continham etapas parciais; a árvore de trabalho foi a fonte da recuperação.
- As mudanças de código, imagens, documentos, testes e scripts dessa árvore foram aplicadas ao checkout atual na branch `codex/recuperacao-interface-moderna`. A árvore original do HD antigo foi preservada. Os registros históricos abaixo descrevem etapas anteriores e não são instruções para repetir migrações.
- A interface recuperada contém o portal e o admin modernos mostrados nas capturas do responsável: tema azul e branco, marca Conhecimento, marcas dos sistemas, busca pública, pré-visualização, bloqueio de edição e ordenação de seções e passos.
- Consultas somente leitura ao banco `Suporte` confirmaram 29 artigos: 26 `RASCUNHO` e 3 `PUBLICADO`. A restrição de status aceita `EM_REVISAO`; `portal.sp_Admin_ObterEstadoEdicao` existe; as três procedures de mídia contêm a proteção transacional da migração 14. Nenhum script SQL foi executado nesta recuperação.
- `npm.cmd run lint` e `npm.cmd run build` passaram. Oito testes de `contentOrder` passaram via `npx.cmd tsx --test .\tests\contentOrder.test.ts`. O build .NET Debug `--no-incremental`, com saída isolada, terminou sem erros; houve seis avisos de vulnerabilidade NuGet em dependências da API.
- API e frontend recuperados foram verificados temporariamente em `http://localhost:5081`: saúde `OK`, banco `CONECTADO`, portal e admin HTTP 200, sessão Windows `ADMINISTRADOR`, 3 artigos públicos e 29 artigos na administração. A aparência do portal e do editor de artigo publicado foi conferida no navegador; o bloqueio visual de edição estava presente. Não houve escrita de artigo ou teste de gravação nesta recuperação.
- Após o responsável encerrar o terminal antigo, a porta 5080 foi confirmada livre. Frontend integrado novamente, API recompilada com `--no-incremental` e iniciada com o perfil `http`. Em `http://localhost:5080`, saúde `OK`, banco `CONECTADO`, portal e admin HTTP 200, sessão `ADMINISTRADOR` e arquivo JavaScript da interface recuperada confirmados. A instância temporária da porta 5081 foi encerrada.
- Pendências de cobertura herdadas: primeira gravação real da nova ordem em um rascunho autorizado, upload de imagem em rascunho após a migração 14, transição editorial concorrente completa e testes com contas institucionais `EDITOR`/`PUBLICADOR`.

## Iniciadores locais em 24/11/2026

- Adicionados quatro arquivos BAT na raiz: iniciar, parar, ativar e desativar o início automático. `scripts/sistema-local.ps1` localiza o SDK, reconhece uma instância existente, inicia a API no perfil `http` e abre o navegador após HTTP 200. A janela deve ficar aberta ou minimizada.
- O início automático usa um atalho na pasta Inicializar do usuário atual, com console minimizado e sem abrir navegador. A opção está desativada; o responsável pode ativá-la com o BAT correspondente. Se mover a pasta, desativar antes e reativar no novo local.
- Conferidos sintaxe PowerShell, reconhecimento da instância existente, parada real, nova inicialização pelo BAT e criação/remoção do atalho (alvo, argumentos e janela minimizada). Não houve reinício ou logout real durante o teste. O encerramento valida o executável desta pasta antes de parar a API.
- Nenhuma alteração no banco ou nas credenciais. Instruções disponíveis em `COMO INICIAR.txt` e no README.

## Objetivo

Central de ajuda pública para dúvidas e erros dos sistemas da COPI/Prefeitura de Curitiba. O portal reúne artigos estruturados, passos, links, imagens e vídeos. A área administrativa permite criar, revisar, publicar, arquivar e manter o conteúdo utilizando SQL Server.

## Repositório e ambiente local

- GitHub: `https://github.com/Karwozen/PROCEC-HELPER.git`
- Pasta local principal: raiz do checkout `PROCEC-HELPER` (caminho pessoal omitido).
- Branch de trabalho atual: `codex/melhorias-homologacao`
- Branch principal remota: `main`
- Banco: `Suporte`
- Esquema: `portal`
- SQL Server local: SQL Server Express, compatibilidade 120
- API integrada: `http://localhost:5080`
- Administração: `http://localhost:5080/admin`
- Usuário de homologação: perfil institucional `ADMINISTRADOR`; não registrar credenciais no repositório.

## Estado do banco antes da migração para o Codex

- 29 artigos preservados.
- Estado normal após o teste controlado: 27 `RASCUNHO`, 0 `EM_REVISAO`, 2 `PUBLICADO`.
- Scripts 01 a 09 executados e validados.
- Scripts 10 e 11 executados e validados.
- Script 10 adicionou `EM_REVISAO` e o fluxo editorial.
- Script 11 terminou com `FLUXO EDITORIAL APROVADO`.
- Scripts 12 e 13 executados no SSMS e aprovados em 08/10/2026; 29 artigos preservados.
- Não executar novamente os scripts 01 a 11 sem diagnóstico que justifique.

## O que já foi implementado e testado

- Estrutura SQL Server no esquema `portal`.
- 29 artigos importados com seções, passos e links.
- API ASP.NET Core .NET 10 conectada ao banco `Suporte`.
- Portal público lendo apenas artigos publicados.
- Sessão administrativa com autenticação Windows.
- CRUD administrativo de artigos e conteúdo.
- Upload de imagens para o SQL Server, limite de 5 MB, formatos JPG/PNG/WebP.
- Mídia por URL HTTPS.
- Auditoria, versões e controle otimista por `rowversion`.
- Pré-visualização administrativa.
- Validação no frontend e backend.
- Fluxo `RASCUNHO -> EM_REVISAO -> PUBLICADO`.
- Retorno de publicado/revisão para rascunho.
- Filtro e contadores de artigos em revisão.
- Teste controlado completo com o artigo 27: revisão, publicação, visualização pública e retorno a rascunho.

## Alterações locais ainda não consolidadas

No momento da passagem, a branch possui mudanças não commitadas relacionadas à fase de melhorias. O estado esperado inclui:

```text
M  README.md
M  backend/CentralAjuda.Api/Data/AdminRepository.cs
M  backend/CentralAjuda.Api/Infrastructure/SqlExceptionHandler.cs
M  backend/CentralAjuda.Api/Models/AdminModels.cs
M  backend/CentralAjuda.Api/Program.cs
M  src/api.ts
M  src/components/AdminPage.tsx
?? database/10_adicionar_fluxo_editorial.sql
?? database/11_validar_fluxo_editorial.sql
?? database/12_adicionar_bloqueio_edicao.sql
?? database/13_validar_bloqueio_edicao.sql
?? src/components/AdminArticlePreview.tsx
```

Além destes, a própria migração para Codex adiciona `AGENTS.md`, este documento e `CODEX_START_PROMPT.txt`.

Não descarte nem sobrescreva essas mudanças. Primeiro compare o `git status` e o `git diff`.

## Última melhoria aplicada, ainda pendente de validação completa

A fase 1.1 adiciona proteção para impedir alterações diretas em artigos `EM_REVISAO`, `PUBLICADO` ou `ARQUIVADO`:

- interface desabilita campos e o botão Salvar;
- mensagem orienta devolver o artigo para rascunho;
- API consulta o estado antes de salvar dados, conteúdo ou mídias;
- `database/12_adicionar_bloqueio_edicao.sql` cria a consulta segura de estado;
- `database/13_validar_bloqueio_edicao.sql` valida a instalação e preservação dos artigos.

O frontend dessa alteração passou por `npm run lint` e `npm run build` no ambiente que preparou o pacote. Ainda é necessário validar no computador municipal e compilar a API .NET.

## Próxima sequência exata

1. Executar somente `database/12_adicionar_bloqueio_edicao.sql` no banco `Suporte`.
2. Executar `database/13_validar_bloqueio_edicao.sql`.
3. Confirmar resultado `BLOQUEIO DE EDICAO APROVADO` e `ArtigosPreservados = 29`.
4. Executar `npm.cmd run lint` e `npm.cmd run build`.
5. Executar `dotnet clean` e `dotnet build --no-incremental` para evitar DLL antiga.
6. Executar `scripts/integrar-api-local.ps1` para copiar o frontend para `wwwroot`.
7. Iniciar a API correta em `backend/CentralAjuda.Api`.
8. Testar um rascunho: campos editáveis e salvamento permitido.
9. Enviar o artigo para revisão: campos e mídias devem ficar bloqueados; pré-visualização e ações de status continuam disponíveis.
10. Testar via API que uma tentativa de salvar artigo não rascunho retorna HTTP 409.
11. Devolver o artigo de teste para rascunho e confirmar os contadores originais.
12. Revisar diff e segredos; depois commit, push e pull request.
13. Após merge, regenerar os pacotes de aplicação e banco para o ICI.

## Incidente conhecido: “Status inválido”

Ao testar `EM_REVISAO`, o frontend novo chamava uma DLL antiga. O código-fonte estava correto, mas o build incremental havia reaproveitado `CentralAjuda.Api.dll` devido aos timestamps preservados pelo ZIP.

Solução comprovada:

```powershell
dotnet clean .\backend\CentralAjuda.Api\CentralAjuda.Api.csproj --configuration Debug
dotnet build .\backend\CentralAjuda.Api\CentralAjuda.Api.csproj --configuration Debug --no-incremental
```

Sempre encerrar o processo que ocupa a porta 5080 antes do clean/build.

## Backup do banco

Foi realizado backup completo `COPY_ONLY` com checksum. A verificação de restauração não pôde ser executada porque o usuário não possui `CREATE DATABASE` no `master`. Não elevar permissões e não alterar o `master`; o histórico em `msdb` confirmou a criação do backup.

## Git já concluído anteriormente

- A integração inicial da API/SQL Server e upload de imagens foi consolidada e mesclada na `main`.
- Commit anterior relevante: `1a7266d`.
- Merge anterior relevante: `ad44f85`.
- A branch antiga `codex/integracao-api-sqlserver` foi removida após o merge.
- A branch atual de melhorias é separada: `codex/melhorias-homologacao`.

## Pacotes antigos

Os pacotes de implantação criados antes das melhorias estão obsoletos e não devem ser enviados ao ICI:

- `CentralAjudaCOPI_20261005_130959.zip`
- `CentralAjudaCOPI_Banco_20261005_135500.zip`

Regenerar aplicação e scripts SQL somente após merge e validação final.

## Restrições e decisões

- SQL Server é obrigatório; não migrar para Supabase, Firebase ou PostgreSQL.
- Homologação definitiva: IIS/infraestrutura do ICI/Prefeitura.
- Vercel não é solução completa para este projeto por causa do backend .NET, autenticação Windows e conectividade com SQL Server municipal.
- O frontend e a API devem ficar na mesma origem para a autenticação Windows.
- Não guardar imagens de produção no sistema de arquivos local; o projeto atual usa SQL Server.
- Não colocar connection string ou senha em arquivos versionados.

## Definition of done da fase atual

- Scripts 12 e 13 aprovados.
- Frontend e backend compilados.
- Bloqueio visual e HTTP 409 testados.
- Fluxo editorial revalidado.
- Artigos preservados e contadores restaurados.
- Diff revisado, sem segredos.
- Commit e push da branch.
- Pull request revisada e mesclada.
- Pacotes finais regenerados para o ICI.

## Continuidade em 08/10/2026

- Conferência somente leitura no SSMS confirmada pelo responsável: banco Suporte, 29 artigos, sendo 27 RASCUNHO e 2 PUBLICADO, nenhum EM_REVISAO; procedure portal.sp_Admin_ObterEstadoEdicao não encontrada, sem erros.
- Script 12 relido integralmente; execução orientada no SSMS, mas resultado ainda não recebido. Não considerar a migração instalada.
- Tentativa de conferência somente leitura pelo sqlcmd com autenticação integrada recusada: a conta Windows do terminal não possui acesso ao banco Suporte. Nenhuma consulta foi executada nessa tentativa; não alterar permissões nem contornar essa restrição.
- Próximo passo: receber resultado completo da execução do script 12 no SSMS, incluindo Mensagens. Só então orientar o validador 13.
- Nenhum script SQL executado pelo Codex e nenhum commit realizado nesta continuidade.

## Migração 12 confirmada em 08/10/2026

- Execução manual no SSMS confirmada por capturas de Resultados e Mensagens: BLOQUEIO DE EDICAO INSTALADO, observação de que nenhum artigo foi alterado e Comandos concluídos com êxito.
- Este registro substitui a pendência de execução do script 12 acima. O script 13 ainda aguarda execução e resultado.
- Controle local do SSMS conseguiu ler a interface, mas falhou em capturas e entradas com coordinate input geometry is unavailable; a migração não foi executada pelo Codex.
- Próximo passo: executar somente o validador 13 no banco Suporte e confirmar BLOQUEIO DE EDICAO APROVADO, ArtigosPreservados = 29 e ausência de erros. Conferir também a distribuição por status após a migração com consulta somente leitura.
- Nenhum commit realizado.

## Validador 13 confirmado em 08/10/2026

- Capturas do SSMS confirmam lista de problemas vazia, consulta da procedure retornando artigo 1 em RASCUNHO, BLOQUEIO DE EDICAO APROVADO e ArtigosPreservados = 29.
- Mensagens e barra de status indicam execução concluída com êxito. Scripts 12 e 13 deixam de ser pendentes.
- Distribuição completa por status após a migração ainda precisa de conferência somente leitura; o validador 13 confirma o total, mas não mostra essa distribuição.
- Iniciadas validações locais do frontend e restauração da API; porta 5080 sem listener antes da compilação.

## Validações locais concluídas em 08/10/2026

- npm.cmd run lint e npm.cmd run build aprovados.
- dotnet restore, dotnet clean Debug e dotnet build Debug --no-incremental --no-restore aprovados; build sem erros. Aviso NU1900: consulta de vulnerabilidades indisponível na origem NuGet. Não considerar essa auditoria aprovada.
- scripts/integrar-api-local.ps1 concluído; Program.cs já estava preparado e frontend copiado para wwwroot.
- API iniciada pelo Codex em http://localhost:5080, perfil http/Development, usando a compilação atual.
- HTTP 200 no portal, saúde com banco CONECTADO, sessão Windows administrativa com perfil ADMINISTRADOR e listagem pública com 2 artigos.
- Conferência somente leitura pela API administrativa: total 29, 27 RASCUNHO e 2 PUBLICADO; nenhuma mudança na distribuição em relação à conferência anterior.
- Teste de PUT dos próprios dados atuais do artigo publicado 28 rejeitado com HTTP 409 e mensagem de edição permitida somente em RASCUNHO. Status PUBLICADO e rowversion preservados após a tentativa.
- Pendentes: testes visuais do editor e mídias, salvamento autorizado de rascunho, teste controlado de revisão/publicação/retorno, demais rotas de bloqueio e revisão final de segredos. Não declarar a fase concluída apenas com a compilação e o teste de PUT.
- Sem commit, push ou regeneração de pacotes.

## Teste editorial integrado concluído em 08/10/2026

- Navegador integrado autenticou a administração Windows. Artigo 27 utilizado no teste controlado.
- Salvar tudo em RASCUNHO aprovado sem editar os valores: mensagem de artigo e conteúdo salvos no SQL Server. O salvamento registra versões/auditoria normais; o teste não reverte esse histórico.
- Envio para EM_REVISAO aprovado. Campos de dados, botão Salvar, arquivo e envio de imagem desabilitados; pré-visualização administrativa disponível e conteúdo exibido.
- API em revisão rejeitou PUT de dados, PUT de conteúdo, POST de mídia URL e POST de upload com HTTP 409. Rowversion preservada nas tentativas; artigo em revisão ausente do público.
- Publicação aprovada; artigo 27 apareceu na listagem pública e seu detalhe público retornou HTTP 200. Edição dos dados publicada rejeitada com HTTP 409.
- Retorno a RASCUNHO concluído pela API; navegador recarregado confirmou campos e Salvar habilitados novamente.
- Estado final confirmado: total 29, 27 RASCUNHO, 2 PUBLICADO, 0 EM_REVISAO; artigo 27 ausente do público.
- Sem novos scripts SQL ou commits. Pendentes revisão final de segurança/diff, testes específicos de outras rotas de mídia e perfis EDITOR/PUBLICADOR antes de declarar cobertura completa, e consolidação Git/PR/pacotes na sequência autorizada.

## Verificações adicionais concluídas em 08/10/2026

- Mídia existente 1 do artigo publicado 28 (já inativa antes do teste): PUT de atualização e POST de desativação rejeitados com HTTP 409; estado e rowversion da mídia preservados.
- Sessão administrativa sem autenticação retorna HTTP 401.
- Publicação direta de RASCUNHO rejeitada com HTTP 400; fluxo exige EM_REVISAO.
- Artigo 27 arquivado em teste controlado: edição de dados rejeitada com HTTP 409, versão preservada na tentativa. Artigo restaurado para RASCUNHO ao final.
- Total final 29, 27 RASCUNHO e 2 PUBLICADO; histórico normal das transições preservado.
- Regras de perfil revisadas no script 10: EDITOR limitado a RASCUNHO/EM_REVISAO; publicação e arquivamento disponíveis a PUBLICADOR/ADMINISTRADOR. Esta é revisão de fonte, não teste com sessões desses perfis.
- Próximo passo manual: consultar no SSMS a quantidade de usuários Windows ativos por perfil, sem revelar logins ou alterar contas. Confirmar disponibilidade de contas EDITOR/PUBLICADOR para testes reais. Nenhuma permissão será alterada para facilitar testes.
- Nenhum commit ou pacote gerado.

## Disponibilidade de perfis confirmada em 08/10/2026

- Consulta somente leitura no SSMS confirmada por capturas: apenas 1 usuário Windows ativo, com perfil ADMINISTRADOR. Não há usuários Windows ativos EDITOR ou PUBLICADOR.
- A mensagem 1 linha afetada corresponde à linha retornada pelo SELECT; nenhuma conta foi alterada.
- Testes reais de sessão EDITOR/PUBLICADOR dependem de contas institucionais de homologação autorizadas. Regras desses perfis revisadas no código-fonte, mas execução com esses perfis permanece pendente.
- Preservar a única conta ADMINISTRADOR; não rebaixar seu perfil nem criar contas/permissões sem definição pelo responsável.
- Próximo passo seguro: revisão final do diff e preparação local para consolidação, mantendo a pendência explícita dos testes de perfil. Sem commit, push ou envio de pacotes até a conclusão dos critérios aplicáveis.

## Revisão do diff em 08/10/2026 — correções antes da consolidação

- git diff --check aprovado. Busca de padrões de senha em connection strings, caminhos pessoais e identificadores locais nos arquivos rastreados/novos candidatos não encontrou ocorrências. Essa busca não constitui garantia absoluta de ausência de segredos.
- Achado P2: AdminPage.changeStatus valida os dados da tela, mas envia somente status/rowversion e recarrega o artigo. Editar um rascunho e enviar para revisão sem Salvar tudo descarta as alterações locais e envia a versão antiga do banco para revisão. Corrigir com detecção de alterações pendentes e bloqueio/orientação para salvar, ou salvamento explícito antes da transição.
- Achado P1: consulta de status e gravação de mídia são operações em conexões separadas; upload consulta o estado antes de ler o arquivo. Procedures de mídia nos scripts 05/08 não verificam RASCUNHO dentro da transação. Uma mudança concorrente para revisão/publicação pode ocorrer entre a checagem da API e a gravação. Rowversion da mídia não protege a mudança de status do artigo; inclusão de imagem não recebe rowversion do artigo. Corrigir com validação de status e bloqueio do artigo dentro da mesma transação da escrita, preservando auditoria e versões.
- Achado de concorrência confirmado por revisão de fonte; não foi reproduzido com gravação concorrente no banco de homologação. Antes de migrar, confirmar as definições efetivamente instaladas das procedures afetadas por consulta somente leitura.
- Próximo passo seguro: corrigir a perda de alterações no frontend e preparar a correção transacional de mídia em nova migração com validador. Não reexecutar scripts 01 a 13 nem executar nova migração sem leitura e conferência do banco. Testes de perfis continuam pendentes por ausência de contas.
- Revisão não aprova commit/entrega neste estado; nenhum commit, push ou pacote realizado.

## Correções preparadas em 08/10/2026 — migração ainda não aplicada

- AdminPage detecta diferenças entre o formulário atual e o detalhe carregado. Mudança de status com alterações não salvas é recusada, orientando Salvar tudo; não salva implicitamente nem descarta o texto.
- Teste no navegador: título temporário digitado, envio para revisão recusado com mensagem específica e texto preservado. Título restaurado apenas na tela. Consulta posterior confirmou título original, RASCUNHO e rowversion intacta no banco.
- Mensagens HTTP 409 específicas da API agora são preservadas na interface, incluindo conflito de versão e bloqueio editorial.
- database/14_proteger_midias_transacao.sql preparado, NÃO EXECUTADO. Contém ALTER das três procedures de mídia dentro de uma transação única de instalação. Em cada escrita, lê o status do artigo com UPDLOCK/HOLDLOCK dentro da transação existente e recusa não RASCUNHO com THROW 50002. Preserva assinaturas, validações, auditoria, versões e permissões existentes. Reaplicável sem criar dados.
- database/15_validar_protecao_midias_transacao.sql preparado, NÃO EXECUTADO. Somente leitura de metadados e contadores; não executa procedures de escrita. Confirma marcadores da instalação, mas não substitui teste funcional de concorrência.
- SqlExceptionHandler mapeia o novo erro 50002 para HTTP 409 com mensagem editorial.
- Lint e build do frontend aprovados após as mudanças finais; API build Debug --no-incremental --no-restore aprovado sem erros, com aviso NU1900 já conhecido. Frontend recompilado copiado para wwwroot e API atual em localhost:5080.
- Próximo passo MANUAL: conferência somente leitura no SSMS das definições completas das três procedures atualmente instaladas e contadores. Comparar com as bases dos scripts 05/08 antes de executar o 14, evitando sobrescrever alterações locais do banco. Depois orientar somente a migração 14, aguardar resultado e então validador 15.
- A falha de concorrência ainda não está corrigida no banco em uso. Não declarar a fase pronta; testes de perfil também continuam pendentes. Sem commit ou pacote.

## Conferência das procedures instaladas em 08/10/2026

- Resultado apresentado no SSMS confirma Suporte, 29 artigos, 27 RASCUNHO e 2 PUBLICADO.
- Responsável forneceu as definições completas de sp_Admin_DesativarMidia, sp_Admin_SalvarImagemBanco e sp_Admin_SalvarMidiaUrl. Correspondem às bases usadas na migração 14, sem diferença funcional identificada. As três ainda não verificam RASCUNHO dentro da transação de escrita.
- Scripts 14 e 15 relidos integralmente. Próximo passo: responsável executar somente o arquivo 14 completo no SSMS e apresentar Resultados/Mensagens. Migração ainda não confirmada; não executar o 15 antes desse resultado. Nenhum commit realizado.

## Migração 14 executada em 08/10/2026

- Capturas apresentadas pelo responsável confirmam PROTECAO TRANSACIONAL DE MIDIAS INSTALADA, TotalArtigos 29 e comandos concluídos com êxito, sem erro apresentado.
- Instalação confirmada; distribuição por status e marcadores das três procedures ainda aguardam a conferência pelo script 15.
- Validador 15 relido integralmente: somente leitura de metadados e artigos, compatível com SQL Server 2014. Próximo passo manual: executar somente o 15 no Suporte e apresentar resultados/mensagens. Teste funcional de concorrência e sessões EDITOR/PUBLICADOR permanecem pendentes. Sem commit ou pacote.

## Validador 15 aprovado em 08/10/2026

- Capturas apresentadas pelo responsável confirmam Protecao INSTALADA nas três procedures de mídia e PROTECAO TRANSACIONAL DE MIDIAS APROVADA, com ArtigosPreservados 29.
- Distribuição preservada: 27 RASCUNHO e 2 PUBLICADO. Mensagens indicam comandos concluídos com êxito, sem erro apresentado.
- Scripts 14 e 15 concluídos; não há motivo para reexecutar scripts 01 a 15. A validação confirma a instalação por metadados e os contadores, mas não substitui testes funcionais das procedures nem teste concorrente.
- Próximo passo seguro: preparar teste funcional controlado da proteção de mídia, com transação e rollback, preservando dados, auditoria e histórico existentes; explicar os efeitos antes de orientar execução manual no SSMS. Testes reais de EDITOR/PUBLICADOR seguem dependentes de contas institucionais autorizadas. Nenhum commit ou pacote realizado.

## Teste direto de desativação preparado em 08/10/2026

- Conferência somente leitura apresentada confirma Suporte, 27 RASCUNHO, 2 PUBLICADO, administrador ativo de ID 1, artigo publicado 28 com mídia 1 IMAGEM/BANCO já inativa e zero transações abertas.
- Preparado e relido database/16_testar_bloqueio_desativacao_midia.sql, ainda NÃO EXECUTADO. Chama somente sp_Admin_DesativarMidia em transação externa, espera erro 50002 e desfaz a transação. Confere status, rowversions, total de artigos e contadores de auditoria/versões após a recusa. Não testa concorrência ou as outras duas procedures.
- Teste requer ausência de outras edições simultâneas. Rollback de eventual escrita inesperada não restaura contadores internos de identity/rowversion; no caminho esperado a recusa ocorre antes da escrita. Próximo passo manual: executar somente o 16 completo e apresentar resultados/mensagens. Sem commit ou pacote.

## Teste 16 aprovado em 08/10/2026

- Capturas apresentadas confirmam ErroEsperado 50002 e a mensagem de edição de mídias somente em RASCUNHO; BLOQUEIO DE DESATIVACAO APROVADO, ArtigosPreservados 29 e TransacoesAbertas 0.
- Distribuição mantida em 27 RASCUNHO e 2 PUBLICADO. Mensagens indicam comandos concluídos com êxito. As verificações de status, rowversions e contadores de auditoria/histórico do teste passaram.
- Recusa direta de sp_Admin_DesativarMidia confirmada para artigo publicado, inclusive com administrador ativo. A mensagem 50002 foi capturada como resultado esperado, não como falha do teste.
- Próximo passo seguro: preparar teste separado da recusa de sp_Admin_SalvarMidiaUrl, com transação externa e rollback. Inclusão de imagem e concorrência real ainda não testadas diretamente após a migração 14. Perfis EDITOR/PUBLICADOR continuam pendentes. Sem commit ou pacote.

## Teste 17 preparado em 08/10/2026

- Criado e relido integralmente database/17_testar_bloqueio_midia_url.sql, NÃO EXECUTADO. Testa atualização da mídia 1 pelo administrador 1 no artigo publicado 28, chamando sp_Admin_SalvarMidiaUrl com rowversion atual e URL de teste HTTPS; não acessa a URL.
- Espera erro 50002 antes da escrita, usa transação externa com rollback e verifica status/rowversions, total de artigos e contadores de auditoria/histórico. Rollback não restaura contadores internos de identity/rowversion se houver escrita inesperada.
- Revisão de fonte confirma parâmetros compatíveis com a procedure da migração 14. git diff --check aprovado; validação SQL em execução aguarda responsável no SSMS. Executar somente o 17 completo, sem outras edições, e apresentar Resultados/Mensagens. Não cobre inclusão por URL, inclusão de imagem ou concorrência real. Sem commit ou pacote.

## Teste 17 aprovado em 08/10/2026

- Captura apresentada confirma ErroEsperado 50002, BLOQUEIO DE MIDIA URL APROVADO, ArtigosPreservados 29 e TransacoesAbertas 0. Distribuição mantida em 27 RASCUNHO e 2 PUBLICADO; barra do SSMS indica consulta executada com êxito.
- Recusa direta de atualização por sp_Admin_SalvarMidiaUrl confirmada no artigo publicado 28. As verificações de estado, rowversions e contadores do teste passaram. Aba Mensagens não foi apresentada nesta etapa; não afirmar sua inspeção.
- Próximo passo seguro: preparar teste separado da recusa de inclusão por sp_Admin_SalvarImagemBanco, com transação externa e rollback. Manter artigo 28 publicado. Inclusão por URL, concorrência real e sessões EDITOR/PUBLICADOR permanecem pendentes. Sem commit ou pacote.

## Teste 18 preparado em 08/10/2026

- Criado e relido integralmente database/18_testar_bloqueio_imagem_banco.sql, NÃO EXECUTADO. Chama sp_Admin_SalvarImagemBanco para artigo publicado 28 e administrador ativo 1, com bytes PNG embutidos e tamanho calculado por DATALENGTH, sem leitura de arquivo externo.
- Parâmetros conferidos com a migração 14; espera erro 50002 antes do INSERT. Transação externa sempre desfeita. Confere rowversions/estado, total de artigos, mídias, auditoria e histórico. Não cobre concorrência nem inclusão autorizada em rascunho. Mantida ressalva de contadores internos identity/rowversion em eventual escrita inesperada.
- git diff --check aprovado. Próximo passo manual: executar somente o 18 completo no Suporte, sem outras edições, e apresentar Resultados/Mensagens. Sem commit ou pacote.

## Teste 18 aprovado em 08/10/2026

- Captura apresentada confirma ErroEsperado 50002, BLOQUEIO DE INCLUSAO DE IMAGEM APROVADO, ArtigosPreservados 29 e TransacoesAbertas 0, com 27 RASCUNHO e 2 PUBLICADO. Barra do SSMS indica consulta executada com êxito; aba Mensagens não apresentada nesta etapa.
- Recusa direta de sp_Admin_SalvarImagemBanco confirmada para artigo publicado 28. Verificações de estado, rowversions e contadores de artigos/mídias/auditoria/histórico do teste passaram.
- Testes 16, 17 e 18 aprovados: desativação, atualização de mídia por URL e inclusão de imagem recusadas no artigo publicado, inclusive para administrador ativo. Não equivalem a teste de concorrência real, inclusão por URL ou escrita autorizada após migração 14.
- Próximo passo seguro: preparar protocolo curto de teste concorrente com sessões separadas, limites de espera e encerramento por rollback; revisar antes de orientar execução no SSMS. Sessões EDITOR/PUBLICADOR seguem pendentes por ausência de contas autorizadas. Sem commit ou pacote.

## Teste de espera concorrente preparado em 08/10/2026

- Arquivos 19_concorrencia_midia_sessao_a.sql e 20_concorrencia_midia_sessao_b.sql preparados e revisados, NÃO EXECUTADOS. A mantém UPDLOCK/HOLDLOCK no artigo publicado 28 por 20 segundos e desfaz a transação, sem UPDATE. B chama desativação com transação externa e LOCK_TIMEOUT de 3 segundos, espera erro 1222 na procedure e desfaz a transação, restaurando LOCK_TIMEOUT.
- Executar em conexões separadas, com ambas as abas abertas previamente, sem outras edições. A execução B ocorre durante a espera de A. Resultado esperado confirma espera pelo bloqueio, não uma transição editorial concorrente completa nem as outras procedures.
- Se a consulta A for cancelada, verificar/encerrar sua transação antes de continuar; cancelamento pode impedir execução do rollback do arquivo. Próximo passo: receber resultados de A/B e depois conferir estado/contadores. Sem commit ou pacote.

## Correção do teste 20 em 08/10/2026

- Capturas confirmam sessão A concluída com BLOQUEIO LIBERADO e zero transações abertas. Sessão B falhou na compilação com erro 102 nas duas ocorrências de SET LOCK_TIMEOUT com variável; teste de espera ainda não confirmado.
- Corrigido arquivo 20 para exigir configuração inicial padrão -1 e restaurar com SET LOCK_TIMEOUT -1 literal em sucesso/erro. Removida sintaxe inválida. Necessário reabrir arquivo atualizado no SSMS e repetir A/B coordenadas; não repetir migrações ou testes 16 a 18 por esse motivo. Sem commit ou pacote.

## Espera concorrente confirmada em 08/10/2026

- Capturas de Resultados/Mensagens confirmam sessão A: BLOQUEIO LIBERADO, zero transações abertas; sessão B em conexão distinta: ESPERA PELO BLOQUEIO CONFIRMADA, erro esperado 1222 em sp_Admin_DesativarMidia, zero transações abertas e comandos concluídos com êxito.
- Confirmado que a procedure de desativação respeita o bloqueio concorrente do artigo. Teste não altera status e não demonstra uma transição editorial concorrente completa nem espera das demais procedures.
- Próximo passo: conferência somente leitura após o teste, incluindo 29 artigos/27 rascunhos/2 publicados, artigo 28 publicado, mídia 1 inativa e zero transações nas duas conexões. Escritas autorizadas após migração 14, inclusão por URL e perfis EDITOR/PUBLICADOR seguem sem cobertura direta nesta etapa. Sem commit ou pacote.

## Conferência final após teste de espera em 08/10/2026

- Captura da consulta somente leitura confirma banco Suporte, total 29, 27 RASCUNHO e 2 PUBLICADO; artigo 28 PUBLICADO, mídia 1 com Ativa 0 e TransacoesAbertas 0 na consulta de conferência. As sessões A/B já haviam confirmado zero transações ao encerrar.
- Etapa de instalação e testes negativos de mídia concluída: migração 14/validador 15, testes 16 a 18 e espera concorrente 19/20 aprovados, com limites de cobertura registrados acima.
- Próximo passo seguro: revisão das alterações locais e planejamento de teste de escrita autorizada em rascunho após migração 14, com rollback e efeitos de identity/rowversion explicitados. Transição editorial concorrente completa, inclusão por URL e sessões EDITOR/PUBLICADOR continuam pendentes. Nenhum commit, push ou pacote gerado.

## Teste 21 preparado em 08/10/2026

- Criado e relido database/21_testar_inclusao_url_rascunho.sql, NÃO EXECUTADO. Inclui mídia por URL no artigo 27 em RASCUNHO pelo administrador 1, dentro de transação externa. Verifica inclusão, incremento de uma auditoria e uma versão, desfaz por rollback e confere contadores e rowversion original do artigo.
- Teste realiza escrita temporária real e consome valores internos identity/rowversion mesmo após rollback; não restaurar esses contadores. Não altera esquema/permissões, não acessa URL externa e não deve ser executado junto com outras edições. Parâmetros e registro interno de versão revisados na fonte; git diff --check aprovado.
- Próximo passo manual: executar somente o arquivo 21 inteiro no Suporte e apresentar Resultados/Mensagens. A primeira grade da procedure mostra a mídia temporária antes do rollback; somente o resultado final confirma aprovação/desfazimento. Sem commit ou pacote.

## Teste 21 aprovado em 08/10/2026

- Captura apresentada confirma INCLUSAO URL EM RASCUNHO APROVADA E DESFEITA, ArtigosPreservados 29, TransacoesAbertas 0 e distribuição 27 RASCUNHO/2 PUBLICADO.
- Primeira grade retornou mídia temporária de ID 2 para artigo 27 antes do rollback; não representa registro persistente. Resultado final confirma que passaram as verificações de inclusão/auditoria/histórico e posterior ausência da URL, contadores originais e rowversion original do artigo.
- URL example.invalid é valor de teste sem acesso externo. Aba Mensagens não apresentada; não afirmar sua inspeção. Inclusão autorizada por URL após migração 14 agora confirmada; upload autorizado de imagem, atualização/desativação em rascunho, transição editorial concorrente completa e perfis EDITOR/PUBLICADOR seguem sem cobertura direta nesta etapa.
- Próximo passo seguro: preparar teste controlado de inclusão de imagem em rascunho com rollback e conferência de contadores. Nenhum commit, push ou pacote gerado.

## UI/UX do portal público em 08/10/2026

- Responsável pediu priorizar melhorias visuais antes de continuar SQL e escolheu cards, ícones e cores por sistema. Sequência SQL interrompida neste ponto; nenhum novo SQL executado nesta etapa.
- HomePage e PortalSearch adicionados: área inicial com busca explícita por Enter/botão, atalhos de termos, cards por sistema com ícones coloridos, orientações em destaque e acesso aos canais oficiais. Cabeçalho claro, espaçamento e cards de artigo atualizados. Sistemas sem artigos mostram ausência de orientações publicadas.
- Corrigida troca de página na primeira letra da busca e recuperação da lista vazia com URL/filtros coerentes. Filtros expõem aria-pressed; busca tem rótulo acessível; CSS de foco, contraste e movimento reduzido restrito ao portal público. Controle de fonte agora ajusta medidas rem e restaura o tamanho ao sair para administração.
- Removidas referências ao SQL Server, API local e quantidade de rascunhos dos estados públicos de carregamento/erro/vazio. Nenhum dado, regra editorial ou autenticação alterado nesta etapa. Administração mantém as alterações anteriormente validadas.
- npm.cmd run lint e npm.cmd run build aprovados após correção final de largura mínima do hero em celular pequeno; git diff --check aprovado. Dist copiado para wwwroot para revisão em localhost:5080, sem alterar backend ou regenerar pacote de implantação.
- Navegador confirmou busca por Enter, botão e atalho, filtro vazio e recuperação, abertura de detalhe/avanço de passo e canais de atendimento. Contraste branco sobre fundo escuro conferido e fonte ampliada para 17.6px. Layout inspecionado em 1366, 390 e 320 pixels; corte no hero corrigido em 320 pixels. Não constitui auditoria completa de acessibilidade.
- Próximo passo: avaliação do novo portal pelo responsável. Pendências de SQL/perfis listadas acima permanecem para retomada posterior. Nenhum commit ou push realizado.

## Aurora Cristal implementado em 19/10/2026

- Responsável escolheu o conceito Cristal para o portal e a administração. Implementação usa o layout aprovado: destaque central de busca, cinco cards de sistemas em desktop e, no admin, menu lateral, indicadores, lista e editor lado a lado. Em telas menores, os blocos se reorganizam e a seleção leva ao editor.
- Adicionados src/crystal.css e src/components/CrystalVisuals.tsx: superfícies translúcidas com fallback, bordas iluminadas, sombras de profundidade, ícones com relevo e faixas vetoriais decorativas. Animações somente de transform/opacity, sem rastreamento do ponteiro ou novas dependências; prefers-reduced-motion desativa o movimento. Não são capturas ou imagens geradas colocadas no lugar da interface.
- Atualizados HomePage, SystemCard, PortalSearch, Header e o wrapper público de App. Busca por Enter/botão e recuperação de filtros preservadas; nenhum conteúdo fictício das propostas foi inserido no banco. As duas orientações publicadas continuam sendo a fonte do portal.
- AdminPage preserva funções de salvar, conteúdo, mídias, controle de concorrência, status e perfis. Indicadores são derivados da lista geral carregada (até 100 artigos, limite já utilizado); filtros de busca/status não reduzem esses indicadores. Busca/filtro recebem rótulos acessíveis, seleção possui aria-pressed e mensagens têm alert/status.
- Pré-visualização recebe acabamento Cristal e controle de foco: foco inicial no botão de fechar, ciclo Tab/Shift+Tab no diálogo, Escape fecha e restaura o foco anterior. Estado anterior de overflow também é restaurado.
- Conferência no navegador com API real: 29 artigos carregados, 27 rascunhos e 2 publicados; filtro de publicados retorna 2 mantendo indicadores gerais. Rascunho tem título/salvamento/upload habilitados; publicado mantém todos desabilitados. Título temporário alterado só na tela para testar proteção de mudança de status com alterações não salvas; envio recusado antes da chamada de escrita e título restaurado na tela. Nenhum artigo salvo/publicado/arquivado nesta etapa.
- Conferidos busca por Enter, atalho, resultado vazio e recuperação, abertura do artigo publicado, avanço do passo no celular, contraste branco sobre fundo escuro, pré-visualização por teclado e ausência de erros de console na captura do admin. Layout inspecionado em 1440, 390 e 320 pixels; cabeçalho compacto ajustado para celular, sem transbordamento nas larguras conferidas. Não constitui auditoria integral de acessibilidade.
- npm.cmd run lint e npm.cmd run build finais aprovados. git diff --check sem erros de whitespace; arquivos novos conferidos também. Frontend copiado para wwwroot da API em localhost:5080. API compilada com --no-incremental --no-restore em bin/CristalValidation para não substituir a DLL do processo em uso; zero erros e aviso NU1900 conhecido (consulta de vulnerabilidades do NuGet indisponível, não considerar auditoria aprovada).
- Nenhum SQL, alteração de credencial/permissão, commit, push ou pacote de implantação nesta etapa. Alterações locais anteriores preservadas. Pendências de testes SQL e perfis registradas acima seguem para retomada posterior.

## Identidade dos cards de sistemas em 19/10/2026

- Responsável forneceu as marcas de PROCEC, Nota Curitibana, Agenda Online e e-Cidadão e pediu identidade própria em cada card. Imagens originais copiadas sem edição para src/assets/systems; referências usam URLs estáticas processadas pelo Vite, sem dependência de arquivos temporários ou serviços externos.
- SystemCard exibe as quatro marcas em painéis com fundos correspondentes às imagens, sem recorte/distorção (object-fit: contain). Cada card tem tonalidade e realce próprios; Geral mantém ícone neutro. Nome visível do sistema permanece como rótulo acessível, sem repetição decorativa da imagem.
- npm.cmd run lint, npm.cmd run build e git diff --check aprovados. Frontend integrado em wwwroot. Navegador confirmou quatro imagens carregadas com dimensões originais e aparência em desktop; largura móvel de 390 pixels sem transbordamento e navegação do card Nota Curitibana retornando uma orientação.
- Aba anterior apresentou falha de sincronização do navegador; conferência concluída em nova aba do mesmo navegador. Nenhum artigo, SQL, backend, permissão ou fluxo editorial alterado. Sem commit, push ou pacote de implantação.

## Marca Conhecimento e hero azul em 19/10/2026

- Responsável aprovou a proposta 03 Conhecimento e pediu sua aplicação, incluindo referência à marca no hero e retirada do fundo roxo desse destaque. Criada versão vetorial em public/brand/conhecimento.svg, com árvore/livro em azul e ciano, usada no cabeçalho público, hero, rodapé, administração e favicon. O símbolo decorativo compartilha o mesmo arquivo; textos visíveis continuam fornecendo o nome acessível.
- Hero preserva a distribuição central e a busca do Cristal, agora com superfícies brancas/azul-claro, título azul, marca centralizada, árvore translúcida ao fundo e linhas circulares discretas. Botão de busca e atalhos acompanham a paleta azul. Identidades dos cards e funções editoriais preservadas.
- npm.cmd run lint, npm.cmd run build e git diff --check aprovados. API compilada com --no-incremental --no-restore em saída separada bin/BrandValidation, sem substituir a DLL em uso: zero erros e aviso NU1900 conhecido (consulta de vulnerabilidades do NuGet indisponível). Frontend final copiado para wwwroot.
- Navegador confirmou carregamento do SVG compartilhado/favicon, aparência em desktop 1440 e celular 320 pixels sem transbordamento horizontal, busca por Créditos retornando uma orientação e marca na administração com os 29 artigos carregados. Alto contraste mantém título branco sobre fundo escuro, símbolo branco e decoração oculta. Viewport e contraste restaurados ao concluir. Nenhuma escrita de artigo ou SQL realizada.
- Documento registra apenas esta alteração visual; pendências SQL/perfis anteriores permanecem. Sem commit, push ou pacote de implantação.

## Padronização azul em 19/10/2026

- Responsável pediu substituir hovers e detalhes roxos por azul alinhado à marca. Paleta Cristal atualizada no portal e admin: botões, links, foco, ícones, bordas, seleção, abas, fundos, sombras, menu lateral, rodapé e cabeçalho da pré-visualização. Classes violet/purple/indigo substituídas nos componentes; mantidas cores semânticas de status/erro e marcas próprias dos sistemas.
- Botões principais compartilham gradiente azul e --crystal-primary (#0965c8); links de seção e abas ativas usam a mesma cor. Alterações em TSX restritas a apresentação, sem mudar eventos, dados, autenticação ou regras editoriais.
- npm.cmd run lint e npm.cmd run build aprovados; API --no-incremental --no-restore aprovada em bin/BrandValidation, com aviso NU1900 conhecido e zero erros. Frontend copiado para wwwroot; git diff --check aprovado.
- Navegador confirmou a aparência pública e administrativa, foco azul por teclado, cores de seleção/aba e declarações CSS de hover azuis. Artigo rascunho apenas selecionado para inspeção, sem edição ou salvamento. Nenhum SQL, commit, push ou pacote de implantação.

## Organização de seções e passos em 28/10/2026

- Responsável pediu controlar a posição do passo a passo em relação às seções complementares, de preferência arrastando. Adicionados ArticleContentEditor e SortableList: organizador compacto em Seções, passos e links, com alças para mouse/toque, realce de destino, cancelamento com Escape, botões subir/descer e anúncio acessível. As seções podem ficar antes ou depois do bloco Passo a passo; os passos também podem ser reorganizados entre si. Os formulários acompanham a ordem dos blocos.
- A ordem usa os campos Ordem existentes, numa sequência positiva compartilhada entre seções e passos, sem nova migração, coluna ou alteração de API/procedure. contentOrder.ts serializa essa sequência e remapeia PassoOrdem dos links para preservar sua associação ao mover passos. Remover um passo transfere seus links para o artigo. Ao reabrir, a posição do bloco de passos é recuperada pela primeira ordem de passo; o bloco permanece contíguo.
- Artigos antigos com ordens independentes/repetidas entre coleções usam compatibilidade: preparativos/sintomas, passos, demais seções. Essa regra não altera dados armazenados. Ao salvar, a sequência escolhida passa a ter ordens distintas. Publicação, rowversion, auditoria e histórico continuam pelos endpoints existentes. Alterações de organização contam como pendentes e exigem Salvar tudo antes de transição editorial.
- apiAdapters preserva todas as seções, títulos, repetições de tipo e IniciaRecolhida, em vez de limitar a exibição à primeira seção de cada tipo. ArticleDetail e AdminArticlePreview usam a mesma ordem e ArticleContentSection. O stepper e os links oficiais permanecem funcionais. Alto contraste passa a cobrir details/summary.
- Oito testes automatizados em tests/contentOrder.test.ts aprovados: compatibilidade, ida/volta de serialização em todas as posições, preservação de links após inverter passos, seções repetidas, rejeição de organização incompleta, limites, renderização na mesma sequência no portal/prévia e controles protegidos. Comando: node --import tsx --test tests/contentOrder.test.ts. Lint e build frontend aprovados; API Debug --no-incremental --no-restore aprovada em saída isolada bin/ContentOrderValidation, zero erros e aviso NU1900 conhecido. git diff --check aprovado; frontend integrado em wwwroot.
- Navegador com API real: 29 artigos, 27 rascunhos e 2 publicados. No artigo 27, confirmado arraste do passo a passo para o início, movimento por Enter/setas para o fim e títulos na prévia acompanhando essa sequência. Artigo publicado 28 mantém alças e Salvar tudo desabilitados. Validação em janela estreita, sem gravação ou transição editorial; mudanças locais do teste descartadas ao trocar de artigo. Testes de serialização/renderização não equivalem a uma gravação de ordem no SQL nesta etapa; confirmar essa primeira gravação ao editar um rascunho autorizado.
- Nenhum SQL, alteração de artigo persistida, credencial, commit, push ou pacote de implantação. Pendências SQL/perfis anteriores permanecem.
