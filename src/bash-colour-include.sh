#!/usr/bin/env bash

# Sourceable terminal colour and attribute codes for Bash scripts.
# Colour codes stay empty when colour is off, so callers can always write
# "${bci_fg_red}text${bci_reset}".

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    printf '%s\n' "bash-colour-include.sh must be sourced" >&2
    exit 1
fi

if [[ "${BASH_COLOUR_INCLUDE_LOADED-}" == "1" ]]; then
    return 0
fi

BASH_COLOUR_INCLUDE_VERSION="0.1.0-rc1"

get_version()
{
    printf '%s\n' "${BASH_COLOUR_INCLUDE_VERSION}"
}

bci_fg_black=''
bci_fg_red=''
bci_fg_green=''
bci_fg_yellow=''
bci_fg_blue=''
bci_fg_magenta=''
bci_fg_cyan=''
bci_fg_white=''
bci_fg_bright_black=''
bci_fg_bright_red=''
bci_fg_bright_green=''
bci_fg_bright_yellow=''
bci_fg_bright_blue=''
bci_fg_bright_magenta=''
bci_fg_bright_cyan=''
bci_fg_bright_white=''

bci_bg_black=''
bci_bg_red=''
bci_bg_green=''
bci_bg_yellow=''
bci_bg_blue=''
bci_bg_magenta=''
bci_bg_cyan=''
bci_bg_white=''
bci_bg_bright_black=''
bci_bg_bright_red=''
bci_bg_bright_green=''
bci_bg_bright_yellow=''
bci_bg_bright_blue=''
bci_bg_bright_magenta=''
bci_bg_bright_cyan=''
bci_bg_bright_white=''

bci_bold=''
bci_dim=''
bci_underline=''
bci_stop_underline=''
bci_reverse=''
bci_reset=''
bci_cinvis=''
bci_cnorm=''
bci_bell=''
bci_cls=''
bci_screen_width=''

bci_force_colour()
{
    case "${FORCE_COLOR-}" in
        ""|0|[Ff][Aa][Ll][Ss][Ee]|[Nn][Oo])
            return 1
            ;;
        *)
            return 0
            ;;
    esac
}

bci_want_colour()
{
    if [[ -n "${NO_COLOR-}" ]]; then
        return 1
    fi
    if [[ -t 1 || -t 2 ]]; then
        return 0
    fi
    bci_force_colour
}

bci_tput()
{
    tput "$@" 2>/dev/null || true
}

bci_positive_int()
{
    [[ -n "${1-}" && "${1}" =~ ^[0-9]+$ && "${1}" -gt 0 ]]
}

bci_refresh_width()
{
    local stty_cols=""
    if [[ -t 1 && -r /dev/tty ]]; then
        stty_cols="$(stty size < /dev/tty 2>/dev/null | awk '{print $2}')"
        if bci_positive_int "${stty_cols}"; then
            bci_screen_width="${stty_cols}"
            return 0
        fi
    fi
    if bci_positive_int "${COLUMNS-}"; then
        bci_screen_width="${COLUMNS}"
        return 0
    fi
    bci_screen_width=80
}

bci_fill_basic_colours()
{
    bci_fg_black="$(bci_tput setaf 0)"
    bci_fg_red="$(bci_tput setaf 1)"
    bci_fg_green="$(bci_tput setaf 2)"
    bci_fg_yellow="$(bci_tput setaf 3)"
    bci_fg_blue="$(bci_tput setaf 4)"
    bci_fg_magenta="$(bci_tput setaf 5)"
    bci_fg_cyan="$(bci_tput setaf 6)"
    bci_fg_white="$(bci_tput setaf 7)"

    bci_bg_black="$(bci_tput setab 0)"
    bci_bg_red="$(bci_tput setab 1)"
    bci_bg_green="$(bci_tput setab 2)"
    bci_bg_yellow="$(bci_tput setab 3)"
    bci_bg_blue="$(bci_tput setab 4)"
    bci_bg_magenta="$(bci_tput setab 5)"
    bci_bg_cyan="$(bci_tput setab 6)"
    bci_bg_white="$(bci_tput setab 7)"
}

bci_fill_bright_colours()
{
    bci_fg_bright_black="$(bci_tput setaf 8)"
    bci_fg_bright_red="$(bci_tput setaf 9)"
    bci_fg_bright_green="$(bci_tput setaf 10)"
    bci_fg_bright_yellow="$(bci_tput setaf 11)"
    bci_fg_bright_blue="$(bci_tput setaf 12)"
    bci_fg_bright_magenta="$(bci_tput setaf 13)"
    bci_fg_bright_cyan="$(bci_tput setaf 14)"
    bci_fg_bright_white="$(bci_tput setaf 15)"

    bci_bg_bright_black="$(bci_tput setab 8)"
    bci_bg_bright_red="$(bci_tput setab 9)"
    bci_bg_bright_green="$(bci_tput setab 10)"
    bci_bg_bright_yellow="$(bci_tput setab 11)"
    bci_bg_bright_blue="$(bci_tput setab 12)"
    bci_bg_bright_magenta="$(bci_tput setab 13)"
    bci_bg_bright_cyan="$(bci_tput setab 14)"
    bci_bg_bright_white="$(bci_tput setab 15)"
}

bci_fill_attributes()
{
    bci_bold="$(bci_tput bold)"
    bci_dim="$(bci_tput dim)"
    bci_underline="$(bci_tput smul)"
    bci_stop_underline="$(bci_tput rmul)"
    bci_reverse="$(bci_tput rev)"
    bci_reset="$(bci_tput sgr0)"
    bci_cinvis="$(bci_tput civis)"
    bci_cnorm="$(bci_tput cnorm)"
    bci_bell="$(bci_tput bel)"
    bci_cls="$(bci_tput clear)"
}

bci_ncolors="$(bci_tput colors)"
if [[ "${bci_ncolors}" =~ ^[0-9]+$ ]]; then
    bci_fill_attributes
    if bci_want_colour && [[ "${bci_ncolors}" -ge 8 ]]; then
        bci_fill_basic_colours
        if [[ "${bci_ncolors}" -ge 16 ]]; then
            bci_fill_bright_colours
        fi
    fi
fi
unset bci_ncolors

bci_refresh_width

declare -r BASH_COLOUR_INCLUDE_VERSION
declare -r bci_fg_black bci_fg_red bci_fg_green bci_fg_yellow bci_fg_blue bci_fg_magenta bci_fg_cyan bci_fg_white
declare -r bci_fg_bright_black bci_fg_bright_red bci_fg_bright_green bci_fg_bright_yellow
declare -r bci_fg_bright_blue bci_fg_bright_magenta bci_fg_bright_cyan bci_fg_bright_white
declare -r bci_bg_black bci_bg_red bci_bg_green bci_bg_yellow bci_bg_blue bci_bg_magenta bci_bg_cyan bci_bg_white
declare -r bci_bg_bright_black bci_bg_bright_red bci_bg_bright_green bci_bg_bright_yellow
declare -r bci_bg_bright_blue bci_bg_bright_magenta bci_bg_bright_cyan bci_bg_bright_white
declare -r bci_bold bci_dim bci_underline bci_stop_underline bci_reverse bci_reset
declare -r bci_cinvis bci_cnorm bci_bell bci_cls bci_screen_width

export BASH_COLOUR_INCLUDE_VERSION
export bci_fg_black bci_fg_red bci_fg_green bci_fg_yellow bci_fg_blue bci_fg_magenta bci_fg_cyan bci_fg_white
export bci_fg_bright_black bci_fg_bright_red bci_fg_bright_green bci_fg_bright_yellow
export bci_fg_bright_blue bci_fg_bright_magenta bci_fg_bright_cyan bci_fg_bright_white
export bci_bg_black bci_bg_red bci_bg_green bci_bg_yellow bci_bg_blue bci_bg_magenta bci_bg_cyan bci_bg_white
export bci_bg_bright_black bci_bg_bright_red bci_bg_bright_green bci_bg_bright_yellow
export bci_bg_bright_blue bci_bg_bright_magenta bci_bg_bright_cyan bci_bg_bright_white
export bci_bold bci_dim bci_underline bci_stop_underline bci_reverse bci_reset
export bci_cinvis bci_cnorm bci_bell bci_cls bci_screen_width

BASH_COLOUR_INCLUDE_LOADED=1
declare -r BASH_COLOUR_INCLUDE_LOADED
export BASH_COLOUR_INCLUDE_LOADED
