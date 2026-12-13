#!/bin/bash
# shellcheck shell=bash

zsh_missing() { ! command -v zsh >/dev/null 2>&1; }

Describe '_rnfshk'
Skip if 'zsh missing' zsh_missing

setup() {
  tmpdir="$(mktemp -d)"
  mkdir -p "${tmpdir}/home/shkit/v9.9.9/commands" "${tmpdir}/home/bin"
  printf '#!/bin/bash\n' >"${tmpdir}/home/shkit/v9.9.9/rnfshk.sh"
  printf '#!/bin/bash\n' >"${tmpdir}/home/shkit/v9.9.9/commands/version.sh"
  printf '#!/bin/bash\n' >"${tmpdir}/home/shkit/v9.9.9/commands/foo_bar.sh"
  chmod +x "${tmpdir}/home/shkit/v9.9.9/rnfshk.sh" "${tmpdir}/home/shkit/v9.9.9/commands/"*.sh
  ln -s v9.9.9 "${tmpdir}/home/shkit/current"
  ln -s ../shkit/current/rnfshk.sh "${tmpdir}/home/bin/rnfshk"
}
cleanup() { rm -rf "$tmpdir"; }
Before setup
After cleanup

# $1 = CURRENT, remaining args = words
run_complete() {
  HOME_BIN="${tmpdir}/home/bin" COMP_DIR="${PWD}/src/completions" CUR="$1" zsh -f -c '
    path=("$HOME_BIN" $path)
    fpath=("$COMP_DIR" $fpath)
    autoload -Uz _rnfshk
    _describe() { print -rl -- "${(@P)${@[-1]}}"; }
    words=("${@:2}")
    CURRENT=$CUR
    _rnfshk
  ' zsh "$@"
}
first_line_ok() {
  [ "$(head -n 1 src/completions/_rnfshk)" = "#compdef rnfshk" ] && zsh -n src/completions/_rnfshk
}

It 'offers the installed sub-commands'
When call run_complete 2 rnfshk ''
The status should equal 0
The output should equal "$(printf 'foo-bar\nversion\nhelp')"
End

It 'offers nothing after the first argument'
When call run_complete 3 rnfshk version ''
The status should equal 0
The output should equal ''
End

It 'starts with #compdef rnfshk'
Assert first_line_ok
End
End
