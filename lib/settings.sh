#!/bin/bash

apply_window_and_theme_settings() {
    local mode="${APPEARANCE_MODE:-light}"

    safe_gsettings_set org.gnome.desktop.wm.preferences button-layout "'close,minimize,maximize:'"

    safe_gsettings_set org.gnome.desktop.interface gtk-theme "'${GTK_THEME_NAME}'"
    safe_gsettings_set org.gnome.desktop.interface icon-theme "'${ICON_THEME_NAME}'"
    safe_gsettings_set org.gnome.desktop.interface cursor-theme "'${CURSOR_THEME_NAME}'"
    safe_gsettings_set org.gnome.shell.extensions.user-theme name "'${GTK_THEME_NAME}'"

    if [ "$mode" = "dark" ]; then
        safe_gsettings_set org.gnome.desktop.interface color-scheme "'prefer-dark'"
    else
        safe_gsettings_set org.gnome.desktop.interface color-scheme "'default'"
    fi
}

apply_dash_to_dock_settings() {
    safe_gsettings_set org.gnome.shell.extensions.dash-to-dock dock-position "'BOTTOM'"
    safe_gsettings_set org.gnome.shell.extensions.dash-to-dock extend-height "false"
    safe_gsettings_set org.gnome.shell.extensions.dash-to-dock dock-fixed "false"
    safe_gsettings_set org.gnome.shell.extensions.dash-to-dock intellihide "true"
    safe_gsettings_set org.gnome.shell.extensions.dash-to-dock intellihide-mode "'FOCUS_APPLICATION_WINDOWS'"
    safe_gsettings_set org.gnome.shell.extensions.dash-to-dock background-opacity "0.9"
    safe_gsettings_set org.gnome.shell.extensions.dash-to-dock dash-max-icon-size "48"
    safe_gsettings_set org.gnome.shell.extensions.dash-to-dock show-apps-at-top "false"
}

apply_zorin_taskbar_settings() {
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar panel-position "'BOTTOM'"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar intellihide "true"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar intellihide-behaviour "'FOCUSED_WINDOWS'"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar intellihide-hide-from-windows "true"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar intellihide-use-pointer "true"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar intellihide-revealed-hover "true"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar intellihide-use-pressure "false"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar intellihide-show-in-fullscreen "true"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar show-showdesktop-icon "false"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar show-showdesktop-hover "false"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar peek-mode "false"
    safe_gsettings_set org.gnome.shell.extensions.zorin-taskbar panel-size "44"
}

apply_keyboard_settings() {
    safe_gsettings_set org.gnome.desktop.input-sources sources "[('xkb', 'us+mac')]"
    ensure_xkb_option "ctrl:swap_lwin_lctl"
    ensure_xkb_option "ctrl:swap_rwin_rctl"
}

disable_zorin_default_dock() {
    safe_gsettings_set org.zorin-os.appearance dock-enabled "false"
}

apply_macos_like_settings() {
    log_info "[6/7] Configuring System Settings..."
    apply_window_and_theme_settings
    apply_dash_to_dock_settings
    apply_zorin_taskbar_settings
    apply_keyboard_settings
    disable_zorin_default_dock
}
