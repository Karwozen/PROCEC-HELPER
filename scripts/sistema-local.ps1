param(
    [ValidateSet('Iniciar', 'Parar', 'Ativar', 'Desativar')]
    [string]$Acao = 'Iniciar',
    [switch]$SemNavegador
)

$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$apiRoot = Join-Path $raiz 'backend\CentralAjuda.Api'
$projeto = Join-Path $apiRoot 'CentralAjuda.Api.csproj'
$endereco = 'http://localhost:5080'

function ObterServidorLocal {
    $listeners = @(Get-NetTCPConnection -LocalPort 5080 -State Listen -ErrorAction SilentlyContinue)
    foreach ($servidorId in @($listeners.OwningProcess | Sort-Object -Unique)) {
        $processo = Get-CimInstance Win32_Process -Filter "ProcessId=$servidorId"
        $prefixo = (Join-Path $apiRoot 'bin') + '\'
        if (-not $processo.ExecutablePath -or
            -not $processo.ExecutablePath.StartsWith($prefixo, [StringComparison]::OrdinalIgnoreCase) -or
            [IO.Path]::GetFileName($processo.ExecutablePath) -ne 'CentralAjuda.Api.exe') {
            throw 'A porta 5080 esta ocupada por outro processo ou por uma instancia sem permissao de acesso. Feche o terminal que a iniciou.'
        }
        $processo
    }
}

try {
    if ($Acao -in @('Ativar', 'Desativar')) {
        $atalhoPath = Join-Path ([Environment]::GetFolderPath('Startup')) 'PROCEC HELPER Local.lnk'
        $shell = New-Object -ComObject WScript.Shell
        $atalho = $shell.CreateShortcut($atalhoPath)
        $alvo = Join-Path $raiz 'Iniciar sistema.bat'
        if ((Test-Path -LiteralPath $atalhoPath) -and $atalho.TargetPath -ne $alvo) {
            throw 'Ja existe um atalho com esse nome apontando para outra pasta. Confira a pasta Inicializar do Windows.'
        }
        if ($Acao -eq 'Ativar') {
            $atalho.TargetPath = $alvo
            $atalho.Arguments = '-SemNavegador'
            $atalho.WorkingDirectory = $raiz
            $atalho.WindowStyle = 7 # Console minimizado para acompanhar o servidor se necessario.
            $atalho.Description = 'Inicia a Central de Ajuda local ao entrar no Windows.'
            $atalho.Save()
            Write-Host 'Inicio automatico ativado para este usuario. Valera no proximo login no Windows.'
        } else {
            if (Test-Path -LiteralPath $atalhoPath) { Remove-Item -LiteralPath $atalhoPath }
            Write-Host 'Inicio automatico desativado. O servidor atual pode ser encerrado em Parar sistema.bat.'
        }
        exit 0
    }

    $servidores = @(ObterServidorLocal)
    if ($Acao -eq 'Parar') {
        foreach ($servidor in $servidores) { Stop-Process -Id $servidor.ProcessId -ErrorAction Stop }
        Write-Host 'Sistema local parado (ou ja estava desligado).'
        exit 0
    }
    if ($servidores.Count -gt 0) {
        Write-Host "O sistema ja esta iniciado em $endereco"
        if (-not $SemNavegador) { Start-Process $endereco }
        exit 0
    }

    $dotnetLocal = Join-Path $env:LOCALAPPDATA 'Microsoft\dotnet\dotnet.exe'
    if (Test-Path -LiteralPath $dotnetLocal) {
        $dotnet = $dotnetLocal
    } else {
        $dotnet = (Get-Command dotnet.exe -ErrorAction Stop).Source
    }
    if (-not (Test-Path -LiteralPath (Join-Path $apiRoot 'wwwroot\index.html'))) {
        throw 'Compile e integre a interface primeiro: powershell -ExecutionPolicy Bypass -File .\scripts\integrar-api-local.ps1 -ApiProjectPath .\backend\CentralAjuda.Api'
    }
    Write-Host "Iniciando $endereco - mantenha esta janela aberta ou minimizada."
    $argumentos = 'run --project "' + $projeto + '" --launch-profile http'
    $execucao = Start-Process -FilePath $dotnet -ArgumentList $argumentos -WorkingDirectory $raiz -NoNewWindow -PassThru
    $pronto = $false
    for ($tentativa = 0; $tentativa -lt 60; $tentativa++) {
        $execucao.Refresh()
        if ($execucao.HasExited) { throw 'O servidor encerrou durante a inicializacao. Confira as mensagens acima.' }
        try {
            $resposta = Invoke-WebRequest -Uri $endereco -UseBasicParsing -TimeoutSec 2
            if ($resposta.StatusCode -eq 200) { $pronto = $true; break }
        } catch { Start-Sleep -Seconds 1 }
    }
    if ($pronto) {
        Write-Host "Portal: $endereco | Admin: $endereco/admin"
        if (-not $SemNavegador) { Start-Process $endereco }
    } else {
        Write-Warning 'O servidor ainda nao respondeu. Confira as mensagens nesta janela.'
    }
    $execucao.WaitForExit()
    exit $execucao.ExitCode
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
