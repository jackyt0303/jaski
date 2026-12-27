#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSETS_DIR="$(cd "${SCRIPT_DIR}/../assets" && pwd)"

TARGET_DIR="."
WITH_SCHEMA=false
WITH_AGENTS_MD=false
FORCE=false
INIT_TOOLS="none"
NO_INIT=false

usage() {
  cat <<'EOF'
Usage: apply-jaski-openspec.sh [options]

Initialize OpenSpec (if missing) and apply Jaski's OpenSpec configuration
(and optionally forked schema and AGENTS.md) to a target repository.
Existing files are never overwritten unless --force is set.

Options:
  --target <dir>     Target repository directory (default: .)
  --tools <tools>    Passed to `openspec init --tools` on fresh repos (default: none)
  --no-init          Skip automatic `openspec init` on fresh repos
  --with-schema      Install openspec/schemas/jaski/ and set schema: jaski
  --with-agents-md   Install root AGENTS.md template
  --force            Overwrite existing config.yaml, AGENTS.md, or schema dir
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      if [[ $# -lt 2 ]]; then
        echo "Error: --target requires a directory argument." >&2
        exit 1
      fi
      TARGET_DIR="$2"
      shift 2
      ;;
    --tools)
      if [[ $# -lt 2 ]]; then
        echo "Error: --tools requires a value (e.g. none, all, antigravity,claude)." >&2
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
    --with-agents-md)
      WITH_AGENTS_MD=true
      shift
      ;;
    --force)
      FORCE=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

CONFIG_DEST="${TARGET_DIR}/openspec/config.yaml"
HAD_PREEXISTING_CONFIG=false
if [[ -e "${CONFIG_DEST}" ]]; then
  HAD_PREEXISTING_CONFIG=true
fi

if [[ "${NO_INIT}" != "true" && ! -d "${TARGET_DIR}/openspec/specs" && ! -d "${TARGET_DIR}/openspec/changes" ]]; then
  mkdir -p "${TARGET_DIR}"
  if command -v openspec >/dev/null 2>&1; then
    openspec init --tools "${INIT_TOOLS}" --no-animation --no-copilot-cloud "${TARGET_DIR}"
    echo "[ok] Initialized OpenSpec in ${TARGET_DIR} (tools=${INIT_TOOLS})"
    if [[ "${INIT_TOOLS}" == "none" ]]; then
      echo "[tip] Pass --tools <list> (e.g. --tools antigravity,claude) to also generate tool-specific OpenSpec slash commands."
    fi
  else
    echo "[warn] 'openspec' CLI not found on PATH; creating minimal openspec/{specs,changes} directories. Run 'openspec init' later for full CLI tooling."
    mkdir -p "${TARGET_DIR}/openspec/specs" "${TARGET_DIR}/openspec/changes"
  fi
fi

mkdir -p "${TARGET_DIR}/openspec"
CONFIG_WRITTEN=false

if [[ "${HAD_PREEXISTING_CONFIG}" == "true" && "${FORCE}" != "true" ]]; then
  echo "[skip] ${CONFIG_DEST} already exists (pass --force to overwrite)."
else
  cp "${ASSETS_DIR}/config.yaml" "${CONFIG_DEST}"
  CONFIG_WRITTEN=true
  echo "[ok] Wrote ${CONFIG_DEST}"
fi

if [[ "${WITH_SCHEMA}" == "true" ]]; then
  SCHEMA_DEST="${TARGET_DIR}/openspec/schemas/jaski"
  if [[ -e "${SCHEMA_DEST}" && "${FORCE}" != "true" ]]; then
    echo "[skip] ${SCHEMA_DEST} already exists (pass --force to overwrite)."
  else
    mkdir -p "${TARGET_DIR}/openspec/schemas"
    rm -rf "${SCHEMA_DEST}"
    cp -R "${ASSETS_DIR}/schemas/jaski" "${SCHEMA_DEST}"
    echo "[ok] Installed ${SCHEMA_DEST}"
  fi

  if [[ "${CONFIG_WRITTEN}" == "true" ]]; then
    python3 - "${CONFIG_DEST}" <<'PY'
import re, sys
path = sys.argv[1]
text = open(path, "r", encoding="utf-8").read()
updated = re.sub(r"^schema:\s*spec-driven\s*$", "schema: jaski", text, count=1, flags=re.MULTILINE)
with open(path, "w", encoding="utf-8") as f:
    f.write(updated)
PY
    echo "[ok] Set schema: jaski in ${CONFIG_DEST}"
  else
    echo "[note] ${CONFIG_DEST} was preserved; set 'schema: jaski' manually or re-run with --force."
  fi
fi

if [[ "${WITH_AGENTS_MD}" == "true" ]]; then
  AGENTS_DEST="${TARGET_DIR}/AGENTS.md"
  if [[ -e "${AGENTS_DEST}" && "${FORCE}" != "true" ]]; then
    echo "[skip] ${AGENTS_DEST} already exists (pass --force to overwrite)."
  else
    cp "${ASSETS_DIR}/AGENTS.md" "${AGENTS_DEST}"
    echo "[ok] Wrote ${AGENTS_DEST}"
  fi
fi
