#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}$1${NC}"
}

log_warn() {
    echo -e "${YELLOW}$1${NC}"
}

log_error() {
    echo -e "${RED}$1${NC}"
}

safe_gsettings_set() {
    local schema="$1"
    local key="$2"
    local value="$3"

    if gsettings writable "$schema" "$key" >/dev/null 2>&1; then
        gsettings set "$schema" "$key" "$value"
    else
        log_warn "Skipping unsupported setting: ${schema} ${key}"
    fi
}

extension_installed() {
    local uuid="$1"
    gnome-extensions list 2>/dev/null | grep -Fxq "$uuid"
}

install_remote_extension() {
    local uuid="$1"

    if extension_installed "$uuid"; then
        log_info "Extension already installed: ${uuid}"
        return 0
    fi

    if command -v gdbus >/dev/null 2>&1; then
        gdbus call --session \
            --dest org.gnome.Shell \
            --object-path /org/gnome/Shell \
            --method org.gnome.Shell.Extensions.InstallRemoteExtension \
            "$uuid" >/dev/null 2>&1 || {
            log_warn "Could not install extension automatically: ${uuid}"
            return 1
        }
    else
        log_warn "gdbus not available; cannot auto-install extension: ${uuid}"
        return 1
    fi
}

enable_extension_if_available() {
    local uuid="$1"
    if extension_installed "$uuid"; then
        gnome-extensions enable "$uuid" >/dev/null 2>&1 || log_warn "Could not enable extension: ${uuid}"
    else
        log_warn "Extension not installed, skipping enable: ${uuid}"
    fi
}

pick_first_existing_theme() {
    local base_dir="$1"
    shift
    local candidate

    for candidate in "$@"; do
        if [ -d "${base_dir}/${candidate}" ]; then
            echo "$candidate"
            return 0
        fi
    done

    local discovered
    discovered=$(find "$base_dir" -maxdepth 1 -mindepth 1 -type d -name 'WhiteSur*' -printf '%f\n' 2>/dev/null | sort | head -n 1)
    if [ -n "$discovered" ]; then
        echo "$discovered"
        return 0
    fi

    return 1
}

ensure_xkb_option() {
    local option="$1"
    local current
    current=$(gsettings get org.gnome.desktop.input-sources xkb-options 2>/dev/null || echo "@as []")

    if printf '%s' "$current" | grep -Fq "$option"; then
        return 0
    fi

    local updated
    updated=$(python3 - "$current" "$option" <<'PY'
import ast
import sys

raw = sys.argv[1].strip()
opt = sys.argv[2]

if raw.startswith('@as '):
    raw = raw[4:].strip()

try:
    data = ast.literal_eval(raw)
    if not isinstance(data, list):
        data = []
except Exception:
    data = []

if opt not in data:
    data.append(opt)

print("[" + ", ".join("'{}'".format(x) for x in data) + "]")
PY
)

    gsettings set org.gnome.desktop.input-sources xkb-options "$updated"
}

download_github_repo() {
    local repo="$1"
    local target_dir="$2"
    local tmp_zip
    tmp_zip="/tmp/${target_dir}.zip"

    rm -rf "/tmp/${target_dir}" "$tmp_zip"

    if curl -fsSL "https://codeload.github.com/${repo}/zip/refs/heads/main" -o "$tmp_zip" 2>/dev/null; then
        :
    elif curl -fsSL "https://codeload.github.com/${repo}/zip/refs/heads/master" -o "$tmp_zip" 2>/dev/null; then
        :
    else
        log_error "Could not download ${repo} from GitHub."
        return 1
    fi

    unzip -q "$tmp_zip" -d /tmp
    local extracted
    extracted=$(find /tmp -maxdepth 1 -type d -name "${target_dir}-*" | head -n 1)

    if [ -z "$extracted" ]; then
        log_error "Could not extract ${repo} archive."
        return 1
    fi

    mv "$extracted" "/tmp/${target_dir}"
    rm -f "$tmp_zip"
}

preflight_checks() {
    if ! command -v gsettings >/dev/null 2>&1; then
        log_error "gsettings is required but was not found."
        exit 1
    fi

    if ! command -v gnome-extensions >/dev/null 2>&1; then
        log_warn "gnome-extensions not found yet. It will be installed with dependencies if needed."
    fi

    if [ "${XDG_CURRENT_DESKTOP}" != "GNOME" ] && [[ "${XDG_CURRENT_DESKTOP}" != *"GNOME"* ]]; then
        log_warn "GNOME desktop not detected. Some steps may fail on non-GNOME sessions."
    fi
}

print_banner() {
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}  Zorin OS -> macOS Transformation Script${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${RED}WARNING: This will modify system themes and settings.${NC}"
    echo -e "Please ensure you have a ${GREEN}Timeshift Snapshot${NC} created."
}

cleanup_temp() {
    rm -rf /tmp/WhiteSur-gtk-theme
    rm -rf /tmp/WhiteSur-icon-theme
    rm -rf /tmp/WhiteSur-cursors
}
