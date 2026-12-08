#!/usr/bin/env bash
# core/fzf.sh - fuzzy finder, deployed from distro packages when available.
# Standalone: curl -fsSL <base>/core/fzf.sh | bash -s -- --base-url <base>

set -euo pipefail

# --- initkit preamble v2 (identical across core/ and sets/ scripts) -----
DEFAULT_BASE_URL="https://raw.githubusercontent.com/ratflow/initkit/master"  # override with --base-url or SHELL_INITS_BASE_URL
# SI_BASE_URL precedence: --base-url arg > SHELL_INITS_BASE_URL env > value
# inherited from a parent initkit process (sets -> core) > local checkout
SI_BASE_URL=${SHELL_INITS_BASE_URL:-${SI_BASE_URL:-}}
_si_self=${BASH_SOURCE[0]:-}
while [[ $# -gt 0 ]]; do
  case $1 in
    --base-url) SI_BASE_URL=${2:?--base-url needs a value}; shift 2 ;;
    *) shift ;;
  esac
done
# local mode only when this script really lives inside a checkout (a copy
# fetched to a temp file by run-set.sh must not be mistaken for a checkout)
if [[ -z $SI_BASE_URL && -n $_si_self && -f $_si_self ]] \
  && SI_ROOT=$(cd -- "$(dirname -- "$_si_self")/.." && pwd) \
  && [[ -f $SI_ROOT/lib/common.sh ]]; then
  SI_MODE=local
else
  SI_MODE=remote
  [[ -n $SI_BASE_URL ]] || SI_BASE_URL=$DEFAULT_BASE_URL
fi
export SI_BASE_URL SI_MODE SI_ROOT
if [[ -z $SI_BASE_URL && $SI_MODE != local ]]; then
  echo "initkit: base URL required (--base-url URL, SHELL_INITS_BASE_URL env, or run from a checkout)" >&2
  exit 1
fi
if [[ $SI_MODE == local ]]; then
  for _si_lib in common distro fetch pkg state asset run-set; do
    source "$SI_ROOT/lib/${_si_lib}.sh"
  done
  unset _si_lib
else
  command -v curl >/dev/null 2>&1 || command -v wget >/dev/null 2>&1 \
    || { echo "initkit: curl or wget required" >&2; exit 1; }
  _si_tmp=$(mktemp -d)
  for _si_lib in common distro fetch pkg state asset run-set; do
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL "${SI_BASE_URL%/}/lib/${_si_lib}.sh" -o "${_si_tmp}/${_si_lib}.sh"
    else
      wget -qO "${_si_tmp}/${_si_lib}.sh" "${SI_BASE_URL%/}/lib/${_si_lib}.sh"
    fi
    source "${_si_tmp}/${_si_lib}.sh"
  done
  unset _si_lib _si_tmp
fi
# --- end preamble ------------------------------------------------------------

FZF_REV=1

si_banner "core/fzf"
si_distro_detect
si_pkgmap_load

if si_state_has fzf "$FZF_REV" && si_have_cmd fzf; then
  si_log "fzf already initialized (rev ${FZF_REV}), skipping"
  exit 0
fi

# minimized debian/ubuntu containers exclude /usr/share/doc/* via dpkg, which
# strips fzf <0.48's shell integration scripts; keep its examples directory
if [[ ${SI_PKG_MANAGER:-} == apt && -d /etc/dpkg/dpkg.cfg.d ]] \
  && grep -qs '^path-exclude=/usr/share/doc/\*' /etc/dpkg/dpkg.cfg.d/*; then
  si_as_root sh -c 'printf "path-include=/usr/share/doc/fzf/examples/*\n" > /etc/dpkg/dpkg.cfg.d/z-initkit-fzf'
fi

si_pkg_install fzf

# if fzf was already installed before the dpkg include existed, restore its examples
if ! fzf --zsh >/dev/null 2>&1 \
  && [[ ! -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] \
  && [[ ${SI_PKG_MANAGER:-} == apt ]]; then
  si_log "reinstalling fzf to restore /usr/share/doc/fzf/examples"
  si_as_root env DEBIAN_FRONTEND=noninteractive \
    apt-get install -y -qq --reinstall --no-install-recommends "${PKG[fzf]:-fzf}"
fi

si_state_mark fzf "$FZF_REV"
si_log "fzf $(fzf --version | cut -d' ' -f1) ready at $(command -v fzf)"
