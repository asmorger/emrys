#!/bin/sh
# install.sh: install emrys on macOS or Linux, with no Node and no administrator
# (client record 0007). Each release carries this script with its version, and
# the program of emrys for each system:
#
#   curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh
#
# It puts emrys in ~/.local/bin. When that folder is not on the path, it adds
# one line to the start file of the shell, and names the file. It changes no
# other file, and asks no question. EMRYS_DOWNLOAD gives another place for the
# programs, such as file:///a/folder: the tests and the release workflow use it.
set -eu

version="0.0.0-source"
download="${EMRYS_DOWNLOAD:-https://github.com/asmorger/emrys/releases/download/v$version}"
bin="$HOME/.local/bin"
line='export PATH="$HOME/.local/bin:$PATH"'

fail() {
  echo "FAIL  $1" >&2
  exit 1
}

# The program of this system.
case "$(uname -s)" in
  Darwin)
    system=macos
    case "$(uname -m)" in
      arm64) arch=arm64 ;;
      x86_64)
        # A shell under Rosetta says x86_64 on Apple silicon.
        if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = 1 ]; then arch=arm64; else arch=x64; fi
        ;;
      *) fail "emrys has no program for macOS on $(uname -m)." ;;
    esac
    name="macOS"
    ;;
  Linux)
    system=linux
    case "$(uname -m)" in
      x86_64 | amd64) arch=x64 ;;
      *) fail "emrys has no program for Linux on $(uname -m). With Node, run: npm install -g emrys" ;;
    esac
    name="Linux"
    ;;
  MINGW* | MSYS* | CYGWIN*)
    fail "On Windows, run this in PowerShell: irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex"
    ;;
  *) fail "emrys has no program for $(uname -s). With Node, run: npm install -g emrys" ;;
esac
asset="emrys-v$version-$system-$arch.gz"

# Download, then move into place, so that a failed download keeps the emrys
# that was there.
mkdir -p "$bin"
part="$bin/.emrys.download"
trap 'rm -f "$part" "$part.gz"' EXIT
if command -v curl > /dev/null 2>&1; then
  curl -fsSL "$download/$asset" -o "$part.gz" || fail "could not download $download/$asset"
elif command -v wget > /dev/null 2>&1; then
  wget -q "$download/$asset" -O "$part.gz" || fail "could not download $download/$asset"
else
  fail "curl or wget is needed to download emrys."
fi
gunzip -c "$part.gz" > "$part" || fail "$asset is not a gzip file."
chmod +x "$part"
mv -f "$part" "$bin/emrys"
echo "ok    installed emrys $version for $name ($arch) in $bin/emrys"

# The path of a new shell.
path="$PATH"
case ":$PATH:" in
  *":$bin:"*)
    echo "ok    $bin is on the path already"
    ;;
  *)
    shell="$(basename "${SHELL:-sh}")"
    added() {
      if [ -f "$1" ] && grep -qF "$2" "$1"; then
        echo "ok    $1 puts $bin on the path already"
      else
        mkdir -p "$(dirname "$1")"
        printf '\n# emrys (install.sh)\n%s\n' "$2" >> "$1"
        echo "ok    added $bin to the path in $1"
      fi
    }
    case "$shell" in
      zsh)
        added "${ZDOTDIR:-$HOME}/.zshrc" "$line"
        path="$bin:$PATH"
        ;;
      bash)
        added "$HOME/.bashrc" "$line"
        # A Terminal window of macOS starts a login shell, which reads
        # ~/.bash_profile and not ~/.bashrc.
        if [ "$system" = macos ]; then added "$HOME/.bash_profile" "$line"; fi
        path="$bin:$PATH"
        ;;
      fish)
        added "$HOME/.config/fish/conf.d/emrys.fish" 'fish_add_path --path "$HOME/.local/bin"'
        path="$bin:$PATH"
        ;;
      *)
        echo "note  Your shell is $shell. Add this line to its start file, and emrys runs in a new terminal window:"
        echo "      $line"
        ;;
    esac
    ;;
esac

# The emrys that comes first on that path, such as the one of npm.
first=""
old_ifs="$IFS"
IFS=:
for folder in $path; do
  if [ -n "$folder" ] && [ -x "$folder/emrys" ]; then
    first="$folder/emrys"
    break
  fi
done
IFS="$old_ifs"
if [ -n "$first" ] && [ "$first" != "$bin/emrys" ]; then
  echo "warn  Another emrys comes first on the path: $first"
  echo "      This install is $bin/emrys. The two are kept."
  echo "      If the other one is the package of npm, remove it: npm uninstall -g emrys"
fi
echo "Open a new terminal window, then run: emrys"
