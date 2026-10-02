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

Na pasta `central-ajuda-api`:

```powershell
dotnet run --launch-profile http
```

A API deverá responder em `http://localhost:5080/api/saude`.

### 2. Configurar o frontend

Copie `.env.example` para `.env.local`. O conteúdo esperado no desenvolvimento é:

```env
VITE_API_BASE_URL="http://localhost:5080"
```

### 3. Instalar e executar

```powershell
npm.cmd install
npm.cmd run dev
```

Abra `http://localhost:3000`.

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
