#!/usr/bin/env bash
# Installateur / desinstallateur de la traduction francaise de Thank You Bus Driver (Linux).
# Usage : ./install-linux.sh [install|uninstall|status] [--path DOSSIER_PAKS]
# Sans argument : menu interactif.
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="$SCRIPT_DIR/mod"
MOD_FILES=(
  ThankYouBusDriver_French_P.pak
  ThankYouBusDriver_French_P.utoc
  ThankYouBusDriver_French_P.ucas
)
GAME_REL="steamapps/common/Thank You Bus Driver/ThankYouBusDriver/Content/Paks"

say() { printf '%s\n' "$*"; }
err() { printf '%s\n' "$*" >&2; }

find_game() {
  local vdf lib vdfs=(
    "$HOME/.steam/steam/steamapps/libraryfolders.vdf"
    "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf"
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/libraryfolders.vdf"
  )
  for vdf in "${vdfs[@]}"; do
    [ -f "$vdf" ] || continue
    while IFS= read -r lib; do
      [ -n "$lib" ] && [ -d "$lib/$GAME_REL" ] && { printf '%s\n' "$lib/$GAME_REL"; return 0; }
    done < <(sed -n 's/^[[:space:]]*"path"[[:space:]]*"\(.*\)".*/\1/p' "$vdf")
  done
  local base dir
  for base in /run/media /media /mnt; do
    [ -d "$base" ] || continue
    while IFS= read -r dir; do
      [ -d "$dir/$GAME_REL" ] && { printf '%s\n' "$dir/$GAME_REL"; return 0; }
    done < <(find "$base" -maxdepth 3 -type d -name steamapps 2>/dev/null)
  done
  return 1
}

# Retourne 0 si le jeu tourne.
game_running() {
  pgrep -f 'ThankYouBusDriver-Win64-Shipping' >/dev/null 2>&1
}

check_payload() {
  local f
  for f in "${MOD_FILES[@]}"; do
    if [ ! -f "$MOD_DIR/$f" ]; then
      err "Fichier du mod manquant : $MOD_DIR/$f"
      return 1
    fi
  done
  return 0
}

# $1 = dossier Paks (ou vide pour detection automatique)
resolve_paks() {
  if [ -n "${1:-}" ]; then
    printf '%s\n' "$1"
    return 0
  fi
  local found
  found="$(find_game)" || return 1
  printf '%s\n' "$found"
}

do_install() {
  local paks="$1" f
  check_payload || return 1
  if game_running; then
    err "Le jeu est lance. Ferme Thank You Bus Driver puis relance l'installation."
    return 1
  fi
  if ! [ -d "$paks" ]; then
    err "Dossier introuvable : $paks"
    return 1
  fi
  local spanish
  spanish="$(find "$paks" -maxdepth 1 -name 'ThankYouBusDriver_Spanish_*' 2>/dev/null | head -n 1)"
  if [ -n "$spanish" ]; then
    err "Le mod espagnol est installe dans ce dossier (ThankYouBusDriver_Spanish_*)."
    err "Desinstalle-le d'abord : les deux mods ne peuvent pas cohabiter."
    return 1
  fi
  for f in "${MOD_FILES[@]}"; do
    cp -f "$MOD_DIR/$f" "$paks/$f" || { err "Copie impossible : $f"; return 1; }
    if ! cmp -s "$MOD_DIR/$f" "$paks/$f"; then
      err "Verification echouee apres copie : $f"
      return 1
    fi
  done
  say "Traduction francaise installee dans : $paks"
  say "Lance le jeu : les textes doivent etre en francais."
  return 0
}

do_uninstall() {
  local paks="$1" f removed=0
  if game_running; then
    err "Le jeu est lance. Ferme Thank You Bus Driver puis relance la desinstallation."
    return 1
  fi
  if ! [ -d "$paks" ]; then
    err "Dossier introuvable : $paks"
    return 1
  fi
  for f in "${MOD_FILES[@]}"; do
    if [ -e "$paks/$f" ]; then
      rm -f -- "$paks/$f" && removed=$((removed + 1))
    fi
  done
  if [ "$removed" -eq 0 ]; then
    say "Rien a desinstaller : la traduction n'est pas installee dans $paks"
  else
    say "Traduction francaise desinstallee ($removed fichier(s) supprime(s))."
    say "Le jeu est revenu a l'anglais."
  fi
  return 0
}

do_status() {
  local paks="$1" f state
  if ! [ -d "$paks" ]; then
    err "Dossier introuvable : $paks"
    return 1
  fi
  say "Dossier : $paks"
  for f in "${MOD_FILES[@]}"; do
    if [ ! -e "$paks/$f" ]; then
      state="absent"
    elif cmp -s "$MOD_DIR/$f" "$paks/$f"; then
      state="installe (identique au mod)"
    else
      state="present mais different du mod (jeu mis a jour ?)"
    fi
    printf '  %-40s %s\n' "$f" "$state"
  done
  return 0
}

usage() {
  say "Usage : $0 [install|uninstall|status] [--path DOSSIER_PAKS]"
  say "Sans argument : menu interactif."
  say "DOSSIER_PAKS = .../ThankYouBusDriver/Content/Paks (détecté automatiquement sinon)."
}

main() {
  local action="" custom_path=""
  while [ $# -gt 0 ]; do
    case "$1" in
      install|uninstall|status) action="$1" ;;
      --path)
        shift
        [ $# -gt 0 ] || { err "--path attend un dossier"; return 2; }
        custom_path="$1"
        ;;
      -h|--help) usage; return 0 ;;
      *) err "Option inconnue : $1"; usage; return 2 ;;
    esac
    shift
  done

  local paks
  if ! paks="$(resolve_paks "$custom_path")"; then
    if [ -n "$action" ] || ! [ -t 0 ]; then
      err "Jeu introuvable automatiquement. Relance avec --path DOSSIER_PAKS."
      return 1
    fi
    err "Jeu introuvable automatiquement."
    read -r -p "Chemin du dossier Paks : " custom_path || return 1
    paks="$(resolve_paks "$custom_path")" || { err "Dossier invalide."; return 1; }
  fi

  if [ -z "$action" ]; then
    if ! [ -t 0 ]; then usage; return 2; fi
    say "=== Thank You Bus Driver - traduction francaise ==="
    say "Dossier : $paks"
    say "  1) Installer"
    say "  2) Desinstaller"
    say "  3) Etat"
    local choice
    read -r -p "Choix [1-3] : " choice || return 0
    case "$choice" in
      1) action=install ;;
      2) action=uninstall ;;
      3) action=status ;;
      *) err "Choix invalide."; return 2 ;;
    esac
  fi

  case "$action" in
    install) do_install "$paks" ;;
    uninstall) do_uninstall "$paks" ;;
    status) do_status "$paks" ;;
  esac
}

main "$@"
