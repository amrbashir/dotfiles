# Source powershell utilities
. "$PSScriptRoot/windows/PowerShell/Utils.ps1"

Function WingetSilentInstall {
    winget install --silent --accept-package-agreements --accept-source-agreements --source winget $args
}

function Enable-DevelopmentSettings {
    # Enable Developer Mode before creating symlinks, and enable Windows sudo.
    Start-Process -FilePath "$Env:WINDIR\System32\reg.exe" `
        -ArgumentList "import `"$PSScriptRoot\windows\Registry\Development_Settings.reg`"" `
        -Verb RunAs -WindowStyle Hidden -Wait
}

function Install-GitAndScoop {
    WingetSilentInstall --id Git.Git
    Add-ToPATH "$Env:SYSTEMDRIVE\Program Files\Git\bin"

    Update-PATH

    # Install Scoop
    Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression

    Update-PATH

    # Add Scoop buckets
    scoop bucket add extras
    scoop bucket add nerd-fonts
    scoop bucket add amrbashir https://github.com/amrbashir/scoop-bucket
    scoop bucket add kunobi https://github.com/kunobi-ninja/scoop-kunobi
    scoop bucket add psmux https://github.com/psmux/scoop-psmux
}

function Install-ScoopApps {
    # Symlink configs that are needed before installing from scoop
    New-ConfigSymlink -Path "$PSScriptRoot\windows\AltSnap.ini" -ToDir "$HOME\scoop\persist\altsnap\" -ToFile "AltSnap.ini"
    New-ConfigSymlink -Path "$PSScriptRoot\windows\trafficmonitor-lite\config.ini" -ToDir "$HOME\scoop\persist\trafficmonitor-lite\" -ToFile "config.ini"

    # Install scoop apps
    scoop install 7zip
    scoop install uutils-coreutils starship bat ripgrep fd neovim eza zoxide fzf nircmd jq psmux/psmux
    scoop install main/python mise gh cmake ninja nsis inno-setup taplo kache amrbashir/winspy just
    scoop install yubioath bitwarden-cli
    scoop install vicinae g-helper qbittorrent everything everything-cli mailspring ds4windows inkscape zulip
    scoop install komorebi komorebi-switcher autohotkey trafficmonitor-lite altsnap windhawk translucenttb tailscale
    scoop install FiraCode FiraCode-NF
    scoop install PSReadLine posh-git PSFzf
}

function Install-WingetApps {
    WingetSilentInstall --id Bitwarden.Bitwarden
    WingetSilentInstall --id Zen-Team.Zen-Browser
    WingetSilentInstall --id Starpine.Screenbox
    WingetSilentInstall --id Discord.Discord
    WingetSilentInstall --id Microsoft.VisualStudioCode
    WingetSilentInstall --id Valve.Steam
    WingetSilentInstall --id Nefarius.HidHide
    WingetSilentInstall --id Microsoft.PowerShell
    WingetSilentInstall --id Google.AndroidStudio
    WingetSilentInstall --id Docker.DockerDesktop
    WingetSilentInstall --id Microsoft.DotNet.DesktopRuntime.8

    Update-PATH
}

function Install-WslDebian {
    wsl --update
    wsl --install debian --no-launch
}

function Install-Rust {
    Invoke-RestMethod -Uri https://win.rustup.rs/x86_64 -Out "$Env:TEMP/rustup-init.exe"
    &"$Env:TEMP/rustup-init.exe"

    Update-PATH

    # Configure Cargo caching
    kache init --yes --no-shell
}

function Install-NodeJs {
    mise use --global node
    mise use --global "npm:corepack"

    Update-PATH
}

function Set-StartupApps {
    Add-StartupApp keybindings "$HOME\scoop\apps\autohotkey\current\v2\AutoHotkey64.exe" "`"$PSScriptRoot\windows\keybindings.ahk`""
    Add-StartupApp Everything "$HOME\scoop\apps\everything\current\everything.exe" "-startup"
    Add-StartupApp Mailspring "$HOME\scoop\apps\mailspring\current\mailspring.exe" "--background"
    Add-StartupApp komorebi "$HOME\scoop\apps\nircmd\current\nircmd.exe" "elevate `"$HOME\scoop\apps\komorebi\current\komorebic-no-console.exe`" start --config `"$PSScriptRoot\windows\komorebi.json`""
    Add-StartupApp TrafficMonitor "$HOME\scoop\apps\trafficmonitor-lite\current\TrafficMonitor.exe"
    Add-StartupApp AltSnap "$HOME\scoop\apps\altsnap\current\AltSnap.exe" "-elevate"
    Add-StartupApp Windhawk "$HOME\scoop\apps\nircmd\current\nircmd.exe" "elevate `"$HOME\scoop\apps\windhawk\current\windhawk.exe`" -tray-only"
    Add-StartupApp TranslucentTB "$HOME\scoop\apps\translucenttb\current\TranslucentTB.exe"
    Add-StartupApp komorebi-switcher "$HOME\scoop\apps\komorebi-switcher\current\komorebi-switcher.exe"
    Add-StartupApp Tailscale "$HOME\scoop\apps\tailscale\current\tailscale-ipn.exe"
    Add-StartupApp Vicinae "$HOME\scoop\apps\vicinae\current\bin\vicinae-server.exe"
}

function New-ConfigLinks {
    New-ConfigSymlink -Path "$PSScriptRoot\windows\PowerShell\Microsoft.PowerShell_profile.ps1" -ToDir "$HOME\Documents\PowerShell" -ToFile "Microsoft.PowerShell_profile.ps1"
    New-ConfigSymlink -Path "$PSScriptRoot\windows\.gitconfig" -ToDir "$HOME" -ToFile ".gitconfig"
    New-ConfigSymlink -Path "$PSScriptRoot\shared\starship.toml" -ToDir "$HOME\.config" -ToFile "starship.toml"
    New-ConfigSymlink -Path "$PSScriptRoot\windows\Windows Terminal\settings.json" -ToDir "$Env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState" -ToFile "settings.json"
    New-ConfigSymlink -Path "$PSScriptRoot\windows\Windhawk-Mods" -ToDir "$HOME\scoop\persist\windhawk\AppData\Engine" -ToFile "Mods"
    New-ConfigSymlink -Path "$PSScriptRoot\windows\.tmux.conf" -ToDir "$HOME" -ToFile ".tmux.conf"
    New-ConfigSymlink -Path "$PSScriptRoot\shared\ssh_config" -ToDir "$HOME\.ssh" -ToFile "config"
}

function Import-RegistrySettings {
    Get-ChildItem -Path "$PSScriptRoot\windows\Registry\*.reg" | ForEach-Object {
        & "$Env:WINDIR\System32\sudo.exe" --inline reg.exe import $_.FullName
    }
}

function Enable-VirtualizationFeatures {
    & "$Env:WINDIR\System32\sudo.exe" --inline dism.exe /Online /Enable-Feature /FeatureName:Microsoft-Hyper-V-All /All /NoRestart
    & "$Env:WINDIR\System32\sudo.exe" --inline dism.exe /Online /Enable-Feature /FeatureName:Containers-DisposableClientVM /All /NoRestart

    Write-Host 'Restart Windows to finish enabling Hyper-V and Windows Sandbox.'
}

function Add-BootstrapPaths {
    Add-ToPATH "$PSScriptRoot\windows\scripts"
    Add-ToPATH "$PSScriptRoot\shared\scripts"
}

Write-Host @'
[0] Run all
[1] Enable Developer Mode, sudo, and long paths
[2] Install Git and set up Scoop
[3] Install Scoop apps
[4] Install winget apps
[5] Install Debian in WSL
[6] Install Rust and configure Cargo caching
[7] Install Node.js
[8] Configure startup apps
[9] Link configuration files
[10] Apply registry settings
[11] Enable Hyper-V and Windows Sandbox
[12] Extend PATH
'@

while ($true) {
    $choice = Read-Host 'Choose a step'
    if ($null -eq $choice) {
        Write-Error 'No step selected.'
        exit 1
    }

    $stepNumber = 0
    if ([int]::TryParse($choice, [ref]$stepNumber) -and
        $stepNumber -ge 0 -and $stepNumber -le 12) {
        break
    }

    Write-Host 'Enter a number from 0 to 12.'
}

switch ($stepNumber) {
    0 {
        Enable-DevelopmentSettings
        Install-GitAndScoop
        Install-ScoopApps
        Install-WingetApps
        Install-WslDebian
        Install-Rust
        Install-NodeJs
        Set-StartupApps
        New-ConfigLinks
        Import-RegistrySettings
        Enable-VirtualizationFeatures
        Add-BootstrapPaths
    }
    1 { Enable-DevelopmentSettings }
    2 { Install-GitAndScoop }
    3 { Install-ScoopApps }
    4 { Install-WingetApps }
    5 { Install-WslDebian }
    6 { Install-Rust }
    7 { Install-NodeJs }
    8 { Set-StartupApps }
    9 { New-ConfigLinks }
    10 { Import-RegistrySettings }
    11 { Enable-VirtualizationFeatures }
    12 { Add-BootstrapPaths }
}
