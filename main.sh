#!/usr/bin/env bash

set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="${RICE_BACKUP_DIR:-$HOME/rice-backups}"
DOTFILES_DIR="${RICE_DOTFILES_DIR:-$HOME/Projects/RiceBackupScript/}" # optional: set to your git dotfiles repo path
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
ARCHIVE_NAME="rice_backup_${TIMESTAMP}.tar.gz"

CONFIG_DIRS=(
  nvim
  fastfetch
  fish
  hypr
  swaync
  kitty
  waybar
  wofi
  gtk-3.0
  gtk-4.0
  fontconfig
  custom_scripts
)

HOME_EXTRAS=(
  .bashrc
  .profile
)

# ── Colors ────────────────────────────────────────────────────────────────────

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Helpers ───────────────────────────────────────────────────────────────────

log() { echo -e "${CYAN}${BOLD}[rice]${RESET} $*"; }
success() { echo -e "${GREEN}✔${RESET} $*"; }
warn() { echo -e "${YELLOW}⚠${RESET}  $*"; }
error() { echo -e "${RED}✖${RESET}  $*" >&2; }

# ── Main ──────────────────────────────────────────────────────────────────────

backup_to_archive() {
  log "Creating backup archive: ${BOLD}${ARCHIVE_NAME}${RESET}"
  mkdir -p "$BACKUP_DIR"

  TMPDIR=$(mktemp -d)
  STAGING="$TMPDIR/rice_${TIMESTAMP}"
  mkdir -p "$STAGING/.config"

  # Back up ~/.config dirs
  for dir in "${CONFIG_DIRS[@]}"; do
    src="${CONFIG_HOME}/${dir}"
    if [[ -d "$src" ]]; then
      cp -r "$src" "$STAGING/.config/${dir}"
      success "Backed up ~/.config/${dir}"
    else
      warn "Not found, skipping: ~/.config/${dir}"
    fi
  done

  # Back up home extras
  for item in "${HOME_EXTRAS[@]}"; do
    src="${HOME}/${item}"
    if [[ -e "$src" ]]; then
      cp -r "$src" "$STAGING/${item}"
      success "Backed up ~/${item}"
    else
      warn "Not found, skipping: ~/${item}"
    fi
  done

  # Compress
  tar -czf "${BACKUP_DIR}/${ARCHIVE_NAME}" -C "$TMPDIR" "rice_${TIMESTAMP}"
  rm -rf "$TMPDIR"

  success "Archive saved to: ${BOLD}${BACKUP_DIR}/${ARCHIVE_NAME}${RESET}"
  log "Size: $(du -sh "${BACKUP_DIR}/${ARCHIVE_NAME}" | cut -f1)"
}

backup_to_dotfiles() {
  log "Syncing to dotfiles repo: ${BOLD}${DOTFILES_DIR}${RESET}"

  if [[ ! -d "$DOTFILES_DIR" ]]; then
    error "Dotfiles directory not found: ${DOTFILES_DIR}"
    exit 1
  fi

  mkdir -p "${DOTFILES_DIR}/.config"

  for dir in "${CONFIG_DIRS[@]}"; do
    src="${CONFIG_HOME}/${dir}"
    dest="${DOTFILES_DIR}/.config/${dir}"
    if [[ -d "$src" ]]; then
      rsync -a --delete "$src/" "$dest/"
      success "Synced ~/.config/${dir}"
    else
      warn "Not found, skipping: ~/.config/${dir}"
    fi
  done

  for item in "${HOME_EXTRAS[@]}"; do
    src="${HOME}/${item}"
    if [[ -e "$src" ]]; then
      cp -r "$src" "${DOTFILES_DIR}/${item}"
      success "Synced ~/${item}"
    fi
  done

  # Auto-commit if it's a git repo
  if git -C "$DOTFILES_DIR" rev-parse --is-inside-work-tree &>/dev/null; then
    log "Committing to git..."
    git -C "$DOTFILES_DIR" add -A
    if git -C "$DOTFILES_DIR" diff --cached --quiet; then
      log "Nothing new to commit."
    else
      git -C "$DOTFILES_DIR" commit -m "rice backup: ${TIMESTAMP}"
      success "Committed changes."
    fi
  fi
}

rotate_old_backups() {
  local keep="${1:-10}"
  log "Rotating old backups (keeping last ${keep})..."
  # shellcheck disable=SC2012
  ls -t "${BACKUP_DIR}"/rice_backup_*.tar.gz 2>/dev/null |
    tail -n "+$((keep + 1))" |
    xargs -r rm --
  success "Old backups cleaned up."
}

usage() {
  echo -e "
${BOLD}Usage:${RESET} $(basename "$0") [OPTIONS]

${BOLD}Options:${RESET}
  -a, --archive        Backup to a timestamped .tar.gz archive (default)
  -d, --dotfiles       Sync to a dotfiles git repo (set RICE_DOTFILES_DIR)
  -r, --rotate [N]     Rotate old archives, keeping last N (default: 10)
  -h, --help           Show this help message

${BOLD}Environment variables:${RESET}
  RICE_BACKUP_DIR      Where archives are saved   (default: ~/rice-backups)
  RICE_DOTFILES_DIR    Path to your dotfiles repo (required for --dotfiles)

${BOLD}Examples:${RESET}
  $(basename "$0")                          # archive backup
  $(basename "$0") -d                       # sync to dotfiles repo
  RICE_DOTFILES_DIR=~/dotfiles $(basename "$0") -d
  $(basename "$0") -a -r 5                  # archive + keep last 5
"
}

# ── Argument Parsing ──────────────────────────────────────────────────────────

MODE="archive"
ROTATE=false
ROTATE_KEEP=10

while [[ $# -gt 0 ]]; do
  case "$1" in
  -a | --archive) MODE="archive" ;;
  -d | --dotfiles) MODE="dotfiles" ;;
  -r | --rotate)
    ROTATE=true
    if [[ "${2:-}" =~ ^[0-9]+$ ]]; then
      ROTATE_KEEP="$2"
      shift
    fi
    ;;
  -h | --help)
    usage
    exit 0
    ;;
  *)
    error "Unknown option: $1"
    usage
    exit 1
    ;;
  esac
  shift
done

# ── Run ───────────────────────────────────────────────────────────────────────

echo -e "\n${BOLD}╔══════════════════════════════╗${RESET}"
echo -e "${BOLD}║    🌸  Rice Backup Script    ║${RESET}"
echo -e "${BOLD}╚══════════════════════════════╝${RESET}\n"

case "$MODE" in
archive) backup_to_archive ;;
dotfiles)
  if [[ -z "$DOTFILES_DIR" ]]; then
    error "RICE_DOTFILES_DIR is not set. Use: RICE_DOTFILES_DIR=~/dotfiles $0 -d"
    exit 1
  fi
  backup_to_dotfiles
  ;;
esac

$ROTATE && rotate_old_backups "$ROTATE_KEEP"

echo -e "\n${GREEN}${BOLD}All done! Your rice is safe. 🍚${RESET}\n"
