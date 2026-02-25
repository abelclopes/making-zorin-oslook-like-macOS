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
