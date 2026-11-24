# Central de Ajuda COPI

Frontend React/TypeScript da Central de Ajuda dos sistemas digitais da Prefeitura
de Curitiba. Os artigos, passos, seções, links, mídias, versões e permissões são
obtidos pela API ASP.NET Core conectada ao banco SQL Server `Suporte`.

## Arquitetura

- Frontend: React 19, TypeScript, Vite e Tailwind CSS.
- API: ASP.NET Core .NET 10.
- Banco: SQL Server, banco `Suporte`, esquema `portal`.
- Administração: autenticação integrada do Windows.
- Segurança: o navegador nunca se conecta diretamente ao SQL Server.

## Desenvolvimento local

### 1. Iniciar a API

Na pasta `backend\CentralAjuda.Api`:

```powershell
dotnet run --launch-profile http
```

A API deverá responder em `http://localhost:5080/api/saude`.

### 2. Configurar o frontend

Copie `.env.example` para `.env.local`. O conteúdo esperado no desenvolvimento é:

```env
VITE_API_BASE_URL=""
```

### 3. Instalar e executar

```powershell
npm.cmd install
npm.cmd run dev
```

Abra `http://localhost:3000`.

Durante o desenvolvimento, o Vite encaminha automaticamente as chamadas de
`/api` para `http://localhost:5080`. Manter a variável vazia evita problemas de
autenticação Windows causados por chamadas entre portas diferentes.

> O proxy do Vite é suficiente para as rotas públicas, mas alguns ambientes
> Windows usam NTLM, cujo handshake não deve atravessar o proxy de
> desenvolvimento. Para validar a área administrativa, use a hospedagem
> integrada descrita abaixo.

## Testar administração com autenticação Windows

Pare a API e o Vite com `Ctrl+C`. Na pasta do frontend, execute:

```powershell
powershell -ExecutionPolicy Bypass -File .\\scripts\\integrar-api-local.ps1 `
  -ApiProjectPath ".\\backend\\CentralAjuda.Api"
```

O script:

- cria uma cópia de segurança do `Program.cs`;
- configura a API para hospedar a SPA;
- compila o frontend;
- copia `dist` para `wwwroot`;
- compila novamente a API.

Depois execute a API e abra `http://localhost:5080/admin`. Nessa modalidade,
frontend, API e autenticação Windows usam a mesma aplicação e a mesma origem.

## Área administrativa

Acesse `http://localhost:3000/admin` ou use o link **Administração** no rodapé.
O navegador enviará a identidade Windows atual para a API. O usuário também
precisa estar ativo em `portal.UsuariosAdmin`.

O painel permite:

- criar e editar artigos;
- pré-visualizar alterações antes da publicação;
- alterar sistema, categoria, título, resumo, palavras-chave e SEO;
- editar seções, passos e links oficiais;
- vincular imagens, vídeos e arquivos por URL HTTPS;
- enviar o artigo para revisão, publicar, devolver para rascunho ou arquivar;
- preservar versões, auditoria e controle de concorrência.

### Fluxo editorial

O fluxo utiliza quatro estados:

1. `RASCUNHO`: conteúdo em elaboração;
2. `EM_REVISAO`: conteúdo pronto para conferência;
3. `PUBLICADO`: conteúdo visível no portal público;
4. `ARQUIVADO`: conteúdo retirado do portal sem perder o histórico.

Os perfis `EDITOR`, `PUBLICADOR` e `ADMINISTRADOR` já existem no banco. O editor
pode preparar rascunhos e enviá-los para revisão. A publicação e o arquivamento
ficam reservados aos perfis Publicador e Administrador.

Somente artigos em `RASCUNHO` podem ter dados, conteúdo ou mídias alterados.
Artigos em revisão, publicados ou arquivados ficam protegidos; para corrigir um
conteúdo, devolva-o primeiro para rascunho e repita o fluxo de revisão.

Em bancos que já receberam os scripts 01 a 09, execute também:

```text
10_adicionar_fluxo_editorial.sql
11_validar_fluxo_editorial.sql
12_adicionar_bloqueio_edicao.sql
13_validar_bloqueio_edicao.sql
```

Os scripts 10 e 12 preservam os artigos existentes. Os scripts 11 e 13 apenas
conferem a instalação e devem terminar, respectivamente, com
`FLUXO EDITORIAL APROVADO` e `BLOQUEIO DE EDICAO APROVADO`.

Os 29 artigos importados permanecem como `RASCUNHO` até serem publicados
individualmente pelo painel. Por isso, o portal público inicialmente pode mostrar
zero artigos.

## Iniciar no Windows com dois cliques

Na raiz do projeto, use `Iniciar sistema.bat` para iniciar o servidor local e
abrir `http://localhost:5080/`. Mantenha a janela aberta ou minimizada.
O admin fica em `http://localhost:5080/admin`. Para encerrar, use
`Parar sistema.bat`.

Para iniciar minimizado ao entrar no Windows, execute uma vez
`Ativar inicio automatico.bat`. Para remover essa opção, use
`Desativar inicio automatico.bat`. O início automático vem desativado e não
abre o navegador. Os arquivos usam o usuário atual e dispensam administrador.
Se mover a pasta, desative a opção antes e ative novamente no novo local.

É necessário ter o .NET SDK, o frontend integrado em `wwwroot` e a conexão do
banco configurada em User Secrets. O iniciador compila a API; depois de alterar
a interface, rode `scripts/integrar-api-local.ps1` com o servidor parado.
Veja também `COMO INICIAR.txt`.

## Validação

```powershell
npm.cmd run lint
npm.cmd run build
```

## Produção

Em produção, frontend e API devem ser publicados pelo IIS no mesmo domínio ou
com CORS restrito ao domínio oficial. A conexão SQL Server e suas senhas devem
permanecer somente nas configurações protegidas do servidor da API.
