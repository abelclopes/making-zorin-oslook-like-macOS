#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "${SCRIPT_DIR}/lib/common.sh"
source "${SCRIPT_DIR}/lib/keyboard.sh"

if [ "$EUID" -eq 0 ]; then
    log_error "Do not run as root. Run as normal user."
    exit 1
fi

show_keyboard_terminal_menu
