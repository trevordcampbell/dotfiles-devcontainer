#!/usr/bin/env bash
# Exercise both backends without relying on tools installed in the image.
set -euo pipefail
repo=$(cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir -p "$scratch/bin" "$scratch/.oh-my-zsh"
printf "%s\n" "alias ls='ls --color=tty'" > "$scratch/.oh-my-zsh/oh-my-zsh.sh"

check_shell() {
  env -i HOME="$scratch" ZDOTDIR="$scratch" PATH="$scratch/bin" \
    /usr/bin/zsh -dfc 'source "$1"
      (( $#plugins == 0 )) || exit 1
      [[ $path == $HOME/bin ]] || exit 2
      for name in ls l la ll lla lt lta; do
        (( $+aliases[$name] )) || exit 3
        eval "$name \"two words\""
      done' test "$repo/.zshrc" > "$scratch/result" 2> "$scratch/errors"
  if [[ -s "$scratch/errors" ]]; then cat "$scratch/errors" >&2; exit 1; fi
}

cat > "$scratch/bin/ls" <<'STUB'
#!/bin/sh
printf '<%s>' "$@"
printf '\n'
STUB
chmod +x "$scratch/bin/ls"
check_shell
cat > "$scratch/expected" <<'NATIVE'
<--color=tty><two words>
<--color=tty><two words>
<--color=tty><-a><two words>
<--color=tty><-lh><two words>
<--color=tty><-lh><-a><two words>
<--color=tty><-R><two words>
<--color=tty><-R><-a><two words>
NATIVE
diff -u "$scratch/expected" "$scratch/result"

cp "$scratch/bin/ls" "$scratch/bin/eza"
check_shell
for opts in '' '<--git-ignore>' '<-a>' '<--header><--long>' '<--header><--long><-a>' '<--tree>' '<--tree><-a>'; do
  printf '%s%s%s\n' '<--icons=auto><--classify=auto><--group-directories-first><--time-style=long-iso><--group><--git>' "$opts" '<two words>'
done > "$scratch/expected"
diff -u "$scratch/expected" "$scratch/result"
printf '%s\n' 'Listing shortcuts passed with native ls and eza.'
