#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"

# Names exported by the include; declared here so ShellCheck sees them.
declare bci_fg_black bci_fg_red bci_fg_green bci_fg_yellow
declare bci_fg_blue bci_fg_magenta bci_fg_cyan bci_fg_white
declare bci_fg_bright_black bci_fg_bright_red bci_fg_bright_green bci_fg_bright_yellow
declare bci_fg_bright_blue bci_fg_bright_magenta bci_fg_bright_cyan bci_fg_bright_white
declare bci_bg_black bci_bg_red bci_bg_green bci_bg_yellow
declare bci_bg_blue bci_bg_magenta bci_bg_cyan bci_bg_white
declare bci_bg_bright_black bci_bg_bright_red bci_bg_bright_green bci_bg_bright_yellow
declare bci_bg_bright_blue bci_bg_bright_magenta bci_bg_bright_cyan bci_bg_bright_white
declare bci_bold bci_dim bci_underline bci_reverse bci_reset

# shellcheck disable=SC1091
source "${SCRIPT_DIR}/../src/bash-colour-include.sh"

LABEL_WIDTH=18
CELL_WIDTH=16
CELL_GAP='  '

print_label()
{
    printf '%-*s' "${LABEL_WIDTH}" "$1"
}

print_cell()
{
    local code="$1"
    local text="$2"
    printf '%s%-*s%s' "${code}" "${CELL_WIDTH}" "${text}" "${bci_reset}"
}

print_row()
{
    local label="$1"
    shift
    print_label "${label}"
    while [[ $# -gt 0 ]]; do
        printf '%s' "${CELL_GAP}"
        print_cell "$1" "$2"
        shift 2
    done
    printf '\n'
}

printf '%s\n' "Bash Colour Include demo"
printf '\n'
print_label ""
printf '%s%-*s' "${CELL_GAP}" "${CELL_WIDTH}" "Sample 1"
printf '%s%-*s' "${CELL_GAP}" "${CELL_WIDTH}" "Sample 2"
printf '%s%-*s' "${CELL_GAP}" "${CELL_WIDTH}" "Sample 3"
printf '%s%-*s\n' "${CELL_GAP}" "${CELL_WIDTH}" "Sample 4"

print_row "Foreground" \
    "${bci_fg_black}" "black" \
    "${bci_fg_red}" "red" \
    "${bci_fg_green}" "green" \
    "${bci_fg_yellow}" "yellow"
print_row "" \
    "${bci_fg_blue}" "blue" \
    "${bci_fg_magenta}" "magenta" \
    "${bci_fg_cyan}" "cyan" \
    "${bci_fg_white}" "white"

print_row "Bright foreground" \
    "${bci_fg_bright_black}" "bright black" \
    "${bci_fg_bright_red}" "bright red" \
    "${bci_fg_bright_green}" "bright green" \
    "${bci_fg_bright_yellow}" "bright yellow"
print_row "" \
    "${bci_fg_bright_blue}" "bright blue" \
    "${bci_fg_bright_magenta}" "bright magenta" \
    "${bci_fg_bright_cyan}" "bright cyan" \
    "${bci_fg_bright_white}" "bright white"

print_row "Background" \
    "${bci_bg_black}${bci_fg_white}" "black" \
    "${bci_bg_red}${bci_fg_white}" "red" \
    "${bci_bg_green}${bci_fg_black}" "green" \
    "${bci_bg_yellow}${bci_fg_black}" "yellow"
print_row "" \
    "${bci_bg_blue}${bci_fg_white}" "blue" \
    "${bci_bg_magenta}${bci_fg_white}" "magenta" \
    "${bci_bg_cyan}${bci_fg_black}" "cyan" \
    "${bci_bg_white}${bci_fg_black}" "white"

print_row "Bright background" \
    "${bci_bg_bright_black}${bci_fg_bright_white}" "bright black" \
    "${bci_bg_bright_red}${bci_fg_bright_white}" "bright red" \
    "${bci_bg_bright_green}${bci_fg_black}" "bright green" \
    "${bci_bg_bright_yellow}${bci_fg_black}" "bright yellow"
print_row "" \
    "${bci_bg_bright_blue}${bci_fg_bright_white}" "bright blue" \
    "${bci_bg_bright_magenta}${bci_fg_bright_white}" "bright magenta" \
    "${bci_bg_bright_cyan}${bci_fg_black}" "bright cyan" \
    "${bci_bg_bright_white}${bci_fg_black}" "bright white"

print_row "Attributes" \
    "${bci_bold}" "bold" \
    "${bci_dim}" "dim" \
    "${bci_underline}" "underline" \
    "${bci_reverse}" "reverse"
