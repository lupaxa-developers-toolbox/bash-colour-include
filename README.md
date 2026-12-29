<p align="center">
  <a href="https://github.com/lupaxa-developers-toolbox">
    <img src="https://raw.githubusercontent.com/the-lupaxa-project/brand-assets/master/logos/organisations/developers-toolbox/readme-logo.png" alt="Developers Toolbox" />
  </a>
</p>

<h1 align="center">Bash Colour Include</h1>

A sourceable Bash include that exports terminal colour and attribute codes.
Other scripts `source` it and then print with names such as `${bci_fg_red}`
and `${bci_reset}`. It is the colour-code companion to Bash Colour Testcard.

## Use

```bash
# shellcheck disable=SC1091
source ./src/bash-colour-include.sh
printf '%s\n' "${bci_fg_red}This is red${bci_reset}"
```

A second `source` in the same shell is a no-op. Codes are empty strings when
colour is off, so the same format string stays valid.

Foreground names are `bci_fg_black`, `bci_fg_red`, `bci_fg_green`,
`bci_fg_yellow`, `bci_fg_blue`, `bci_fg_magenta`, `bci_fg_cyan`, and
`bci_fg_white`, plus the bright set (`bci_fg_bright_red`, and so on).
Background names use `bci_bg_` with the same sixteen colours.

Attributes are `bci_bold`, `bci_dim`, `bci_underline`, `bci_stop_underline`,
`bci_reverse`, and `bci_reset`. Cursor and screen codes are `bci_cinvis`,
`bci_cnorm`, `bci_bell`, and `bci_cls`. `bci_screen_width` is the current
width in columns.

Colour codes fill when `NO_COLOR` is unset, stdout or stderr is a TTY (or
`FORCE_COLOR` is set), and the terminal reports at least 8 colours. Bright
colours fill when the terminal reports 16 or more. `NO_COLOR` wins over
`FORCE_COLOR`. Attribute codes still fill when `tput` can talk to the
terminal, even if colour itself is off.

```bash
./demos/bash-colour-include-demo.sh
```

## Development

```bash
make init   # first-time makefile-skills checkout
make check  # bash -n, ShellCheck, and tests/run_all.sh
```

<a href="https://github.com/the-lupaxa-project">
  <img src="https://raw.githubusercontent.com/the-lupaxa-project/brand-assets/master/logos/components/footer-for-child-orgs.svg" alt="The Lupaxa Project Footer" width="100%" />
</a>
