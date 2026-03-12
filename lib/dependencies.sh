#!/bin/bash

install_dependencies() {
    log_info "[1/7] Installing dependencies..."
    sudo apt update

    local packages=(
        gnome-tweaks
        gnome-shell-extension-manager
        curl
        sassc
        gtk2-engines-murrine
        gtk2-engines-pixbuf
        meson
        ninja-build
        gettext
        libglib2.0-dev
        libgtk-3-dev
        lightdm
        lightdm-gtk-greeter
        lightdm-gtk-greeter-settings
        zip
        unzip
    )

    local available_packages=()
    local package
    for package in "${packages[@]}"; do
        if apt-cache show "$package" >/dev/null 2>&1; then
            available_packages+=("$package")
        else
            log_warn "Package not found in repositories, skipping: $package"
        fi
    done

    if [ "${#available_packages[@]}" -eq 0 ]; then
        log_error "No required packages were found in apt repositories."
        exit 1
    fi

    sudo apt install -y "${available_packages[@]}"
}
