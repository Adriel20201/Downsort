#requires -version 5.1

$ScriptPath   = Split-Path -Parent $MyInvocation.MyCommand.Path
$PythonUrl    = "https://www.python.org/ftp/python/3.13.14/python-3.13.14-amd64.exe"

# ANSI escape codes
$R = "$([char]27)[0m"
$B = "$([char]27)[1m"
$Red    = "$([char]27)[91m"
$Green  = "$([char]27)[92m"
$Yellow = "$([char]27)[93m"
$Blue   = "$([char]27)[94m"
$Mag    = "$([char]27)[95m"
$Cyan   = "$([char]27)[96m"
$Gray   = "$([char]27)[90m"
$White  = "$([char]27)[97m"

# ========== DETECTAR PYTHON ==========
function Find-Python {
    $paths = @(
        "$env:ProgramFiles\Python313\python.exe",
        "$env:ProgramFiles\Python312\python.exe",
        "$env:ProgramFiles\Python311\python.exe",
        "$env:ProgramFiles\Python310\python.exe",
        "$env:ProgramFiles\Python39\python.exe",
        "$env:ProgramFiles\Python38\python.exe",
        "$env:LOCALAPPDATA\Programs\Python\Python313\python.exe",
        "$env:LOCALAPPDATA\Programs\Python\Python312\python.exe",
        "$env:LOCALAPPDATA\Programs\Python\Python311\python.exe",
        "$env:LOCALAPPDATA\Programs\Python\Python310\python.exe",
        "$env:LOCALAPPDATA\Programs\Python\Python39\python.exe",
        "$env:LOCALAPPDATA\Programs\Python\Python38\python.exe"
    )
    foreach ($p in $paths) { if (Test-Path $p) { return $p } }
    try {
        $src = (Get-Command python.exe -ErrorAction Stop).Source
        if ((Get-Item $src).Length -gt 1kb) { return $src }
    } catch {}
    return $null
}

function Find-Pythonw {
    $exe = Find-Python
    if (-not $exe) { return $null }
    return $exe -replace 'python\.exe$', 'pythonw.exe'
}

function Get-PythonVer {
    $exe = Find-Python
    if (-not $exe) { return $null }
    try { return (& $exe --version 2>&1).Trim() } catch { return $null }
}

function Get-WatchdogVer {
    $exe = Find-Python
    if (-not $exe) { return $false }
    $r = & $exe -c "import watchdog; print(watchdog.__version__)" 2>$null
    if ($LASTEXITCODE -eq 0) { return $r.Trim() }
    return $false
}

function Get-DownsortPid {
    $procs = Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" -EA SilentlyContinue |
             Where-Object { $_.CommandLine -match [regex]::Escape("$ScriptPath\downsort.py") }
    if (-not $procs) {
        $procs = Get-CimInstance Win32_Process -Filter "Name='python.exe'" -EA SilentlyContinue |
                 Where-Object { $_.CommandLine -match [regex]::Escape("$ScriptPath\downsort.py") }
    }
    if ($procs) { return @($procs)[0].ProcessId }
    return $null
}

# ========== INSTALAR PYTHON ==========
function Install-Python {
    Write-Host " ${Yellow}Python nao encontrado! Baixando...${R}"
    $installer = "$env:TEMP\python-installer.exe"
    try {
        $wc = New-Object System.Net.WebClient
        $wc.DownloadFile($PythonUrl, $installer)
    } catch {
        Write-Host " ${Red}Erro ao baixar Python. Verifique sua internet.${R}"
        return $false
    }
    Write-Host " ${Yellow}Instalando Python...${R}"
    $proc = Start-Process -FilePath $installer -ArgumentList "/quiet InstallAllUsers=1 PrependPath=1 Include_test=0" -Wait -PassThru -NoNewWindow
    if ($proc.ExitCode -ne 0) {
        Write-Host " ${Red}Erro na instalacao (codigo: $($proc.ExitCode)).${R}"
        return $false
    }
    $mp = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $up = [Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$mp;$up"
    Write-Host " ${Green}Python instalado!${R}"
    return $true
}

function Install-Deps {
    $exe = Find-Python
    if (-not $exe) { return $false }
    Write-Host " ${Yellow}Verificando dependencias...${R}"
    & $exe -m pip install --upgrade pip --quiet 2>&1 | Out-Null
    & $exe -m pip install watchdog --quiet 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host " ${Green}watchdog instalado!${R}"
        return $true
    }
    Write-Host " ${Red}Erro ao instalar watchdog.${R}"
    return $false
}

# ========== TELAS ==========
function Show-Header {
    Clear-Host
    Write-Host ""
    Write-Host "  ${Blue}================================================${R}"
    Write-Host "  ${Blue}||${R}       ${B}${Cyan}DOWNSORT - Organizador de Downloads${R}       ${Blue}||${R}"
    Write-Host "  ${Blue}||${R}           ${Gray}v1.0 - github.com/Adriel20201/Downsort${R}          ${Blue}||${R}"
    Write-Host "  ${Blue}================================================${R}"
    Write-Host ""
}

function Show-Dashboard {
    Show-Header
    $pyVer = Get-PythonVer
    $wdVer = Get-WatchdogVer
    $procId = Get-DownsortPid

    Write-Host "  ${Gray}+------------------------------------------------------+${R}"
    if ($pyVer) { Write-Host "  ${Gray}|${R}  [ Python ]  ${Green}$pyVer${R}"
    } else     { Write-Host "  ${Gray}|${R}  [ Python ]  ${Red}Nao instalado${R}" }

    if ($wdVer) { Write-Host "  ${Gray}|${R}  [ Watchdog ] ${Green}$wdVer${R}"
    } else     { Write-Host "  ${Gray}|${R}  [ Watchdog ] ${Red}Nao instalado${R}" }

    if ($procId)   { Write-Host "  ${Gray}|${R}  [ Status ]  ${Green}Monitorando (PID: $procId)${R}"
    } else     { Write-Host "  ${Gray}|${R}  [ Status ]  ${Gray}Parado${R}" }
    Write-Host "  ${Gray}+------------------------------------------------------+${R}"
    Write-Host ""
}

function Show-Menu {
    param($PyOk, $WdOk, $Running)
    Write-Host "  ${Cyan}ESCOLHA UMA OPCAO:${R}"
    Write-Host ""

    if ($PyOk -and $WdOk) {
        Write-Host "    ${B}${White}[1]${R}  ${Green}Monitorar Downloads${R}  ${Gray}(tempo real)${R}"
        Write-Host "    ${B}${White}[2]${R}  ${Yellow}Organizar uma vez${R}  ${Gray}(executa e para)${R}"
    } else {
        Write-Host "    ${Gray}[1]  Monitorar Downloads  (indisponivel)${R}"
        Write-Host "    ${Gray}[2]  Organizar uma vez     (indisponivel)${R}"
    }
    Write-Host ""

    if ($Running) {
        Write-Host "    ${B}${White}[3]${R}  ${Red}Parar Downsort${R}  ${Gray}(encerrar monitor)${R}"
    } else {
        Write-Host "    ${B}${White}[3]${R}  ${Mag}Iniciar com Windows${R}  ${Gray}(startup)${R}"
    }
    Write-Host "    ${B}${White}[4]${R}  ${Blue}Ver categorias${R}"
    Write-Host "    ${B}${White}[5]${R}  ${Yellow}Reparar instalacao${R}"
    Write-Host ""
    Write-Host "    ${B}${White}[0]${R}  ${Red}Sair${R}"
    Write-Host ""
}

# ========== ACOES ==========
function Start-Monitor {
    $pyw = Find-Pythonw
    if (-not $pyw) { $pyw = Find-Python }
    if (-not $pyw) { Write-Host " ${Red}Python nao encontrado.${R}"; return }

    if (Get-DownsortPid) { Write-Host " ${Yellow}Ja esta monitorando.${R}"; return }

    Start-Process -FilePath $pyw -ArgumentList @("$ScriptPath\downsort.py") -WindowStyle Hidden
    Write-Host " ${Green}Downsort iniciado em segundo plano!${R}"
    Start-Sleep 2
}

function Run-Once {
    $exe = Find-Python
    if (-not $exe) { Write-Host " ${Red}Python nao encontrado.${R}"; return }
    Write-Host " ${Yellow}Organizando Downloads...${R}"
    & $exe "$ScriptPath\downsort.py" --once
    Write-Host ""
    Write-Host " ${Green}Concluido! Pressione qualquer tecla...${R}"
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Stop-Monitor {
    $procId = Get-DownsortPid
    if ($procId) {
        Stop-Process -Id $procId -Force -EA SilentlyContinue
        Write-Host " ${Green}Downsort parado.${R}"
    } else {
        Write-Host " ${Yellow}Nao esta rodando.${R}"
    }
    Start-Sleep 1.5
}

function Add-ToStartup {
    $pyw = Find-Pythonw
    if (-not $pyw) { $pyw = Find-Python }
    if (-not $pyw) { Write-Host " ${Red}Python nao encontrado.${R}"; return }

    $startup = [Environment]::GetFolderPath("Startup")
    $vbsPath = "$ScriptPath\Downsort.vbs"

    @"
Set WshShell = CreateObject("WScript.Shell")
WshShell.CurrentDirectory = "$ScriptPath"
WshShell.Run """$pyw"" downsort.py", 0, False
"@ | Set-Content -Path $vbsPath -Force

    $lnkPath = "$startup\Downsort.lnk"
    $wshell = New-Object -ComObject WScript.Shell
    $link = $wshell.CreateShortcut($lnkPath)
    $link.TargetPath = "wscript.exe"
    $link.Arguments = "`"$vbsPath`""
    $link.WorkingDirectory = $ScriptPath
    $link.Save()

    Write-Host " ${Green}Adicionado a inicializacao do Windows!${R}"
    Write-Host " ${Gray}Atalho: $startup\Downsort.lnk${R}"
    Start-Sleep 2
}

function Show-Categories {
    $exe = Find-Python
    if (-not $exe) { Write-Host " ${Red}Python nao encontrado.${R}"; return }
    Write-Host ""
    Write-Host " ${B}${Cyan}CATEGORIAS DE ARQUIVOS:${R}"
    Write-Host ""
    $helper = "$ScriptPath\_cats_helper.py"
    & $exe $helper "$ScriptPath\downsort.py"
    Write-Host ""
    Write-Host " ${Gray}Edite o dicionario EXTENSIONS em downsort.py para personalizar.${R}"
    Write-Host ""
    Write-Host " ${Yellow}Pressione qualquer tecla...${R}"
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Repair-Install {
    Write-Host ""
    Write-Host " ${Yellow}Verificando Python...${R}"
    $py = Find-Python
    if (-not $py) {
        Write-Host " ${Red}Python nao encontrado. Instalando...${R}"
        if (-not (Install-Python)) { return }
        $py = Find-Python
        if (-not $py) { Write-Host " ${Red}Falha.${R}"; return }
    } else {
        Write-Host " ${Green}Python OK${R}"
    }
    Write-Host " ${Yellow}Instalando dependencias...${R}"
    Install-Deps
    Write-Host ""
    Write-Host " ${Green}Reparacao concluida!${R}"
    Start-Sleep 2
}

# ========== WELCOME ==========
function Show-Welcome {
    Show-Header
    Write-Host "  ${B}${Green}Bem-vindo ao Downsort!${R}"
    Write-Host ""
    Write-Host "  Organiza automaticamente seus Downloads em pastas"
    Write-Host "  separadas por tipo: Documentos, Imagens, Videos, etc."
    Write-Host ""
    Write-Host "  ${Yellow}Verificando instalacao...${R}"
    Write-Host ""
    Start-Sleep 2
}

# ========== MAIN ==========
function Main {
    $firstRun = -not (Find-Python)
    if ($firstRun) {
        Show-Welcome
        if (-not (Install-Python)) {
            Write-Host " ${Red}Falha ao instalar Python. Baixe manualmente em:${R}"
            Write-Host " ${Cyan}https://python.org/downloads${R}"
            Pause
            exit
        }
        if (-not (Install-Deps)) { Pause; exit }
        Write-Host ""
        Write-Host " ${Green}Tudo pronto!${R}"
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    }

    do {
        $pyOk  = (Get-PythonVer) -ne $null
        $wdOk  = (Get-WatchdogVer) -ne $false
        $running = (Get-DownsortPid) -ne $null

        Show-Dashboard
        Show-Menu $pyOk $wdOk $running

        Write-Host "  ${Cyan}Opcao:${R} " -NoNewline
        $key = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        Write-Host "$($key.Character)"
        Write-Host ""

        switch ($key.Character) {
            '1' { if ($pyOk -and $wdOk) { Start-Monitor } else { Write-Host " ${Red}Indisponivel.${R}"; Start-Sleep 2 } }
            '2' { if ($pyOk -and $wdOk) { Run-Once } else { Write-Host " ${Red}Indisponivel.${R}"; Start-Sleep 2 } }
            '3' { if ($running) { Stop-Monitor } else { Add-ToStartup } }
            '4' { Show-Categories }
            '5' { Repair-Install }
            '0' { Write-Host " ${Yellow}Ate logo!${R}"; break }
            default { Write-Host " ${Red}Opcao invalida!${R}"; Start-Sleep 1 }
        }
    } while ($key.Character -ne '0')
}

Main
