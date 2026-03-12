#!/bin/bash

###############################################################################
# Zorin OS to macOS Transformation Script
# Based on WhiteSur Theme Project
# WARNING: Run at your own risk. Create a Timeshift snapshot first.
###############################################################################

set -e # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "${SCRIPT_DIR}/lib/common.sh"
source "${SCRIPT_DIR}/lib/dependencies.sh"
source "${SCRIPT_DIR}/lib/theme.sh"
source "${SCRIPT_DIR}/lib/extensions.sh"
source "${SCRIPT_DIR}/lib/settings.sh"
source "${SCRIPT_DIR}/lib/shell.sh"
source "${SCRIPT_DIR}/lib/keyboard.sh"

APPEARANCE_MODE="light"

print_done_message() {
	echo -e "${GREEN}=========================================${NC}"
	echo -e "${GREEN}  Operation Complete!${NC}"
	echo -e "${YELLOW}  Next Steps:${NC}"
	echo -e "  1. Log out and Log back in (or reboot)."
	echo -e "  2. Open 'Tweaks' to adjust Fonts (Suggest: Inter or Roboto)."
	echo -e "  3. Manually set a macOS Wallpaper."
	echo -e "  4. If you configured LightDM, reboot to validate the login screen."
	echo -e "=========================================${NC}"
}

run_full_setup() {
	APPEARANCE_MODE="$1"
	install_dependencies
	install_theme_assets
	detect_installed_theme_names
	install_and_enable_extensions
	apply_macos_like_settings
	log_info "[7/7] Cleaning up temporary files..."
	cleanup_temp
}

run_theme_only() {
	APPEARANCE_MODE="$1"
	install_dependencies
	install_theme_assets
	detect_installed_theme_names
	apply_window_and_theme_settings
}

run_extensions_only() {
	install_dependencies
	install_and_enable_extensions
}

run_dock_only() {
	apply_dash_to_dock_settings
	apply_zorin_taskbar_settings
	disable_zorin_default_dock
}

run_keyboard_only() {
	apply_keyboard_settings
}

run_keyboard_terminal_only() {
	show_keyboard_terminal_menu
}

run_shell_only() {
	install_zsh_and_ohmyzsh
}

run_login_screen_only() {
	APPEARANCE_MODE="$1"
	install_dependencies
	setup_login_screen_theme
}

show_menu_and_run() {
	echo
	echo "Choose what you want to configure:"
	echo "  1) Full setup - Light"
	echo "  2) Full setup - Dark"
	echo "  3) Theme only - Light"
	echo "  4) Theme only - Dark"
	echo "  5) GNOME extensions only"
	echo "  6) Dock behavior only"
	echo "  7) Keyboard settings only (built-in)"
	echo "  8) Keyboard mapper (terminal menu)"
	echo "  9) Install Zsh + Oh My Zsh"
	echo " 10) Login screen only - LightDM"
	echo " 11) Exit"

	read -p "Select an option [1-11]: " choice

	case "$choice" in
		1)
			run_full_setup "light"
			;;
		2)
			run_full_setup "dark"
			;;
		3)
			run_theme_only "light"
			;;
		4)
			run_theme_only "dark"
			;;
		5)
			run_extensions_only
			;;
		6)
			run_dock_only
			;;
		7)
			run_keyboard_only
			;;
		8)
			run_keyboard_terminal_only
			;;
		9)
			run_shell_only
			;;
		10)
			run_login_screen_only "light"
			;;
		11)
			log_info "No changes made. Exiting."
			exit 0
			;;
		*)
			log_warn "Invalid option. Exiting without changes."
			exit 1
			;;
	esac
}

preflight_checks
print_banner
read -p "Press [Enter] to continue or [Ctrl+C] to cancel..."

show_menu_and_run
print_done_message
