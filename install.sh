#!/bin/bash
set -euo pipefail

REPO="Denver13UK/SteamChatPlus-Releases"
API_URL="https://api.github.com/repos/${REPO}/releases"
EXTENSION_ASSET="SteamChatPlus-main-extension.zip"
WINDOWS_ASSET="SteamChatPlus-Windows.exe"
MACOS_ASSET="SteamChatPlus-macOS-arm64.dmg"

clear
read_menu_choice() {
    local input
    while true; do
        printf '> '
        if ! IFS= read -r input </dev/tty; then
            printf '\nCould not read input from the terminal. Please run this installer in Terminal.\n' >&2
            return 1
        fi

        case "$input" in
            1|2)
                REPLY="$input"
                return 0
                ;;
            *)
                printf 'Please enter 1 or 2.\n\n'
                ;;
        esac
    done
}

printf '%s\n\n' "Welcome to SteamChatPlus install setup"
printf '%s\n' "What would you like to do?"
printf '%s\n\n' "PRESS:"
printf '%s\n' "(1) Install App"
printf '%s\n' "(2) Install Extension"
printf '\n'
read_menu_choice
choice="$REPLY"

RELEASE_JSON="$(curl -fsSL -H "Accept: application/vnd.github+json" "$API_URL")"

asset_url() {
    local asset_name="$1"
    printf '%s' "$RELEASE_JSON" | ruby -rjson -e '
        releases = JSON.parse(STDIN.read)
        wanted = ARGV.fetch(0)
        asset = releases.flat_map { |release| release["assets"] || [] }.find { |item| item["name"] == wanted }
        abort "Could not find #{wanted} in the published GitHub releases." unless asset
        puts asset["browser_download_url"]
    ' "$asset_name"
}

download_to_downloads() {
    local name="$1"
    local url="$2"
    local downloads="$HOME/Downloads"
    mkdir -p "$downloads"
    echo "Downloading $name to Downloads..."
    curl -fL --progress-bar "$url" -o "$downloads/$name"
    echo "Saved to: $downloads/$name"
}

case "$choice" in
    1)
        printf '\n%s\n\n' "Select your platform"
        printf '%s\n' "PRESS:"
        printf '%s\n' "(1) Windows"
        printf '%s\n' "(2) macOS"
        printf '\n'
        read_menu_choice
        platform="$REPLY"

        case "$platform" in
            1)
                download_to_downloads "$WINDOWS_ASSET" "$(asset_url "$WINDOWS_ASSET")"
                echo
                echo "Run SteamChatPlus-Windows.exe on a Windows computer to install it."
                ;;
            2)
                if [[ "$(uname -m)" != "arm64" ]]; then
                    echo "The current release contains an Apple Silicon (arm64) macOS installer."
                    echo "Your Mac reports architecture: $(uname -m)"
                    exit 1
                fi

                for command_name in hdiutil ditto osascript; do
                    command -v "$command_name" >/dev/null 2>&1 || {
                        echo "Required command not found: $command_name"
                        exit 1
                    }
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

                DMG_URL="$(asset_url "$MACOS_ASSET")"
                echo "Downloading the macOS installer..."
                curl -fL --progress-bar "$DMG_URL" -o "$WORK_DIR/SteamChatPlus.dmg"

                echo "Opening installer..."
                hdiutil attach "$WORK_DIR/SteamChatPlus.dmg" -nobrowse -readonly -mountpoint "$MOUNT_POINT" >/dev/null

                SOURCE_APP="$(find "$MOUNT_POINT" -maxdepth 3 -type d -name "SteamChatPlus.app" -print -quit)"
                if [[ -z "$SOURCE_APP" ]]; then
                    echo "Could not find SteamChatPlus.app inside the downloaded DMG."
                    exit 1
                fi

                if [[ -d "/Applications" && -w "/Applications" ]]; then
                    INSTALL_DIR="/Applications"
                else
                    INSTALL_DIR="$HOME/Applications"
                    mkdir -p "$INSTALL_DIR"
                fi

                DESTINATION="$INSTALL_DIR/SteamChatPlus.app"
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
                ;;
            *)
                echo "Invalid option."
                exit 1
                ;;
        esac
        ;;
    2)
        download_to_downloads "$EXTENSION_ASSET" "$(asset_url "$EXTENSION_ASSET")"
        echo
        echo "The extension ZIP is ready in your Downloads folder."
        ;;
    *)
        echo "Invalid option."
        exit 1
        ;;
esac

echo
echo "Thank you for supporting SteamChatPlus!"
