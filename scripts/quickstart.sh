#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="110"
SKILL_SLUG="tst-legacy-code-characterization"
REPO_URL="https://github.com/vbc-official/tst-legacy-code-characterization.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Legacy Target" "File path, function/class name, and call sites of the legacy component."
  printf '  - %s: %s\n' "Input Matrix" "Representative real-world inputs, feature flags, and boundary combinations."
  printf '  - %s: %s\n' "Side-Effect Seams" "Global singletons, static DB calls, clocks, or file writes that block in-process testing."
  printf '  - %s: %s\n' "Known Quirks" "Suspected bugs or edge behaviors that callers may currently depend on."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Characterization test suite capturing actual current outputs across branches."
  printf '%s\n' "2. [ ] Documented list of any surprising legacy behaviors observed."
  printf '%s\n' "3. [ ] Branch coverage report confirming the target legacy code is covered."
  printf '%s\n' "4. [ ] Safe refactoring completed with all characterization tests passing."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
