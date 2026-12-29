#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INCLUDE="${ROOT}/src/bash-colour-include.sh"
FAILS=0
STUB_DIR=""

assert_eq()
{
    local got="$1"
    local want="$2"
    local name="$3"
    if [[ "${got}" == "${want}" ]]; then
        printf 'PASS  %s\n' "${name}"
        return 0
    fi
    printf 'FAIL  %s\n' "${name}"
    printf '      got:  [%s]\n' "${got}"
    printf '      want: [%s]\n' "${want}"
    FAILS=$((FAILS + 1))
}

assert_nonempty()
{
    local got="$1"
    local name="$2"
    if [[ -n "${got}" ]]; then
        printf 'PASS  %s\n' "${name}"
        return 0
    fi
    printf 'FAIL  %s\n' "${name}"
    printf '      got empty, want a non-empty code\n'
    FAILS=$((FAILS + 1))
}

assert_empty()
{
    local got="$1"
    local name="$2"
    if [[ -z "${got}" ]]; then
        printf 'PASS  %s\n' "${name}"
        return 0
    fi
    printf 'FAIL  %s\n' "${name}"
    printf '      got: [%s]\n' "${got}"
    FAILS=$((FAILS + 1))
}

assert_contains()
{
    local haystack="$1"
    local needle="$2"
    local name="$3"
    if [[ "${haystack}" == *"${needle}"* ]]; then
        printf 'PASS  %s\n' "${name}"
        return 0
    fi
    printf 'FAIL  %s\n' "${name}"
    printf '      missing: [%s]\n' "${needle}"
    printf '      output:  [%s]\n' "${haystack}"
    FAILS=$((FAILS + 1))
}

assert_not_contains()
{
    local haystack="$1"
    local needle="$2"
    local name="$3"
    if [[ "${haystack}" != *"${needle}"* ]]; then
        printf 'PASS  %s\n' "${name}"
        return 0
    fi
    printf 'FAIL  %s\n' "${name}"
    printf '      unexpectedly found: [%s]\n' "${needle}"
    FAILS=$((FAILS + 1))
}

cleanup_stub()
{
    if [[ -n "${STUB_DIR}" && -d "${STUB_DIR}" ]]; then
        rm -rf "${STUB_DIR}"
    fi
}

trap cleanup_stub EXIT

make_tput_stub()
{
    local ncolors="$1"
    STUB_DIR="$(mktemp -d)"
    cat > "${STUB_DIR}/tput" <<EOF
#!/usr/bin/env bash
cmd="\${1-}"
arg="\${2-}"
case "\${cmd}" in
    colors)
        printf '%s\n' "${ncolors}"
        ;;
    setaf)
        printf 'FG:%s' "\${arg}"
        ;;
    setab)
        printf 'BG:%s' "\${arg}"
        ;;
    bold|dim|smul|rmul|rev|sgr0|civis|cnorm|bel|clear)
        printf 'ATTR:%s' "\${cmd}"
        ;;
    *)
        exit 1
        ;;
esac
EOF
    chmod +x "${STUB_DIR}/tput"
}

# Print selected variables after sourcing. Extra env is passed by the caller.
source_and_dump()
{
    # shellcheck disable=SC2016
    bash -c '
        set -euo pipefail
        # shellcheck disable=SC1090,SC1091
        source "$1"
        printf "LOADED=%s\n" "${BASH_COLOUR_INCLUDE_LOADED-}"
        printf "fg_red=%s\n" "${bci_fg_red-}"
        printf "fg_bright_red=%s\n" "${bci_fg_bright_red-}"
        printf "bg_blue=%s\n" "${bci_bg_blue-}"
        printf "bg_bright_blue=%s\n" "${bci_bg_bright_blue-}"
        printf "reset=%s\n" "${bci_reset-}"
        printf "bold=%s\n" "${bci_bold-}"
        printf "width=%s\n" "${bci_screen_width-}"
        printf "old_fgRed=%s\n" "${fgRed-UNSET}"
        printf "old_reset=%s\n" "${reset-UNSET}"
        printf "exported_fg=%s\n" "$(declare -p bci_fg_red 2>/dev/null || true)"
    ' bash "${INCLUDE}"
}

dump_value()
{
    local dump="$1"
    local key="$2"
    printf '%s\n' "${dump}" | awk -F= -v key="${key}" '$1 == key { sub(/^[^=]+=/, ""); print; exit }'
}

# ---------------------------------------------------------------------------
# First source, prefixed names, no old names
# ---------------------------------------------------------------------------
first_dump="$(
    PATH="/usr/bin:/bin" TERM=xterm-256color FORCE_COLOR=1 NO_COLOR='' COLUMNS=90 \
        source_and_dump
)"
assert_eq "$(dump_value "${first_dump}" LOADED)" "1" "first source sets the guard"
assert_contains "${first_dump}" "declare -rx bci_fg_red" "first source exports bci_fg_red"
assert_eq "$(dump_value "${first_dump}" old_fgRed)" "UNSET" "include does not create fgRed"
assert_eq "$(dump_value "${first_dump}" old_reset)" "UNSET" "include does not create reset"
assert_eq "$(dump_value "${first_dump}" width)" "90" "COLUMNS sets bci_screen_width when stdout is not a TTY"

# ---------------------------------------------------------------------------
# Second source is a no-op
# ---------------------------------------------------------------------------
second_rc=0
second_err="$(
    # shellcheck disable=SC2016
    bash -c '
        set -euo pipefail
        # shellcheck disable=SC1090,SC1091
        source "$1"
        source "$1"
        printf "ok\n"
    ' bash "${INCLUDE}" 2>&1
)" || second_rc=$?
assert_eq "${second_rc}" "0" "second source exits 0"
assert_contains "${second_err}" "ok" "second source continues"
assert_not_contains "${second_err}" "readonly variable" "second source prints no readonly errors"

# ---------------------------------------------------------------------------
# FORCE_COLOR fills codes; stubbed 16-colour terminal fills brights
# ---------------------------------------------------------------------------
make_tput_stub 16
force_dump="$(
    PATH="${STUB_DIR}:/usr/bin:/bin" TERM=xterm-256color FORCE_COLOR=1 NO_COLOR='' \
        source_and_dump
)"
assert_eq "$(dump_value "${force_dump}" fg_red)" "FG:1" "FORCE_COLOR fills bci_fg_red"
assert_eq "$(dump_value "${force_dump}" fg_bright_red)" "FG:9" "16 colours fill bci_fg_bright_red"
assert_eq "$(dump_value "${force_dump}" bg_bright_blue)" "BG:12" "16 colours fill bci_bg_bright_blue"
cleanup_stub
STUB_DIR=""

# ---------------------------------------------------------------------------
# 8-colour terminal fills basics and leaves brights empty
# ---------------------------------------------------------------------------
make_tput_stub 8
eight_dump="$(
    PATH="${STUB_DIR}:/usr/bin:/bin" TERM=xterm-256color FORCE_COLOR=1 NO_COLOR='' \
        source_and_dump
)"
assert_eq "$(dump_value "${eight_dump}" fg_red)" "FG:1" "8 colours fill bci_fg_red"
assert_empty "$(dump_value "${eight_dump}" fg_bright_red)" "8 colours leave bci_fg_bright_red empty"
assert_empty "$(dump_value "${eight_dump}" bg_bright_blue)" "8 colours leave bci_bg_bright_blue empty"
cleanup_stub
STUB_DIR=""

# ---------------------------------------------------------------------------
# NO_COLOR clears colour codes and wins over FORCE_COLOR; reset still fills
# ---------------------------------------------------------------------------
make_tput_stub 16
nocolor_dump="$(
    PATH="${STUB_DIR}:/usr/bin:/bin" TERM=xterm-256color FORCE_COLOR=1 NO_COLOR=1 \
        source_and_dump
)"
assert_empty "$(dump_value "${nocolor_dump}" fg_red)" "NO_COLOR leaves bci_fg_red empty"
assert_empty "$(dump_value "${nocolor_dump}" fg_bright_red)" "NO_COLOR leaves bright colours empty"
assert_eq "$(dump_value "${nocolor_dump}" reset)" "ATTR:sgr0" "NO_COLOR still fills bci_reset when tput works"
assert_eq "$(dump_value "${nocolor_dump}" bold)" "ATTR:bold" "NO_COLOR still fills attributes when tput works"
cleanup_stub
STUB_DIR=""

# ---------------------------------------------------------------------------
# Redirected stdout and stderr, FORCE_COLOR unset: colour empty
# ---------------------------------------------------------------------------
make_tput_stub 16
notty_dump="$(
    PATH="${STUB_DIR}:/usr/bin:/bin" TERM=xterm-256color FORCE_COLOR='' NO_COLOR='' \
        source_and_dump
)"
assert_empty "$(dump_value "${notty_dump}" fg_red)" "redirected streams leave bci_fg_red empty"
assert_eq "$(dump_value "${notty_dump}" reset)" "ATTR:sgr0" "redirected streams still fill bci_reset when tput works"
cleanup_stub
STUB_DIR=""

# ---------------------------------------------------------------------------
# Missing TERM is quiet and leaves codes empty
# ---------------------------------------------------------------------------
term_err_file="$(mktemp)"
# shellcheck disable=SC2016
term_dump="$(
    env -u TERM PATH="/usr/bin:/bin" FORCE_COLOR=1 NO_COLOR='' \
        bash -c '
            set -euo pipefail
            # shellcheck disable=SC1090,SC1091
            source "$1"
            printf "fg_red=%s\n" "${bci_fg_red-}"
            printf "reset=%s\n" "${bci_reset-}"
        ' bash "${INCLUDE}" 2>"${term_err_file}"
)"
term_err="$(cat "${term_err_file}")"
rm -f "${term_err_file}"
assert_empty "$(dump_value "${term_dump}" fg_red)" "missing TERM leaves bci_fg_red empty"
assert_empty "$(dump_value "${term_dump}" reset)" "missing TERM leaves bci_reset empty"
assert_eq "${term_err}" "" "missing TERM prints no tput stderr"

# ---------------------------------------------------------------------------
# Executing the include exits 1
# ---------------------------------------------------------------------------
exec_rc=0
exec_err="$("${INCLUDE}" 2>&1)" || exec_rc=$?
assert_eq "${exec_rc}" "1" "executing the include exits 1"
assert_contains "${exec_err}" "must be sourced" "executing the include says it must be sourced"

if [[ "${FAILS}" -ne 0 ]]; then
    printf 'FAILED: %s assertion(s)\n' "${FAILS}" >&2
    exit 1
fi

echo "PASS: test_bash_colour_include.sh"
