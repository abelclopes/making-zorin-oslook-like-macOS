#!/bin/bash

install_and_enable_extensions() {
    log_info "[5/7] Installing GNOME Extensions..."

    install_remote_extension "user-theme@gnome-shell-extensions.gcampax.github.com" || true
    install_remote_extension "dash-to-dock@micxgx.gmail.com" || true
    install_remote_extension "blur-my-shell@aunetx" || true
    install_remote_extension "appindicatorsupport@rgcjonas.gmail.com" || true

    enable_extension_if_available "user-theme@gnome-shell-extensions.gcampax.github.com"
    enable_extension_if_available "dash-to-dock@micxgx.gmail.com"
    enable_extension_if_available "blur-my-shell@aunetx"
    enable_extension_if_available "appindicatorsupport@rgcjonas.gmail.com"
}
