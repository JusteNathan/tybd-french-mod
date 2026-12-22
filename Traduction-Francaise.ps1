# Installateur / desinstallateur de la traduction francaise de Thank You Bus Driver (Windows).
# Usage : Traduction-Francaise.bat [install|uninstall|status] [--path DOSSIER_PAKS]
# Sans argument : menu interactif.
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ModDir    = Join-Path $ScriptDir 'mod'
$ModFiles  = @(
    'ThankYouBusDriver_French_P.pak',
    'ThankYouBusDriver_French_P.utoc',
    'ThankYouBusDriver_French_P.ucas'
)
$GameRel   = 'steamapps\common\Thank You Bus Driver\ThankYouBusDriver\Content\Paks'

function Say([string]$Text) { Write-Host $Text }
function Err([string]$Text) { [Console]::Error.WriteLine($Text) }

function Find-Game {
    $roots = New-Object System.Collections.Generic.List[string]
    foreach ($key in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam')) {
        if (Test-Path $key) {
            $props = Get-ItemProperty $key
            if ($props.SteamPath)   { $roots.Add($props.SteamPath) }
            if ($props.InstallPath) { $roots.Add($props.InstallPath) }
        }
    }
    foreach ($var in @('ProgramFiles(x86)', 'ProgramFiles')) {
        $base = [Environment]::GetEnvironmentVariable($var)
        if ($base) { $roots.Add((Join-Path $base 'Steam')) }
    }

    $libraries = New-Object System.Collections.Generic.List[string]
    foreach ($root in $roots) {
        if ($libraries -notcontains $root) { $libraries.Add($root) }
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($line in Get-Content -LiteralPath $vdf) {
                if ($line -match '"path"\s+"([^"]+)"') {
                    $lib = $Matches[1].Replace('\\', '\')
                    if ($libraries -notcontains $lib) { $libraries.Add($lib) }
                }
            }
        }
    }

    foreach ($lib in $libraries) {
        $candidate = Join-Path $lib $GameRel
        if (Test-Path -LiteralPath $candidate -PathType Container) { return $candidate }
    }
    return $null
}

function Resolve-Paks([string]$Custom) {
    if ($Custom) { return $Custom }
    return (Find-Game)
}

function Test-Payload {
    foreach ($f in $ModFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $ModDir $f) -PathType Leaf)) {
            Err "Fichier du mod manquant : $(Join-Path $ModDir $f)"
            return $false
        }
    }
    return $true
}

function Test-GameRunning {
    $proc = Get-Process -Name 'ThankYouBusDriver-Win64-Shipping' -ErrorAction SilentlyContinue
    return ($null -ne $proc)
}

function Test-SameFile([string]$A, [string]$B) {
    $ha = (Get-FileHash -LiteralPath $A -Algorithm SHA256).Hash
    $hb = (Get-FileHash -LiteralPath $B -Algorithm SHA256).Hash
    return ($ha -eq $hb)
}

function Do-Install([string]$Paks) {
    if (-not (Test-Payload)) { return $false }
    if (Test-GameRunning) {
        Err "Le jeu est lance. Ferme Thank You Bus Driver puis relance l'installation."
        return $false
    }
    if (-not (Test-Path -LiteralPath $Paks -PathType Container)) {
        Err "Dossier introuvable : $Paks"
        return $false
    }
    $spanish = Get-ChildItem -LiteralPath $Paks -Filter 'ThankYouBusDriver_Spanish_*' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($spanish) {
        Err "Le mod espagnol est installe dans ce dossier (ThankYouBusDriver_Spanish_*)."
        Err "Desinstalle-le d'abord : les deux mods ne peuvent pas cohabiter."
        return $false
    }
    foreach ($f in $ModFiles) {
        $src = Join-Path $ModDir $f
        $dst = Join-Path $Paks $f
        try {
            Copy-Item -LiteralPath $src -Destination $dst -Force
        } catch {
            Err "Copie impossible : $f ($($_.Exception.Message))"
            return $false
        }
        if (-not (Test-SameFile $src $dst)) {
            Err "Verification echouee apres copie : $f"
            return $false
        }
    }
    Say "Traduction francaise installee dans : $Paks"
    Say "Lance le jeu : les textes doivent etre en francais."
    return $true
}

function Do-Uninstall([string]$Paks) {
    if (Test-GameRunning) {
        Err "Le jeu est lance. Ferme Thank You Bus Driver puis relance la desinstallation."
        return $false
    }
    if (-not (Test-Path -LiteralPath $Paks -PathType Container)) {
        Err "Dossier introuvable : $Paks"
        return $false
    }
    $removed = 0
    foreach ($f in $ModFiles) {
        $target = Join-Path $Paks $f
        if (Test-Path -LiteralPath $target -PathType Leaf) {
            Remove-Item -LiteralPath $target -Force
            $removed++
        }
    }
    if ($removed -eq 0) {
        Say "Rien a desinstaller : la traduction n'est pas installee dans $Paks"
    } else {
        Say "Traduction francaise desinstallee ($removed fichier(s) supprime(s))."
        Say "Le jeu est revenu a l'anglais."
    }
    return $true
}

function Do-Status([string]$Paks) {
    if (-not (Test-Path -LiteralPath $Paks -PathType Container)) {
        Err "Dossier introuvable : $Paks"
        return $false
    }
    Say "Dossier : $Paks"
    foreach ($f in $ModFiles) {
        $target = Join-Path $Paks $f
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
            $state = 'absent'
        } elseif (Test-SameFile (Join-Path $ModDir $f) $target) {
            $state = 'installe (identique au mod)'
        } else {
            $state = 'present mais different du mod (jeu mis a jour ?)'
        }
        Say ("  {0,-40} {1}" -f $f, $state)
    }
    return $true
}

function Show-Usage {
    Say "Usage : Traduction-Francaise.bat [install|uninstall|status] [--path DOSSIER_PAKS]"
    Say "Sans argument : menu interactif."
    Say "DOSSIER_PAKS = ...\ThankYouBusDriver\Content\Paks (detecte automatiquement sinon)."
}

$action = ''
$customPath = ''
$i = 0
while ($i -lt $args.Count) {
    $a = [string]$args[$i]
    switch ($a) {
        'install'   { $action = $a }
        'uninstall' { $action = $a }
        'status'    { $action = $a }
        '--path' {
            $i++
            if ($i -ge $args.Count) { Err "--path attend un dossier"; exit 2 }
            $customPath = [string]$args[$i]
        }
        default { Err "Option inconnue : $a"; Show-Usage; exit 2 }
    }
    $i++
}

$paks = Resolve-Paks $customPath
if (-not $paks) {
    if ($action) {
        Err "Jeu introuvable automatiquement. Relance avec --path DOSSIER_PAKS."
        exit 1
    }
    Err "Jeu introuvable automatiquement."
    $customPath = Read-Host "Chemin du dossier Paks"
    $paks = Resolve-Paks $customPath
    if (-not $paks -or -not (Test-Path -LiteralPath $paks -PathType Container)) {
        Err "Dossier invalide."
        exit 1
    }
}

if (-not $action) {
    Say "=== Thank You Bus Driver - traduction francaise ==="
    Say "Dossier : $paks"
    Say "  1) Installer"
    Say "  2) Desinstaller"
    Say "  3) Etat"
    $choice = Read-Host "Choix [1-3]"
    switch ($choice) {
        '1' { $action = 'install' }
        '2' { $action = 'uninstall' }
        '3' { $action = 'status' }
        default { Err "Choix invalide."; exit 2 }
    }
}

switch ($action) {
    'install'   { if (-not (Do-Install $paks))   { exit 1 } }
    'uninstall' { if (-not (Do-Uninstall $paks)) { exit 1 } }
    'status'    { if (-not (Do-Status $paks))    { exit 1 } }
}
exit 0
