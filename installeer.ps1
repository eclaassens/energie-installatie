# Installeert de energie-app op deze Windows-pc, of werkt hem bij. Plak in PowerShell (geen beheerder nodig):
#
#   irm https://raw.githubusercontent.com/eclaassens/energie-installatie/main/installeer.ps1 | iex
#
# Wat het doet: controleert Docker Desktop, zet docker-compose.yml en .env in %USERPROFILE%\energie-app,
# laat je de .env invullen in Kladblok, test de verbinding met Home Assistant, en start de app op
# http://localhost:8000. Nog een keer uitvoeren = bijwerken naar de nieuwste versie; je gegevens blijven.

function Install-EnergieApp {
    # Niet 'Stop': in Windows PowerShell 5.1 wordt elke regel die docker op stderr schrijft dan een fout.
    $ErrorActionPreference = 'Continue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $bron = 'https://raw.githubusercontent.com/eclaassens/energie-installatie/main'
    $map = Join-Path $env:USERPROFILE 'energie-app'
    $env_pad = Join-Path $map '.env'

    function Stap($tekst) { Write-Host ""; Write-Host "== $tekst" -ForegroundColor Cyan }
    function Fout($tekst) { Write-Host $tekst -ForegroundColor Red }
    # De versie die nu draait, bv. "32ad402 van 2026-12-05"; leeg als de app niet draait of te oud is om het te zeggen.
    # Een assistent zoekt daarmee in WIJZIGINGEN.md op wat er sindsdien anders is.
    function Versie {
        try {
            $s = Invoke-RestMethod -Uri 'http://localhost:8000/api/status' -TimeoutSec 10 -ErrorAction Stop
            $r = "$($s.versie.revisie)"
            if (-not $r) { return '' }
            $tekst = $r.Substring(0, [Math]::Min(7, $r.Length))
            $d = $s.versie.gebouwd
            # PowerShell 7 maakt van een ISO-datum in JSON al een datum; Windows PowerShell 5.1 laat het tekst.
            if ($d -is [datetime]) { $d = $d.ToString('yyyy-MM-dd') } else { $d = "$d" }
            if ($d) { $tekst += ' van ' + $d.Substring(0, [Math]::Min(10, $d.Length)) }
            return $tekst
        } catch {
            return ''
        }
    }

    # 1. Docker Desktop
    Stap 'Docker Desktop controleren'
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        Fout 'Docker Desktop is nog niet geinstalleerd.'
        $ja = Read-Host 'Nu installeren via winget? Windows vraagt daarna om toestemming (j/n)'
        if ($ja -eq 'j') {
            winget install -e --id Docker.DockerDesktop --accept-source-agreements --accept-package-agreements
            Write-Host ''
            Write-Host 'Docker Desktop is geinstalleerd. Herstart de pc, start Docker Desktop (accepteer de voorwaarden;'
            Write-Host 'inloggen is niet nodig) en voer daarna deze installatie opnieuw uit.' -ForegroundColor Yellow
        } else {
            Write-Host 'Installeer Docker Desktop via https://www.docker.com/products/docker-desktop/ en voer dit daarna opnieuw uit.'
        }
        return
    }
    docker info *> $null
    if ($LASTEXITCODE -ne 0) {
        $exe = Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe'
        if (Test-Path $exe) {
            Write-Host 'Docker Desktop starten...'
            Start-Process $exe
        }
        Write-Host 'Wachten tot Docker draait (dat kan een minuut duren)...'
        for ($i = 0; $i -lt 60; $i++) {
            Start-Sleep -Seconds 3
            docker info *> $null
            if ($LASTEXITCODE -eq 0) { break }
        }
        if ($LASTEXITCODE -ne 0) {
            Fout 'Docker draait niet. Start Docker Desktop zelf, wacht tot het "Engine running" zegt, en voer dit opnieuw uit.'
            return
        }
    }
    Write-Host 'Docker draait.'

    # 2. Bestanden
    Stap "Bestanden in $map"
    try {
        New-Item -ItemType Directory -Force -Path $map -ErrorAction Stop | Out-Null
        Invoke-WebRequest -UseBasicParsing "$bron/docker-compose.yml" -OutFile (Join-Path $map 'docker-compose.yml') -ErrorAction Stop
    } catch {
        Fout "Downloaden mislukt: $($_.Exception.Message)"
        return
    }
    # De Claude-skill om een aanbod van gaslicht.com in de app te zetten (Claude Code / de Code-tab). Niet erg als het mislukt.
    try {
        $skill = Join-Path $env:USERPROFILE '.claude\skills\energie-aanbod'
        New-Item -ItemType Directory -Force -Path $skill -ErrorAction Stop | Out-Null
        Invoke-WebRequest -UseBasicParsing "$bron/skills/energie-aanbod/SKILL.md" -OutFile (Join-Path $skill 'SKILL.md') -ErrorAction Stop
    } catch {
        Write-Host "De Claude-skill voor aanbiedingen kon niet worden neergezet: $($_.Exception.Message)" -ForegroundColor Yellow
    }
    $invullen = $true
    if (Test-Path $env_pad) {
        $invullen = (Read-Host 'Er zijn al instellingen. Wil je ze aanpassen? (j/N)') -eq 'j'
    } else {
        Invoke-WebRequest -UseBasicParsing "$bron/env-voorbeeld.txt" -OutFile $env_pad -ErrorAction Stop
    }
    if ($invullen) {
        Write-Host ''
        Write-Host 'Kladblok gaat open met de instellingen:' -ForegroundColor Yellow
        Write-Host ' - vervang alles door de regels die je assistent (ChatGPT of Claude) je gaf, of vul ze in;'
        Write-Host ' - plak je Home Assistant-token achter HA_TOKEN= (en nergens anders);'
        Write-Host ' - tarieven naar HA (MQTT)? typ dan het wachtwoord van de HA-gebruiker achter MQTT_PASSWORD=;'
        Write-Host ' - dynamisch contract met een enever-token? typ dat dan achter ENEVER_TOKEN=;'
        Write-Host ' - sla op (Ctrl+S) en sluit Kladblok. Daarna gaat de installatie verder.'
        Start-Process notepad.exe -ArgumentList "`"$env_pad`"" -Wait
    }
    # Docker leest de .env het best zonder BOM en met gewone regeleinden.
    $tekst = [IO.File]::ReadAllText($env_pad) -replace "`r`n", "`n"
    [IO.File]::WriteAllText($env_pad, $tekst, (New-Object Text.UTF8Encoding $false))

    # 3. Instellingen controleren (het token wordt nooit getoond)
    Stap 'Verbinding met Home Assistant testen'
    $waarden = @{}
    foreach ($regel in $tekst -split "`n") {
        if ($regel -match '^\s*([A-Z_0-9]+)\s*=\s*(.*?)\s*$') { $waarden[$Matches[1]] = $Matches[2] }
    }
    $url = ($waarden['HA_URL'] + '').TrimEnd('/')
    $token = $waarden['HA_TOKEN'] + ''
    if (-not $url -or -not $token) {
        Fout 'HA_URL of HA_TOKEN is leeg. Voer dit opnieuw uit en vul ze in.'
        return
    }
    if ($waarden['MQTT_HOST'] -and -not $waarden['MQTT_USER']) {
        # Mosquitto in HA laat niemand toe zonder login; zonder gebruiker mislukt elk bericht.
        Write-Host 'Let op: MQTT_HOST staat aan, maar MQTT_USER is leeg. Mosquitto in Home Assistant wil een login;' -ForegroundColor Yellow
        Write-Host '        vul MQTT_USER en MQTT_PASSWORD in (een HA-gebruiker), of maak MQTT_HOST leeg.' -ForegroundColor Yellow
    }
    try {
        $antwoord = Invoke-RestMethod -Uri "$url/api/" -Headers @{ Authorization = "Bearer $token" } -TimeoutSec 15 -ErrorAction Stop
        Write-Host "Home Assistant antwoordt: $($antwoord.message)"
    } catch {
        $code = $null
        if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
        if ($code -eq 401) {
            Fout 'Home Assistant weigert het token (401). Maak een nieuw token en voer dit opnieuw uit.'
            return
        }
        Fout "Home Assistant op $url is niet bereikbaar vanaf deze pc: $($_.Exception.Message)"
        $door = Read-Host 'Toch doorgaan? (j/N)'
        if ($door -ne 'j') { return }
    }

    # 4. Starten of bijwerken
    Stap 'De app ophalen en starten'
    $oud = Versie
    if ($oud) { Write-Host "Nu draait versie $oud." }
    Push-Location $map
    try {
        docker compose pull
        if ($LASTEXITCODE -ne 0) { Fout 'Ophalen van de app mislukt (internet?).'; return }
        docker compose up -d
        if ($LASTEXITCODE -ne 0) { Fout 'Starten mislukt; zie de melding hierboven.'; return }
    } finally {
        Pop-Location
    }
    Write-Host 'Wachten tot de app klaar is...'
    $status = ''
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Seconds 3
        $status = (docker inspect --format '{{.State.Health.Status}}' energie-app 2>$null)
        if ($status -eq 'healthy') { break }
    }
    if ($status -ne 'healthy') {
        Fout "De app start niet goed (status: $status). Laatste regels van het logboek:"
        docker logs --tail 30 energie-app
        return
    }

    Stap 'Klaar'
    $nieuw = Versie
    if ($oud -and $nieuw -and $oud -ne $nieuw) {
        Write-Host "Bijgewerkt. Was: $oud; nu: $nieuw." -ForegroundColor Green
        Write-Host 'Wat er sindsdien anders is (en of je iets moet doen): https://github.com/eclaassens/energie-installatie/blob/main/WIJZIGINGEN.md'
    } elseif ($oud -and $oud -eq $nieuw) {
        Write-Host "Je had de nieuwste versie al: $nieuw."
    } elseif ($nieuw) {
        Write-Host "Versie: $nieuw."
    }
    Write-Host 'De app draait op http://localhost:8000 (ook na een herstart, zolang Docker Desktop meestart).' -ForegroundColor Green
    Write-Host 'De eerste keer haalt hij jaren aan meterstanden uit Home Assistant; dat duurt een paar minuten.'
    Write-Host 'Kies daarna bij Beheer > Sensoren je sensoren, vul bij Beheer > Instellingen je panelen en gascorrectie in,'
    Write-Host 'en bij Beheer > Tarieven je contract. Bijwerken: voer dezelfde regel opnieuw uit.'
    Start-Process 'http://localhost:8000'
}

Install-EnergieApp
