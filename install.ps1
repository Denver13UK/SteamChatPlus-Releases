# SteamChatPlus interactive installer for Windows
$ErrorActionPreference = "Stop"

$Repo = "Denver13UK/SteamChatPlus-Releases"
$ApiUrl = "https://api.github.com/repos/$Repo/releases"
$ExtensionAsset = "SteamChatPlus-main-extension.zip"
$WindowsAsset = "SteamChatPlus-Windows.exe"
$Downloads = Join-Path $HOME "Downloads"

Clear-Host
Write-Host "Welcome to SteamChatPlus install setup"
Write-Host ""
Write-Host "What would you like to do?"
Write-Host ""
Write-Host "PRESS:"
Write-Host ""
Write-Host "(1) Install App"
Write-Host "(2) Install Extension"
Write-Host ""

do {
    $Choice = Read-Host "> "
    if ($Choice -notin @("1", "2")) {
        Write-Host "Please enter 1 or 2."
    }
} while ($Choice -notin @("1", "2"))

$Releases = Invoke-RestMethod -Uri $ApiUrl -Headers @{ Accept = "application/vnd.github+json" }

function Get-ReleaseAssetUrl {
    param([Parameter(Mandatory = $true)][string]$AssetName)

    foreach ($Release in $Releases) {
        $Asset = $Release.assets | Where-Object { $_.name -eq $AssetName } | Select-Object -First 1
        if ($null -ne $Asset) {
            return $Asset.browser_download_url
        }
    }

    throw "Could not find $AssetName in the published GitHub releases."
}

function Save-ReleaseAsset {
    param(
        [Parameter(Mandatory = $true)][string]$AssetName,
        [Parameter(Mandatory = $true)][string]$Url
    )

    New-Item -ItemType Directory -Force -Path $Downloads | Out-Null
    $Destination = Join-Path $Downloads $AssetName
    Write-Host "Downloading $AssetName to Downloads..."
    Invoke-WebRequest -Uri $Url -OutFile $Destination
    Write-Host "Saved to: $Destination"
    return $Destination
}

if ($Choice -eq "1") {
    $Url = Get-ReleaseAssetUrl -AssetName $WindowsAsset
    $Installer = Save-ReleaseAsset -AssetName $WindowsAsset -Url $Url
    Write-Host ""
    Write-Host "Starting the SteamChatPlus installer..."
    $Process = Start-Process -FilePath $Installer -Wait -PassThru
    if ($Process.ExitCode -ne 0) {
        throw "The installer exited with code $($Process.ExitCode)."
    }
}
else {
    $Url = Get-ReleaseAssetUrl -AssetName $ExtensionAsset
    Save-ReleaseAsset -AssetName $ExtensionAsset -Url $Url | Out-Null
    Write-Host ""
    Write-Host "The extension ZIP is ready in your Downloads folder."
}

Write-Host ""
Write-Host "Thank you for supporting SteamChatPlus!"
