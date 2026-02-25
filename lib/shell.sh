#!/bin/bash

install_zsh_and_ohmyzsh() {
    log_info "[Shell] Installing Zsh + Oh My Zsh..."

    sudo apt update

    local packages=(
        zsh
        curl
        git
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
        log_error "No shell packages were found in apt repositories."
        return 1
    fi

    sudo apt install -y "${available_packages[@]}"

    if [ -d "$HOME/.oh-my-zsh" ]; then
        log_info "Oh My Zsh is already installed."
    else
        export RUNZSH=no
        export CHSH=no
        export KEEP_ZSHRC=yes

        curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -o /tmp/ohmyzsh_install.sh
        sh /tmp/ohmyzsh_install.sh --unattended
    fi

    local zsh_path
    zsh_path=$(command -v zsh)

    local current_shell
    current_shell=$(getent passwd "$USER" | cut -d: -f7)
    if [ "$current_shell" != "$zsh_path" ]; then
        log_info "Setting zsh as default shell for user $USER..."
        chsh -s "$zsh_path" || log_warn "Could not change default shell automatically. You can run: chsh -s $zsh_path"
    else
        log_info "zsh is already the default shell."
    fi

    log_info "Shell setup complete. Open a new terminal or run: exec zsh"
}
