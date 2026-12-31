#!/bin/bash
# shellcheck shell=bash
# Installs (or updates) the shkit distribution into RNF_HOME with a
# versioned layout:
#   ${RNF_HOME}/shkit/<version>/   copy of the dist tree
#   ${RNF_HOME}/shkit/current      symlink to the active version
#   ${RNF_HOME}/bin/rnfshk         symlink to current/rnfshk.sh
#   ${RNF_HOME}/completions/_rnfshk  symlink to current/completions/_rnfshk
#   ${RNF_HOME}/env.sh             PATH/fpath setup for the rn-forge home
#                                  (https://github.com/rn-forge/pykit/blob/main/packages/rn-forge-tooling/docs/guides/home.md)
#
# Standalone entry point — curl it directly on a fresh machine:
#   curl -fsSL https://github.com/rn-forge/shkit/releases/latest/download/install.sh | bash
# or run it from a checkout/unpacked release: bash dist/shkit/install.sh
#
# When run next to an unpacked dist (sibling shkit.sh + VERSION
# present), installs that tree directly — this is how a freshly-extracted
# tarball reaches this script. Otherwise (piped straight from curl, no
# sibling files) it downloads the release tarball first, honoring
# RNF_VERSION / RNF_UPDATE_URL, and re-runs the extracted copy.
#
# `install.sh --update` always fetches, even when sibling files are present —
# this is how `rnfshk update` re-checks for a newer release from an already-
# installed copy (which otherwise looks identical to a freshly-extracted one).
#
# Config vars:
#   RNF_HOME        Install root. Default: ~/.rn-forge.
#   RNF_VERSION     Pin a release (e.g. 0.2.0). Default: latest.
#   RNF_UPDATE_URL  Override the tarball download URL entirely.
#   RNF_GITHUB_ORG  GitHub org/user the release lives under. Default: rn-forge.
#   RNF_INSTALL_LOCK_TIMEOUT  Seconds to wait for another install to finish. Default: 30.

set -eo pipefail

RNF_HOME="${RNF_HOME:-${HOME}/.rn-forge}"
RNF_GITHUB_ORG="${RNF_GITHUB_ORG:-rn-forge}"
RNF_INSTALL_LOCK_TIMEOUT="${RNF_INSTALL_LOCK_TIMEOUT:-30}"
RNF_VERSION_PATTERN='^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*([-+][A-Za-z0-9][A-Za-z0-9._-]*)?$'

if [ -n "${RNF_VERSION:-}" ] && [[ ! "$RNF_VERSION" =~ $RNF_VERSION_PATTERN ]]; then
  echo "install.sh: invalid RNF_VERSION '${RNF_VERSION}'" >&2
  exit 1
fi

if ! printf '%s\n' "$RNF_INSTALL_LOCK_TIMEOUT" | grep -Eq '^[0-9][0-9]*$'; then
  echo "install.sh: invalid RNF_INSTALL_LOCK_TIMEOUT '${RNF_INSTALL_LOCK_TIMEOUT}'" >&2
  exit 1
fi

FORCE_FETCH=0
if [ "${1:-}" = "--update" ]; then
  FORCE_FETCH=1
fi

SRC_ROOT=""
if [ -f "$0" ]; then
  SRC_ROOT="$(cd "$(dirname "$0")" && pwd -P)"
fi

# Prints the sha256 of $1 — sha256sum on Linux, shasum on macOS.
sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

read_dist_version() {
  local version_file="$1" version
  version="$(cat "$version_file")"
  if [[ ! "$version" =~ $RNF_VERSION_PATTERN ]]; then
    echo "install.sh: invalid VERSION '${version}' in ${version_file}" >&2
    exit 1
  fi
  printf '%s\n' "$version"
}

# Prints a warning/notice line: via log_* once the bundle is sourced, else
# plain echo (the fetch path runs before the bundle is sourced).
home_msg() {
  local level="$1"
  shift
  if command -v "log_${level}" >/dev/null 2>&1; then
    "log_${level}" "$*"
  else
    echo "install.sh: $*" >&2
  fi
}

# Writes ${RNF_HOME}/env.sh per the rn-forge home contract: written when
# missing or when its schema is lower than 1; left alone when it names
# schema 1 or higher, or has no schema line (the user's file; warns).
write_env() {
  local home env_file first schema
  mkdir -p "${RNF_HOME}"
  home="$(cd "${RNF_HOME}" && pwd)"
  env_file="${home}/env.sh"
  if [ -f "${env_file}" ]; then
    first="$(head -n 1 "${env_file}")"
    if ! printf '%s\n' "$first" | grep -Eq '^# rn-forge home environment, schema [0-9]+\.'; then
      home_msg warning "${env_file} has no rn-forge schema line; left it alone"
      return 0
    fi
    schema="$(printf '%s\n' "$first" | sed -E 's/^# rn-forge home environment, schema ([0-9]+)\..*/\1/')"
    if [ "$schema" -ge 1 ]; then
      return 0
    fi
  fi
  local tmp
  tmp="$(mktemp "${home}/.env.sh.XXXXXX")"
  cat >"${tmp}" <<ENV
# rn-forge home environment, schema 1. Written by rn-forge installers; do not edit.
# Source it from your shell's rc file, before compinit: source "${home}/env.sh"
export RNF_HOME="${home}"
case ":\${PATH}:" in
  *":\${RNF_HOME}/bin:"*) ;;
  *) export PATH="\${RNF_HOME}/bin:\${PATH}" ;;
esac
if [ -n "\${ZSH_VERSION:-}" ]; then
  fpath=("\${RNF_HOME}/completions" "\${fpath[@]}")
fi
ENV
  mv "${tmp}" "${env_file}"
}

# Prints how to source env.sh unless ${RNF_HOME}/bin is already on PATH.
env_hint() {
  local home entry
  home="$(cd "${RNF_HOME}" && pwd)"
  local IFS=:
  for entry in ${PATH}; do
    [ "${entry%/}" = "${home}/bin" ] && return 0
  done
  unset IFS
  home_msg notice "${home}/bin is not on PATH. To use it in this shell, run:"
  home_msg notice "  source \"${home}/env.sh\""
  home_msg notice "and add that line to your shell's rc file, before compinit."
}

# Downloads the release tarball and re-runs the install.sh it contains.
# Used when this script has no sibling dist tree — i.e. curled standalone.
#
# Uses plain `echo ... >&2` rather than log_* throughout: the bundle (which
# defines log_*) isn't sourced until the direct-install path below runs, and
# that only happens on the re-exec of the extracted install.sh, not here.
fetch_and_install() {
  if ! command -v curl >/dev/null 2>&1; then
    echo "install.sh: curl is required" >&2
    exit 1
  fi

  local url
  if [ -n "${RNF_VERSION:-}" ]; then
    url="${RNF_UPDATE_URL:-https://github.com/${RNF_GITHUB_ORG}/shkit/releases/download/v${RNF_VERSION}/shkit.tar.gz}"
  else
    url="${RNF_UPDATE_URL:-https://github.com/${RNF_GITHUB_ORG}/shkit/releases/latest/download/shkit.tar.gz}"
  fi

  local tmp
  tmp="$(mktemp -d)" || exit 1
  trap 'rm -rf "${tmp}"' EXIT

  echo "install.sh: downloading ${url}" >&2
  if ! curl -fsSL "$url" -o "${tmp}/shkit.tar.gz"; then
    echo "install.sh: download failed: ${url}" >&2
    exit 1
  fi

  # 2>/dev/null here means a missing .sha256 (expected for older releases)
  # and a network failure fetching it both fall through to "skipping
  # verification" below — the tarball download above already proved network
  # access works, so this is treated as best-effort, not required.
  if curl -fsSL "${url}.sha256" -o "${tmp}/shkit.tar.gz.sha256" 2>/dev/null; then
    local expected actual
    expected="$(awk '{print $1}' "${tmp}/shkit.tar.gz.sha256")"
    actual="$(sha256_of "${tmp}/shkit.tar.gz")"
    if [ "$expected" != "$actual" ]; then
      echo "install.sh: checksum mismatch for ${url}" >&2
      exit 1
    fi
  else
    echo "install.sh: no checksum found at ${url}.sha256, skipping verification" >&2
  fi

  if ! tar -xzf "${tmp}/shkit.tar.gz" -C "$tmp" 2>/dev/null ||
    [ ! -f "${tmp}/VERSION" ] || ! grep -q '^_RNF_VERSION=' "${tmp}/shkit.sh" 2>/dev/null; then
    echo "install.sh: download is not a shkit dist: ${url}" >&2
    exit 1
  fi

  local new_version current_version
  new_version="v$(read_dist_version "${tmp}/VERSION")"
  current_version=""
  if [ -f "${RNF_HOME}/shkit/current/VERSION" ]; then
    current_version="v$(read_dist_version "${RNF_HOME}/shkit/current/VERSION")"
  fi
  if [ "${new_version}" = "${current_version}" ]; then
    echo "install.sh: already up to date: ${current_version}" >&2
    write_env
    env_hint
    return 0
  fi

  RNF_HOME="${RNF_HOME}" bash "${tmp}/install.sh"
}

if [ "$FORCE_FETCH" = "1" ] || [ -z "${SRC_ROOT}" ] ||
  [ ! -f "${SRC_ROOT}/shkit.sh" ] || [ ! -f "${SRC_ROOT}/VERSION" ]; then
  fetch_and_install
  exit 0
fi

# Source the bundle being installed for log_* helpers.
. "${SRC_ROOT}/shkit.sh"

DIST_VERSION="v$(read_dist_version "${SRC_ROOT}/VERSION")"
PRODUCT_HOME="${RNF_HOME}/shkit"
DIST_PATH="${PRODUCT_HOME}/${DIST_VERSION}"
LOCK_DIR="${PRODUCT_HOME}/.lock"

# Serializes concurrent installs (e.g. parallel CI jobs on a shared, cached
# $RNF_HOME) via a mkdir-based lock — portable across macOS/Linux, unlike
# flock. Fails after a bounded wait rather than deleting an unknown lock and
# racing an active slow install.
#
# LOCK_DIR is a script-global, not a local — the release trap fires at
# script EXIT, after this function has already returned and any local
# would be out of scope (silently expanding to empty, making `rm -rf`
# a no-op and leaking the lock).
acquire_install_lock() {
  local waited=0
  while ! mkdir "${LOCK_DIR}" 2>/dev/null; do
    if [ "$waited" -eq 0 ]; then
      log_info "Waiting for install lock ${LOCK_DIR} (held by another install) ..."
    fi
    if [ "$waited" -ge "$RNF_INSTALL_LOCK_TIMEOUT" ]; then
      echo "install.sh: could not acquire install lock ${LOCK_DIR}" >&2
      exit 1
    fi
    sleep 1
    waited=$((waited + 1))
  done
  trap 'rm -rf "${LOCK_DIR}"' EXIT
}

install_dist() {
  log_info "Installing distribution ${DIST_VERSION} ..."
  mkdir -p "${RNF_HOME}/bin" "${RNF_HOME}/completions" "${PRODUCT_HOME}"
  acquire_install_lock

  # canonicalize before comparing — SRC_ROOT is fully resolved, DIST_PATH may not be
  if [ "${SRC_ROOT}" != "$(cd "${DIST_PATH}" 2>/dev/null && pwd -P)" ]; then
    # Build the new version in a scratch dir first, then swap it into place
    # with rm+mv (fast, same-filesystem) instead of rm-then-cp-in-place — a
    # failed cp only ever leaves the scratch dir broken, never DIST_PATH.
    log_info "Copying ${DIST_VERSION} into ${DIST_PATH} ..."
    local tmp_dist="${PRODUCT_HOME}/.work/${DIST_VERSION#v}-$$"
    rm -rf "${tmp_dist}"
    mkdir -p "${tmp_dist}"
    cp -R "${SRC_ROOT}/." "${tmp_dist}/"
    rm -rf "${DIST_PATH}"
    mv "${tmp_dist}" "${DIST_PATH}"
    rmdir "${PRODUCT_HOME}/.work" 2>/dev/null || true
  else
    log_info "${DIST_PATH} already holds ${DIST_VERSION}, skipping copy"
  fi

  log_info "Linking ${PRODUCT_HOME}/current -> ${DIST_VERSION}, ${RNF_HOME}/bin/rnfshk and ${RNF_HOME}/completions/_rnfshk"
  ln -sfn "${DIST_VERSION}" "${PRODUCT_HOME}/current"
  ln -sfn "../shkit/current/rnfshk.sh" "${RNF_HOME}/bin/rnfshk"
  ln -sfn "../shkit/current/completions/_rnfshk" "${RNF_HOME}/completions/_rnfshk"
  write_env
}

migrate_legacy() {
  # one-time cleanup of the pre-0.2.0 single-file install
  if [ -f "${RNF_HOME}/rn-forge.sh" ] && [ ! -L "${RNF_HOME}/rn-forge.sh" ]; then
    log_info "Removing legacy ${RNF_HOME}/rn-forge.sh ..."
    rm -f "${RNF_HOME}/rn-forge.sh"
  fi
}

install_dist
migrate_legacy
log_success "shkit installed (current -> ${DIST_VERSION})"
env_hint
