#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SKILLS_DIR="${REPO_ROOT}/skills"

TARGET_DIR="${CODEX_HOME:-${HOME}/.codex}/skills"
TARGET_PRESET="codex"
MODE="copy"
ACTION="install"
DRY_RUN=0
REQUESTED_SKILLS=()

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [OPTIONS] [SKILL...]

Install, symlink, list, or uninstall Serenity Skills.

Options:
  --codex           Install to ${CODEX_HOME:-$HOME/.codex}/skills (default)
  --claude          Install to $HOME/.claude/skills
  --agents          Install to $HOME/.agents/skills
  --target <dir>    Install to a custom directory
  --mode copy|link  Copy skill folders (default) or create symlinks for live updates
  --list            List available skills in this repository and exit
  --uninstall       Remove selected skills (or all repo skills) from the target
  --dry-run         Print planned actions without modifying the filesystem
  -h, --help        Show this help message and exit

Examples:
  ./scripts/install.sh
  ./scripts/install.sh --mode link
  ./scripts/install.sh --claude serenity-alpha tam-adj-peg
  ./scripts/install.sh --target /tmp/my-skills --dry-run
  ./scripts/install.sh --uninstall serenity-alpha
EOF
}

die() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

discover_skills() {
  local dir
  DISCOVERED_SKILLS=()
  [[ -d "${SKILLS_DIR}" ]] || die "skills directory not found: ${SKILLS_DIR}"
  while IFS= read -r dir; do
    [[ -n "${dir}" ]] || continue
    DISCOVERED_SKILLS+=("$(basename "${dir}")")
  done < <(
    find "${SKILLS_DIR}" -mindepth 1 -maxdepth 1 -type d | sort
  )

  local valid=()
  local name
  for name in "${DISCOVERED_SKILLS[@]}"; do
    if [[ -f "${SKILLS_DIR}/${name}/SKILL.md" ]]; then
      valid+=("${name}")
    fi
  done
  DISCOVERED_SKILLS=("${valid[@]}")
  [[ ${#DISCOVERED_SKILLS[@]} -gt 0 ]] || die "no valid skills found in ${SKILLS_DIR}"
}

is_valid_skill() {
  local candidate="$1"
  local name
  for name in "${DISCOVERED_SKILLS[@]}"; do
    if [[ "${name}" == "${candidate}" ]]; then
      return 0
    fi
  done
  return 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --codex)
      TARGET_DIR="${CODEX_HOME:-${HOME}/.codex}/skills"
      TARGET_PRESET="codex"
      shift
      ;;
    --claude)
      TARGET_DIR="${HOME}/.claude/skills"
      TARGET_PRESET="claude"
      shift
      ;;
    --agents)
      TARGET_DIR="${HOME}/.agents/skills"
      TARGET_PRESET="agents"
      shift
      ;;
    --target)
      [[ $# -ge 2 ]] || die "--target requires a directory path"
      [[ -n "$2" ]] || die "--target directory cannot be empty"
      TARGET_DIR="$2"
      TARGET_PRESET="custom"
      shift 2
      ;;
    --target=*)
      TARGET_DIR="${1#--target=}"
      [[ -n "${TARGET_DIR}" ]] || die "--target directory cannot be empty"
      TARGET_PRESET="custom"
      shift
      ;;
    --mode)
      [[ $# -ge 2 ]] || die "--mode requires 'copy' or 'link'"
      MODE="$2"
      shift 2
      ;;
    --mode=*)
      MODE="${1#--mode=}"
      shift
      ;;
    --list)
      ACTION="list"
      shift
      ;;
    --uninstall)
      ACTION="uninstall"
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      while [[ $# -gt 0 ]]; do
        REQUESTED_SKILLS+=("$1")
        shift
      done
      ;;
    -*)
      die "unknown option: $1 (use --help for usage)"
      ;;
    *)
      REQUESTED_SKILLS+=("$1")
      shift
      ;;
  esac
done

case "${MODE}" in
  copy|link) ;;
  *) die "invalid mode '${MODE}'; expected 'copy' or 'link'" ;;
esac

discover_skills

if [[ "${ACTION}" == "list" ]]; then
  printf 'Available Serenity Skills (%d):\n' "${#DISCOVERED_SKILLS[@]}"
  for skill in "${DISCOVERED_SKILLS[@]}"; do
    printf '  - %s\n' "${skill}"
  done
  exit 0
fi

# Determine skills to operate on and validate every requested name first.
SELECTED_SKILLS=()
if [[ ${#REQUESTED_SKILLS[@]} -eq 0 ]]; then
  SELECTED_SKILLS=("${DISCOVERED_SKILLS[@]}")
else
  for skill in "${REQUESTED_SKILLS[@]}"; do
    if ! is_valid_skill "${skill}"; then
      die "unknown skill '${skill}'. Run with --list to see available skills."
    fi
    # Deduplicate while preserving order.
    already_added=0
    for existing in "${SELECTED_SKILLS[@]:-}"; do
      if [[ "${existing}" == "${skill}" ]]; then
        already_added=1
        break
      fi
    done
    if [[ ${already_added} -eq 0 ]]; then
      SELECTED_SKILLS+=("${skill}")
    fi
  done
fi

[[ -n "${TARGET_DIR}" && "${TARGET_DIR}" != "/" ]] || die "refusing to operate on unsafe target directory: '${TARGET_DIR}'"

if [[ "${DRY_RUN}" -eq 1 ]]; then
  printf '[dry-run] Target (%s): %s\n' "${TARGET_PRESET}" "${TARGET_DIR}"
fi

if [[ "${ACTION}" == "uninstall" ]]; then
  for skill in "${SELECTED_SKILLS[@]}"; do
    # Extra guard: never touch anything outside validated repo skill names.
    [[ -n "${skill}" && "${skill}" != "." && "${skill}" != ".." ]] || die "unsafe skill name: '${skill}'"
    dest="${TARGET_DIR}/${skill}"
    if [[ -e "${dest}" || -L "${dest}" ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        printf '[dry-run] remove %s\n' "${dest}"
      else
        rm -rf "${dest}"
        printf 'Removed %s\n' "${dest}"
      fi
    else
      printf 'Not installed (skipped): %s\n' "${dest}"
    fi
  done
  exit 0
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  printf '[dry-run] mkdir -p %s\n' "${TARGET_DIR}"
else
  mkdir -p "${TARGET_DIR}"
fi

for skill in "${SELECTED_SKILLS[@]}"; do
  [[ -n "${skill}" && "${skill}" != "." && "${skill}" != ".." ]] || die "unsafe skill name: '${skill}'"
  src="${SKILLS_DIR}/${skill}"
  dest="${TARGET_DIR}/${skill}"

  if [[ "${DRY_RUN}" -eq 1 ]]; then
    if [[ -e "${dest}" || -L "${dest}" ]]; then
      printf '[dry-run] replace %s\n' "${dest}"
    fi
    if [[ "${MODE}" == "link" ]]; then
      printf '[dry-run] ln -s %s %s\n' "${src}" "${dest}"
    else
      printf '[dry-run] cp -R %s %s\n' "${src}" "${dest}"
    fi
    continue
  fi

  if [[ -e "${dest}" || -L "${dest}" ]]; then
    rm -rf "${dest}"
  fi

  if [[ "${MODE}" == "link" ]]; then
    ln -s "${src}" "${dest}"
    printf 'Linked %s -> %s\n' "${dest}" "${src}"
  else
    cp -R "${src}" "${dest}"
    printf 'Installed %s -> %s\n' "${skill}" "${dest}"
  fi
done

if [[ "${DRY_RUN}" -eq 0 ]]; then
  printf '\nDone (%s mode, %d skill(s)). Restart your agent if newly added skills do not appear.\n' \
    "${MODE}" "${#SELECTED_SKILLS[@]}"
fi
