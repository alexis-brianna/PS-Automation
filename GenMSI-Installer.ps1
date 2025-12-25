###
# .SYNOPSIS
#       Generic MSI installer script for automated deployment.
#
# .DESCRIPTION
#       Installs one or more enterprise applications using a mapped installer
#       definition (URL + filename) when ran as an Administrator. 
#       Designed for silent, all-user installs.
#
# .NOTES
#       Author: Alexis Chaffin
#       Enhanced: 2025
###

param (
    [Parameter(Mandatory)]
    [string[]]$App
)

$BaseInstallerPath = "C:\Installers"

# ---------------- INSTALLER MAP ----------------

$InstallerMap = @{
    RingCentral = @{
        Url      = "https://app.ringcentral.com/download/squirrel-windows/RingCentral-Setup.msi"
        FileName = "RingCentral.msi"
    }
    Chrome = @{
        Url      = "https://dl.google.com/tag/s/appguid%3D%7B8A69D345-D564-463C-AFF1-A69D9E530F96%7D%26iid%3D%7B00000000-0000-0000-0000-000000000000%7D%26lang%3Den%26browser%3D3%26usagestats%3D0%26appname%3DGoogle%2520Chrome%26needsadmin%3Dtrue/dl/chrome/install/googlechromestandaloneenterprise64.msi"
        FileName = "ChromeEnterprise.msi"
    }
    Zoom = @{
        Url      = "https://zoom.us/client/latest/ZoomInstallerFull.msi"
        FileName = "Zoom.msi"
    }
}

# ---------------- FUNCTIONS ----------------

function Install-MSI {
    param (
        [string]$Name,
        [string]$Url,
        [string]$FileName
    )

    $AppPath = Join-Path $BaseInstallerPath $Name
    $MsiPath = Join-Path $AppPath $FileName

    Write-Host "`n=== Installing $Name ==="

    if (-not (Test-Path $AppPath)) {
        New-Item -ItemType Directory -Path $AppPath -Force | Out-Null
    }

    if (-not (Test-Path $MsiPath)) {
        Write-Host "Downloading installer..."
        Invoke-WebRequest -Uri $Url -OutFile $MsiPath
    } else {
        Write-Host "Installer already exists, skipping download."
    }

    Write-Host "Running silent install..."
    Start-Process msiexec.exe `
        -ArgumentList "/i `"$MsiPath`" /qn /norestart" `
        -Wait `
        -NoNewWindow

    Write-Host "$Name installation complete."
}

# ---------------- EXECUTION ----------------

foreach ($AppName in $App) {
    if (-not $InstallerMap.ContainsKey($AppName)) {
        Write-Warning "Unknown application: $AppName"
        continue
    }

    $Installer = $InstallerMap[$AppName]
    Install-MSI -Name $AppName -Url $Installer.Url -FileName $Installer.FileName
}
