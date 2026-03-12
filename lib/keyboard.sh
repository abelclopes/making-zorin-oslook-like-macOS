#!/bin/bash

keyboard_safe_gsettings_set() {
    local schema="$1"
    local key="$2"
    local value="$3"

    if command -v gsettings >/dev/null 2>&1; then
        gsettings set "$schema" "$key" "$value" 2>/dev/null || return 1
    else
        return 1
    fi
}

get_current_keyboard_mapping() {
    local xkb_options
    local input_source

    xkb_options=$(gsettings get org.gnome.desktop.input-sources xkb-options 2>/dev/null || echo "[]")
    input_source=$(gsettings get org.gnome.desktop.input-sources sources 2>/dev/null || echo "[]")

    echo "Layout: $input_source"
    echo "XKB: $xkb_options"
}

apply_mac_keyboard_mapping() {
    log_info "Applying PC to Mac keyboard mapping..."

    keyboard_safe_gsettings_set org.gnome.desktop.input-sources sources "[('xkb', 'us+mac')]" || {
        log_warn "Failed to set keyboard layout to us+mac"
        return 1
    }

    keyboard_safe_gsettings_set org.gnome.desktop.input-sources xkb-options "[]" || {
        log_warn "Failed to clear XKB options"
        return 1
    }

    keyboard_safe_gsettings_set org.gnome.desktop.input-sources xkb-options "['altwin:swap_lalt_lwin', 'altwin:swap_ralt_rwin']" || {
        log_warn "Failed to apply Mac-style XKB options"
        return 1
    }

    log_info "Keyboard mapping applied successfully."
}

revert_default_keyboard_mapping() {
    log_info "Reverting to default PC keyboard mapping..."

    keyboard_safe_gsettings_set org.gnome.desktop.input-sources sources "[('xkb', 'us')]" || {
        log_warn "Failed to restore US keyboard layout"
        return 1
    }

    keyboard_safe_gsettings_set org.gnome.desktop.input-sources xkb-options "[]" || {
        log_warn "Failed to clear XKB options"
        return 1
    }

    log_info "Keyboard mapping reverted to default PC layout."
}

show_keyboard_terminal_menu() {
    echo
    echo "========================================"
    echo "  PC to Mac Keyboard Mapping Tool"
    echo "========================================"
    echo
    echo "Current keyboard mapping:"
    get_current_keyboard_mapping
    echo
    echo "Choose an option:"
    echo "  1) Apply Mac keyboard mapping (Alt->Command, Windows->Option)"
    echo "  2) Revert to default PC mapping"
    echo "  3) Exit"
    echo

    read -p "Select an option [1-3]: " choice

    case "$choice" in
        1)
            apply_mac_keyboard_mapping
            echo
            log_info "Changes applied. You may need to log out and back in."
            ;;
        2)
            revert_default_keyboard_mapping
            ;;
        3)
            log_info "No changes made. Exiting."
            return 0
            ;;
        *)
            log_warn "Invalid option. Exiting."
            return 1
            ;;
    esac
}

keyboard_notify() {
    local icon="$1"
    local message="$2"

    if command -v notify-send >/dev/null 2>&1; then
        notify-send -i "$icon" "PC -> Mac Keyboard Mapper" "$message"
    fi
}
