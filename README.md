# Central de Ajuda COPI

Frontend React/TypeScript da Central de Ajuda dos sistemas digitais da Prefeitura
de Curitiba. Os artigos, passos, seções, links, mídias, versões e permissões são
obtidos pela API ASP.NET Core conectada ao banco SQL Server `Suporte`.

## Conheça o projeto

Uma pessoa que precisa de ajuda pode buscar um procedimento e seguir suas etapas no portal. Do outro lado, a equipe editorial revisa o conteúdo, anexa imagens e decide quando uma versão fica disponível ao público.

| Para explorar | Onde começar |
| --- | --- |
| Busca e leitura de procedimentos | [Componentes do portal](src/components/) |
| Edição, publicação e histórico | [Painel administrativo](src/components/AdminPage.tsx) |
| Controle de acesso por identidade Windows | [Autorização da API](backend/CentralAjuda.Api/Security/) |
| Estrutura e consultas de dados | [Scripts SQL](database/) |

Para executar o fluxo completo, é preciso uma instância de desenvolvimento do SQL Server, o esquema de suporte e a configuração de servidor `ConnectionStrings:Suporte`. Configure a conexão fora do Git. As variáveis do Vite são distribuídas aos navegadores.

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
- alterar sistema, categoria, título, resumo, palavras-chave e SEO;
- editar seções, passos e links oficiais;
- vincular imagens, vídeos e arquivos por URL HTTPS;
- publicar, devolver para rascunho ou arquivar;
- preservar versões, auditoria e controle de concorrência.

Os 29 artigos importados permanecem como `RASCUNHO` até serem publicados
individualmente pelo painel. Por isso, o portal público inicialmente pode mostrar
zero artigos.

## Validação

```powershell
npm.cmd run lint
npm.cmd run build
```

## Produção

Em produção, frontend e API devem ser publicados pelo IIS no mesmo domínio ou
com CORS restrito ao domínio oficial. A conexão SQL Server e suas senhas devem
permanecer somente nas configurações protegidas do servidor da API.
