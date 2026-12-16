#!/bin/bash
set -euo pipefail

REPO="Denver13UK/SteamChatPlus-Releases"
APP_NAME="SteamChatPlus.app"
API_URL="https://api.github.com/repos/${REPO}/releases/latest"

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "This installer is for macOS. Use install.ps1 on Windows."
    exit 1
fi

for command_name in curl ruby hdiutil ditto; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "Required command not found: $command_name"
        exit 1
    fi
done

WORK_DIR="$(mktemp -d)"
MOUNT_POINT="$WORK_DIR/mount"
mkdir -p "$MOUNT_POINT"

cleanup() {
    if mount | grep -Fq "$MOUNT_POINT"; then
        hdiutil detach "$MOUNT_POINT" -quiet || true
    fi
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT

echo "Checking the latest SteamChatPlus release..."
RELEASE_JSON="$(curl -fsSL -H "Accept: application/vnd.github+json" "$API_URL")"

DMG_URL="$(printf '%s' "$RELEASE_JSON" | ruby -rjson -e '
    release = JSON.parse(STDIN.read)
    asset = (release["assets"] || []).find { |item| item["name"].downcase.end_with?(".dmg") }
    abort "No .dmg installer found in the latest GitHub release." unless asset
    puts asset["browser_download_url"]
')"

echo "Downloading the latest macOS installer..."
curl -fL --progress-bar "$DMG_URL" -o "$WORK_DIR/SteamChatPlus.dmg"

echo "Opening installer..."
hdiutil attach "$WORK_DIR/SteamChatPlus.dmg" -nobrowse -readonly -mountpoint "$MOUNT_POINT" >/dev/null

SOURCE_APP="$(find "$MOUNT_POINT" -maxdepth 3 -type d -name "$APP_NAME" -print -quit)"
if [[ -z "$SOURCE_APP" ]]; then
    echo "Could not find $APP_NAME inside the downloaded DMG."
    exit 1
fi

if [[ -d "/Applications" && -w "/Applications" ]]; then
    INSTALL_DIR="/Applications"
else
    INSTALL_DIR="$HOME/Applications"
    mkdir -p "$INSTALL_DIR"
fi

DESTINATION="$INSTALL_DIR/$APP_NAME"
STAGED_APP="$INSTALL_DIR/.SteamChatPlus-installing.app"
BACKUP_APP="$INSTALL_DIR/.SteamChatPlus-previous.app"

echo "Installing SteamChatPlus to $INSTALL_DIR..."
osascript -e 'tell application "SteamChatPlus" to quit' >/dev/null 2>&1 || true
rm -rf "$STAGED_APP" "$BACKUP_APP"
ditto "$SOURCE_APP" "$STAGED_APP"

if [[ -d "$DESTINATION" ]]; then
    mv "$DESTINATION" "$BACKUP_APP"
fi

if mv "$STAGED_APP" "$DESTINATION"; then
    rm -rf "$BACKUP_APP"
else
    [[ ! -d "$BACKUP_APP" ]] || mv "$BACKUP_APP" "$DESTINATION"
    echo "Installation failed; restored the previous app if one existed."
    exit 1
fi

echo
echo "SteamChatPlus is installed/updated!"
echo "Open it from your Applications folder."
