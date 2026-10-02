param(
    [Parameter(Mandatory = $true)]
    [string]$ApiProjectPath
)

$ErrorActionPreference = "Stop"

$frontendRoot = Split-Path -Parent $PSScriptRoot
$apiRoot = (Resolve-Path $ApiProjectPath).Path
$programPath = Join-Path $apiRoot "Program.cs"
$projectPath = Join-Path $apiRoot "CentralAjuda.Api.csproj"
$wwwrootPath = Join-Path $apiRoot "wwwroot"

if (-not (Test-Path $programPath)) {
    throw "Program.cs nao encontrado em: $apiRoot"
}

if (-not (Test-Path $projectPath)) {
    throw "CentralAjuda.Api.csproj nao encontrado em: $apiRoot"
}

$program = [System.IO.File]::ReadAllText($programPath)
$changed = $false

if (-not $program.Contains("app.UseDefaultFiles();")) {
    $target = "app.UseExceptionHandler();"
    if (-not $program.Contains($target)) {
        throw "Nao foi encontrado o ponto seguro para habilitar arquivos estaticos."
    }

    $replacement = @"
app.UseExceptionHandler();
app.UseDefaultFiles();
app.UseStaticFiles();
"@
    $program = $program.Replace($target, $replacement.TrimEnd())
    $changed = $true
}

if (-not $program.Contains("// CENTRAL_AJUDA_SPA_FALLBACK")) {
    $target = "app.Run();"
    if (-not $program.Contains($target)) {
        throw "Nao foi encontrado app.Run() no Program.cs."
    }

    $replacement = @"
// CENTRAL_AJUDA_SPA_FALLBACK
app.MapFallback(async context =>
{
    if (context.Request.Path.StartsWithSegments("/api"))
    {
        context.Response.StatusCode = StatusCodes.Status404NotFound;
        return;
    }

    var webRoot = app.Environment.WebRootPath
        ?? Path.Combine(app.Environment.ContentRootPath, "wwwroot");
    var indexPath = Path.Combine(webRoot, "index.html");

    if (!File.Exists(indexPath))
    {
        context.Response.StatusCode = StatusCodes.Status404NotFound;
        await context.Response.WriteAsync(
            "Frontend ainda nao foi compilado para a pasta wwwroot.");
        return;
    }

    await context.Response.SendFileAsync(indexPath);
});

app.Run();
"@
    $program = $program.Replace($target, $replacement.TrimEnd())
    $changed = $true
}

if ($changed) {
    $backupPath = "$programPath.antes-frontend.bak"
    if (-not (Test-Path $backupPath)) {
        Copy-Item $programPath $backupPath
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($programPath, $program, $utf8NoBom)
    Write-Host "Program.cs preparado para hospedar o frontend." -ForegroundColor Green
}
else {
    Write-Host "Program.cs ja estava preparado." -ForegroundColor Yellow
}

Push-Location $frontendRoot
try {
    & npm.cmd run build
    if ($LASTEXITCODE -ne 0) {
        throw "A compilacao do frontend falhou."
    }
}
finally {
    Pop-Location
}

New-Item -Path $wwwrootPath -ItemType Directory -Force | Out-Null
Copy-Item (Join-Path $frontendRoot "dist\*") $wwwrootPath -Recurse -Force

& dotnet build $projectPath
if ($LASTEXITCODE -ne 0) {
    throw "A compilacao da API falhou."
}

Write-Host ""
Write-Host "Integracao concluida." -ForegroundColor Green
Write-Host "Agora execute a API e abra: http://localhost:5080/admin"
