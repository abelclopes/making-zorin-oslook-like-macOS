#!/bin/bash

install_theme_assets() {
    log_info "[2/7] Downloading WhiteSur GTK Theme..."
    cd /tmp
    download_github_repo "vinceliuice/WhiteSur-gtk-theme" "WhiteSur-gtk-theme"

    log_info "[3/7] Installing WhiteSur Theme..."
    cd /tmp/WhiteSur-gtk-theme
    ./install.sh -o normal --shell -i apple

    log_info "[4/7] Installing Icons and Cursors..."
    cd /tmp
    download_github_repo "vinceliuice/WhiteSur-icon-theme" "WhiteSur-icon-theme"
    cd /tmp/WhiteSur-icon-theme
    ./install.sh

    cd /tmp
    download_github_repo "vinceliuice/WhiteSur-cursors" "WhiteSur-cursors"
    cd /tmp/WhiteSur-cursors
    ./install.sh
}

install_login_theme_assets() {
    log_info "Installing WhiteSur assets for LightDM..."

    cd /tmp
    download_github_repo "vinceliuice/WhiteSur-gtk-theme" "WhiteSur-gtk-theme"
    cd /tmp/WhiteSur-gtk-theme
    sudo ./install.sh -d /usr/share/themes -o normal

    cd /tmp
    download_github_repo "vinceliuice/WhiteSur-icon-theme" "WhiteSur-icon-theme"
    cd /tmp/WhiteSur-icon-theme
    sudo ./install.sh -d /usr/share/icons

    cd /tmp
    download_github_repo "vinceliuice/WhiteSur-cursors" "WhiteSur-cursors"
    cd /tmp/WhiteSur-cursors
    sudo ./install.sh -d /usr/share/icons
}

detect_installed_theme_names() {
    local mode="${APPEARANCE_MODE:-light}"

    if [ "$mode" = "dark" ]; then
        GTK_THEME_NAME=$(pick_first_existing_theme "$HOME/.themes" "WhiteSur-Dark" "WhiteSur-dark" "WhiteSur") || GTK_THEME_NAME="WhiteSur"
        ICON_THEME_NAME=$(pick_first_existing_theme "$HOME/.icons" "WhiteSur-dark" "WhiteSur") || ICON_THEME_NAME="WhiteSur"
    else
        GTK_THEME_NAME=$(pick_first_existing_theme "$HOME/.themes" "WhiteSur-Light" "WhiteSur" "WhiteSur-light") || GTK_THEME_NAME="WhiteSur"
        ICON_THEME_NAME=$(pick_first_existing_theme "$HOME/.icons" "WhiteSur" "WhiteSur-light" "WhiteSur-dark") || ICON_THEME_NAME="WhiteSur"
    fi

    CURSOR_THEME_NAME=$(pick_first_existing_theme "$HOME/.icons" "WhiteSur-cursors" "WhiteSur-cursor") || CURSOR_THEME_NAME="WhiteSur"
}

detect_login_theme_names() {
    local mode="${APPEARANCE_MODE:-light}"

    if [ "$mode" = "dark" ]; then
        LOGIN_GTK_THEME_NAME=$(pick_first_existing_theme "/usr/share/themes" "WhiteSur-Dark" "WhiteSur-dark" "WhiteSur") || LOGIN_GTK_THEME_NAME="WhiteSur"
        LOGIN_ICON_THEME_NAME=$(pick_first_existing_theme "/usr/share/icons" "WhiteSur-dark" "WhiteSur") || LOGIN_ICON_THEME_NAME="WhiteSur"
    else
        LOGIN_GTK_THEME_NAME=$(pick_first_existing_theme "/usr/share/themes" "WhiteSur-Light" "WhiteSur" "WhiteSur-light") || LOGIN_GTK_THEME_NAME="WhiteSur"
        LOGIN_ICON_THEME_NAME=$(pick_first_existing_theme "/usr/share/icons" "WhiteSur" "WhiteSur-light" "WhiteSur-dark") || LOGIN_ICON_THEME_NAME="WhiteSur"
    fi

    LOGIN_CURSOR_THEME_NAME=$(pick_first_existing_theme "/usr/share/icons" "WhiteSur-cursors" "WhiteSur-cursor") || LOGIN_CURSOR_THEME_NAME="WhiteSur"
}

configure_lightdm_greeter() {
    local config_file="/etc/lightdm/lightdm-gtk-greeter.conf"
    local backup_file="${config_file}.bak"
    local font_name="${LOGIN_FONT_NAME:-SF Pro Display 11}"

    if [ ! -f "$config_file" ]; then
        log_warn "LightDM GTK greeter config not found: ${config_file}"
        return 1
    fi

    if [ ! -f "$backup_file" ]; then
        sudo cp "$config_file" "$backup_file"
        log_info "Backup created at ${backup_file}"
    fi

    sudo python3 - "$config_file" "$LOGIN_GTK_THEME_NAME" "$LOGIN_ICON_THEME_NAME" "$LOGIN_CURSOR_THEME_NAME" "$font_name" "${LOGIN_BACKGROUND:-}" <<'PY'
import configparser
import sys

config_path, theme, icons, cursor, font, background = sys.argv[1:]

parser = configparser.RawConfigParser()
parser.read(config_path)

if "greeter" not in parser:
    parser["greeter"] = {}

greeter = parser["greeter"]
greeter["theme-name"] = theme
greeter["icon-theme-name"] = icons
greeter["cursor-theme-name"] = cursor
greeter["font-name"] = font
greeter["indicators"] = "~host;~spacer;~clock;~spacer;~language;~session;~power"
greeter["clock-format"] = "%a, %b %d  %H:%M"

if background:
    greeter["background"] = background

with open(config_path, "w", encoding="utf-8") as handle:
    parser.write(handle)
PY

    log_info "LightDM greeter configured with theme ${LOGIN_GTK_THEME_NAME}."

    if [ -n "${LOGIN_BACKGROUND:-}" ]; then
        log_info "Login background set to ${LOGIN_BACKGROUND}"
    else
        log_warn "LOGIN_BACKGROUND not set. Keeping existing LightDM background."
    fi
}

setup_login_screen_theme() {
    install_login_theme_assets
    detect_login_theme_names
    configure_lightdm_greeter
}
