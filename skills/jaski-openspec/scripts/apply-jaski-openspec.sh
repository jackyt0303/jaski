#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ASSETS_DIR="${SKILL_DIR}/assets"

WITH_SCHEMA=false
INIT_TOOLS="none"
NO_INIT=false

usage() {
  cat <<'EOF'
Usage: apply-jaski-openspec.sh [options]

Initialize OpenSpec (if missing) and apply Jaski's OpenSpec configuration
(openspec/config.yaml and AGENTS.md, plus optional forked schema) to the
current directory. Run this script from inside your target repository.

Options:
  --tools <tools>    Passed to `openspec init --tools` on fresh repos (default: none)
  --no-init          Skip automatic `openspec init` on fresh repos
  --with-schema      Install/update openspec/schemas/jaski/ and set schema: jaski
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tools)
      if [[ $# -lt 2 ]]; then
        echo "[error] --tools requires a value (e.g. none, all, antigravity,claude)." >&2
        exit 1
      fi
      INIT_TOOLS="$2"
      shift 2
      ;;
    --no-init)
      NO_INIT=true
      shift
      ;;
    --with-schema)
      WITH_SCHEMA=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "[error] Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# Validate required skill files and assets before touching the target repo.
MISSING_REQUIRED=false

require_file() {
  local label="$1"
  local path="$2"
  if [[ ! -f "${path}" ]]; then
    echo "[error] Missing required ${label}: ${path}" >&2
    MISSING_REQUIRED=true
  fi
}

require_dir() {
  local label="$1"
  local path="$2"
  if [[ ! -d "${path}" ]]; then
    echo "[error] Missing required ${label}: ${path}" >&2
    MISSING_REQUIRED=true
  fi
}

require_file "skill file" "${SKILL_DIR}/SKILL.md"
require_dir "assets directory" "${ASSETS_DIR}"
require_file "asset file" "${ASSETS_DIR}/config.yaml"
require_file "asset file" "${ASSETS_DIR}/AGENTS.md"

if [[ "${WITH_SCHEMA}" == "true" ]]; then
  require_file "schema file" "${ASSETS_DIR}/schemas/jaski/schema.yaml"
  require_file "schema template" "${ASSETS_DIR}/schemas/jaski/templates/proposal.md"
  require_file "schema template" "${ASSETS_DIR}/schemas/jaski/templates/spec.md"
  require_file "schema template" "${ASSETS_DIR}/schemas/jaski/templates/design.md"
  require_file "schema template" "${ASSETS_DIR}/schemas/jaski/templates/tasks.md"
  if ! command -v python3 >/dev/null 2>&1; then
    echo "[error] Missing required tool 'python3' (needed for --with-schema to update openspec/config.yaml)." >&2
    MISSING_REQUIRED=true
  fi
fi

if [[ "${MISSING_REQUIRED}" == "true" ]]; then
  exit 1
fi

if [[ ! -e ".git" ]]; then
  echo "[warn] Current directory ($(pwd)) does not appear to be a git repository root (.git not found); continuing anyway." >&2
fi

CONFIG_DEST="openspec/config.yaml"
HAD_PREEXISTING_CONFIG=false
if [[ -e "${CONFIG_DEST}" ]]; then
  HAD_PREEXISTING_CONFIG=true
fi

if [[ "${NO_INIT}" != "true" && ! -d "openspec/specs" && ! -d "openspec/changes" ]]; then
  if command -v openspec >/dev/null 2>&1; then
    openspec init --tools "${INIT_TOOLS}" --no-animation --no-copilot-cloud .
    echo "[ok] Initialized OpenSpec in $(pwd) (tools=${INIT_TOOLS})"
    if [[ "${INIT_TOOLS}" == "none" ]]; then
      echo "[tip] Pass --tools <list> (e.g. --tools antigravity,claude) to also generate tool-specific OpenSpec slash commands."
    fi
  else
    echo "[warn] 'openspec' CLI not found on PATH; creating minimal openspec/{specs,changes} directories. Run 'openspec init' later for full CLI tooling." >&2
    mkdir -p "openspec/specs" "openspec/changes"
  fi
fi

mkdir -p "openspec"

if [[ "${HAD_PREEXISTING_CONFIG}" == "true" ]]; then
  echo "[warn] Updating existing ${CONFIG_DEST}" >&2
  cp "${ASSETS_DIR}/config.yaml" "${CONFIG_DEST}"
  echo "[ok] Updated ${CONFIG_DEST}"
else
  cp "${ASSETS_DIR}/config.yaml" "${CONFIG_DEST}"
  echo "[ok] Wrote ${CONFIG_DEST}"
fi

AGENTS_DEST="AGENTS.md"
if [[ -e "${AGENTS_DEST}" ]]; then
  echo "[warn] Updating existing ${AGENTS_DEST}" >&2
  cp "${ASSETS_DIR}/AGENTS.md" "${AGENTS_DEST}"
  echo "[ok] Updated ${AGENTS_DEST}"
else
  cp "${ASSETS_DIR}/AGENTS.md" "${AGENTS_DEST}"
  echo "[ok] Wrote ${AGENTS_DEST}"
fi

if [[ "${WITH_SCHEMA}" == "true" ]]; then
  SCHEMA_DEST="openspec/schemas/jaski"
  if [[ -e "${SCHEMA_DEST}" ]]; then
    echo "[warn] Updating existing ${SCHEMA_DEST}" >&2
  fi
  mkdir -p "openspec/schemas"
  rm -rf "${SCHEMA_DEST}"
  cp -R "${ASSETS_DIR}/schemas/jaski" "${SCHEMA_DEST}"
  echo "[ok] Installed ${SCHEMA_DEST}"

  python3 - "${CONFIG_DEST}" <<'PY'
import re, sys
path = sys.argv[1]
text = open(path, "r", encoding="utf-8").read()
updated = re.sub(r"^schema:\s*spec-driven\s*$", "schema: jaski", text, count=1, flags=re.MULTILINE)
with open(path, "w", encoding="utf-8") as f:
    f.write(updated)
PY
  echo "[ok] Set schema: jaski in ${CONFIG_DEST}"
fi
