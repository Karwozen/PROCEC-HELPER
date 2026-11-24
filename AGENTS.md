# Central de Ajuda COPI — instruções para o Codex

## Comunicação

- Responda em português do Brasil.
- O responsável pelo projeto está aprendendo SQL Server e implantação. Explique o propósito de cada etapa em linguagem clara.
- Trabalhe em etapas curtas, verificáveis e com um bloco de comando por vez quando houver risco operacional.
- Não presuma que uma captura de tela ou um comando foi executado; confirme pelo resultado apresentado.

## Arquitetura

- Frontend: React 19, TypeScript, Vite e Tailwind CSS.
- API: ASP.NET Core .NET 10 em `backend/CentralAjuda.Api`.
- Banco: SQL Server Express, banco `Suporte`, esquema `portal`, nível de compatibilidade 120.
- Administração: autenticação integrada do Windows.
- Em desenvolvimento integrado, a API hospeda a SPA em `http://localhost:5080`.
- O navegador nunca deve acessar o SQL Server diretamente.

## Regras de segurança e dados

- Antes de qualquer alteração, execute `git status --short --branch` e preserve todas as mudanças existentes.
- Nunca use `git reset --hard`, `git checkout --`, limpeza recursiva ou force-push sem autorização expressa.
- Não inclua senhas, connection strings, usuários locais, nomes de computadores ou caminhos pessoais em commits e pacotes.
- A connection string local deve permanecer em .NET User Secrets ou configuração protegida do servidor.
- Não altere permissões do banco `master` nem tente contornar restrições do ambiente municipal.
- Não execute scripts SQL destrutivos ou scripts antigos em bloco. Resolva exatamente qual migração está pendente.
- Scripts novos devem ser idempotentes quando possível, compatíveis com SQL Server 2014/compatibilidade 120 e acompanhados de validação somente leitura.
- Preserve auditoria, histórico de versões, controle de concorrência e os artigos existentes.

## Fluxo editorial obrigatório

- Estados: `RASCUNHO`, `EM_REVISAO`, `PUBLICADO`, `ARQUIVADO`.
- Fluxo normal: `RASCUNHO -> EM_REVISAO -> PUBLICADO`.
- Correções em artigo publicado ou em revisão exigem retorno para `RASCUNHO`.
- Somente `RASCUNHO` pode ter dados, seções, passos, links ou mídias alterados.
- Perfis: `EDITOR`, `PUBLICADOR`, `ADMINISTRADOR`.
- Publicação e arquivamento ficam reservados a Publicador e Administrador.

## Banco de dados

- Os scripts ficam em `database/` e seguem ordem numérica.
- No banco atual, as estruturas dos scripts 01 a 14 foram confirmadas. Não execute migrações novamente sem diagnóstico que comprove a necessidade.
- Consulte `docs/CODEX_HANDOFF.md` antes de decidir qual script executar.
- Sempre confirme o banco `Suporte` e leia o script inteiro antes de orientar execução no SSMS.
- Antes e depois de uma migração, confira quantidade de artigos e distribuição por status.

## Comandos de validação

Na raiz do repositório:

```powershell
npm.cmd run lint
npm.cmd run build
```

Para a API:

```powershell
dotnet restore .\backend\CentralAjuda.Api\CentralAjuda.Api.csproj
dotnet clean .\backend\CentralAjuda.Api\CentralAjuda.Api.csproj --configuration Debug
dotnet build .\backend\CentralAjuda.Api\CentralAjuda.Api.csproj --configuration Debug --no-incremental
```

Use `--no-incremental` após aplicar arquivos de ZIP: timestamps preservados já fizeram o .NET reutilizar uma DLL antiga.

Para integrar o frontend na API:

```powershell
powershell -ExecutionPolicy Bypass `
  -File .\scripts\integrar-api-local.ps1 `
  -ApiProjectPath ".\backend\CentralAjuda.Api"
```

## Critérios antes de commit ou entrega

- `npm.cmd run lint` aprovado.
- `npm.cmd run build` aprovado.
- `dotnet build --no-incremental` aprovado.
- `git diff --check` sem erros.
- Migrações novas, quando necessárias, executadas e respectivos validadores aprovados.
- Testes do portal público, sessão administrativa, CRUD autorizado, fluxo editorial e bloqueio de edição aprovados.
- Nenhum segredo ou referência ao computador local nos arquivos preparados.
- Pacotes de aplicação e banco regenerados somente depois das validações finais.

## Implantação

- Homologação definitiva deve usar IIS/servidor do ICI ou Prefeitura, com API .NET, autenticação Windows e acesso controlado ao SQL Server.
- Não tratar Vercel como hospedagem completa desta solução: ele não substitui o backend .NET com autenticação Windows e acesso à rede municipal.
- Pacotes de implantação antigos ficam obsoletos quando houver alterações no código ou no banco.

## Continuidade

- Leia `docs/CODEX_HANDOFF.md` integralmente antes da primeira alteração.
- Atualize esse documento sempre que uma etapa relevante for concluída ou surgir um bloqueio.
- Comece investigando e validando; não refaça componentes que já foram aprovados.
