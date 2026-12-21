#!/bin/bash

# Rails Agent Skills - Skill Catalog Validator
#
# Validates:
# - Valid JSON syntax for directory.json
# - SKILL.md frontmatter consistency
# - directory.json synchronization with disk
#
# Usage: ./scripts/validate-skills.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Counters
CHECKS_PASSED=0
CHECKS_FAILED=0

check_pass() {
  echo -e "${GREEN}✓${NC} $1"
  CHECKS_PASSED=$((CHECKS_PASSED + 1))
}

check_fail() {
  echo -e "${RED}✗${NC} $1"
  CHECKS_FAILED=$((CHECKS_FAILED + 1))
}

info() {
  echo -e "${BLUE}ℹ${NC} $1"
}

section() {
  echo ""
  echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "${BLUE}$1${NC}"
  echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

if ! command -v jq &> /dev/null; then
  echo -e "${RED}Error: jq is required but not installed.${NC}"
  echo "Install with: brew install jq (macOS) or apt-get install jq (Linux)"
  exit 1
fi

# Prefer /usr/bin/python3 (system) to avoid version-manager shims (mise,
# asdf, pyenv) that may hang on startup. Fall back to python3 on PATH.
if [ -x /usr/bin/python3 ]; then
  PYTHON=/usr/bin/python3
elif command -v python3 &> /dev/null; then
  PYTHON=python3
else
  echo -e "${RED}Error: python3 is required but not installed.${NC}"
  exit 1
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"
cd "$PROJECT_ROOT"

DIRECTORY_FILE="directory.json"

section "Validating directory.json"

if [ ! -f "$DIRECTORY_FILE" ]; then
  check_fail "File not found: $DIRECTORY_FILE"
  exit 1
fi

if jq empty "$DIRECTORY_FILE" 2>/dev/null; then
  check_pass "Valid JSON syntax"
else
  check_fail "Invalid JSON syntax"
  exit 1
fi

for field in "name" "version" "skills"; do
  if jq -e ".$field" "$DIRECTORY_FILE" > /dev/null 2>&1; then
    check_pass "Field present: $field"
  else
    check_fail "Field missing: $field"
  fi
done

if jq -e '.skills | type == "object"' "$DIRECTORY_FILE" > /dev/null 2>&1; then
  check_pass "skills is an object map"
else
  check_fail "skills must be an object map of name -> { path }"
fi

section "Validating SKILL.md Frontmatter"

# Cache the find result once — previously this was run twice (here and in the
# disk-sync section below). Stored in a newline-delimited string and replayed
# via a process substitution. Portable across bash 3.2 (macOS) and bash 4+.
DISK_SKILL_FILES_CACHE="$(find skills -name "SKILL.md" | sort)"

skill_count=0
while IFS= read -r skill_file; do
  skill_count=$((skill_count + 1))
  skill_name=$(basename "$(dirname "$skill_file")")

  if head -n 1 "$skill_file" | grep -q "^---$"; then
    check_pass "$skill_name: YAML frontmatter found"
  else
    check_fail "$skill_name: Missing YAML frontmatter start (---)"
  fi

  if grep -q "^name:" "$skill_file"; then
    check_pass "$skill_name: Has 'name' field"
  else
    check_fail "$skill_name: Missing 'name' field"
  fi

  if grep -q "^type:" "$skill_file"; then
    check_pass "$skill_name: Has 'type' field"
  else
    check_fail "$skill_name: Missing 'type' field"
  fi

  fm_name=$(awk '/^---$/{f++; next} f==1 && /^name:/{sub(/^name:[[:space:]]*/, ""); gsub(/^["'"'"']|["'"'"']$/, ""); print; exit}' "$skill_file")
  if [ -n "$fm_name" ] && [ "$fm_name" != "$skill_name" ]; then
    check_fail "$skill_name: frontmatter name ('$fm_name') does not match directory name"
  fi
done < <(printf '%s\n' "$DISK_SKILL_FILES_CACHE")

info "Total SKILL.md files found: $skill_count"

section "directory.json ↔ Disk Sync"

# directory.json maps skill name -> { "path": "skills/.../SKILL.md" }
DIRECTORY_PATHS=$(jq -r '.skills | to_entries[] | .value.path' "$DIRECTORY_FILE" 2>/dev/null | sed 's/^\.\///' | sort)
# Reuse the cached find result instead of walking the tree a second time.
DISK_SKILL_PATHS=$(printf '%s\n' "$DISK_SKILL_FILES_CACHE" | sed 's/^\.\///' | sort)

while IFS= read -r path; do
  [ -z "$path" ] && continue
  if [ -f "$path" ]; then
    check_pass "directory.json path exists: $path"
  else
    check_fail "directory.json path missing on disk: $path"
  fi
done <<< "$DIRECTORY_PATHS"

while IFS= read -r path; do
  [ -z "$path" ] && continue
  if printf '%s\n' "$DIRECTORY_PATHS" | grep -Fxq "$path"; then
    check_pass "disk skill registered: $path"
  else
    check_fail "disk skill not in directory.json: $path"
  fi
done <<< "$DISK_SKILL_PATHS"

# name key should match directory basename of path
while IFS= read -r entry; do
  [ -z "$entry" ] && continue
  name="${entry%%|*}"
  path="${entry#*|}"
  dir_name=$(basename "$(dirname "$path")")
  if [ "$name" = "$dir_name" ]; then
    check_pass "directory.json key matches path: $name"
  else
    check_fail "directory.json key '$name' does not match path dir '$dir_name' ($path)"
  fi
done < <(jq -r '.skills | to_entries[] | "\(.key)|\(.value.path)"' "$DIRECTORY_FILE")

section "Description size and structure"

# Skills live at skills/<name>/SKILL.md.
DESC_LIMIT=1024
DESC_TARGET=300
BODY_LINE_WARN=500

while IFS= read -r skill_file; do
  [ -z "$skill_file" ] && continue
  skill_name=$(basename "$(dirname "$skill_file")")

  if ! grep -q "^description:" "$skill_file"; then
    check_fail "$skill_name: Missing 'description' field"
    continue
  fi
  check_pass "$skill_name: Has 'description' field"

  desc_len=$("$PYTHON" - "$skill_file" <<'PY'
import re, sys
from pathlib import Path
text = Path(sys.argv[1]).read_text()
m = re.search(r"^description:\s*>\s*\n((?:[ \t]+.+\n)+)", text, re.M)
if m:
    desc = " ".join(line.strip() for line in m.group(1).splitlines() if line.strip())
    print(len(desc))
else:
    m = re.search(r"^description:\s+(.+)$", text, re.M)
    print(len(m.group(1).strip()) if m else -1)
PY
)
  if [ "$desc_len" -lt 0 ]; then
    check_fail "$skill_name: could not parse description"
  elif [ "$desc_len" -gt "$DESC_LIMIT" ]; then
    check_fail "$skill_name: description is ${desc_len} chars (max ${DESC_LIMIT})"
  elif [ "$desc_len" -gt "$DESC_TARGET" ]; then
    check_fail "$skill_name: description is ${desc_len} chars (target ≤${DESC_TARGET})"
  else
    check_pass "$skill_name: description ${desc_len} chars (≤${DESC_TARGET})"
  fi

  body_lines=$(wc -l < "$skill_file" | tr -d ' ')
  if [ "$body_lines" -gt "$BODY_LINE_WARN" ]; then
    check_fail "$skill_name: SKILL.md is ${body_lines} lines (warn at ${BODY_LINE_WARN})"
  else
    check_pass "$skill_name: SKILL.md ${body_lines} lines"
  fi

done < <(printf '%s\n' "$DISK_SKILL_FILES_CACHE")

section "skills.sh.json ↔ directory.json Sync"

SKILLS_SH_FILE="skills.sh.json"
if [ ! -f "$SKILLS_SH_FILE" ]; then
  check_fail "File not found: $SKILLS_SH_FILE"
else
  if jq empty "$SKILLS_SH_FILE" 2>/dev/null; then
    check_pass "$SKILLS_SH_FILE: valid JSON syntax"
  else
    check_fail "$SKILLS_SH_FILE: invalid JSON syntax"
  fi

  # Every skill referenced in skills.sh.json groupings must exist in directory.json.skills.
  DIRECTORY_SKILL_KEYS=$(jq -r '.skills | keys[]' "$DIRECTORY_FILE" 2>/dev/null | sort)
  SH_REFERENCED_SKILLS=$(jq -r '[.groupings[].skills[]] | unique[]' "$SKILLS_SH_FILE" 2>/dev/null | sort)

  if [ -z "$SH_REFERENCED_SKILLS" ]; then
    check_fail "$SKILLS_SH_FILE: no skills found in groupings"
  else
    while IFS= read -r skill_name; do
      [ -z "$skill_name" ] && continue
      if printf '%s\n' "$DIRECTORY_SKILL_KEYS" | grep -Fxq "$skill_name"; then
        check_pass "$SKILLS_SH_FILE skill in directory.json: $skill_name"
      else
        check_fail "$SKILLS_SH_FILE skill missing from directory.json: $skill_name"
      fi
    done <<< "$SH_REFERENCED_SKILLS"
  fi
fi

section "Removed skill references"

# Skills removed from this pack and its siblings. The old -> new map lives in
# directory.json deprecated_skills (keys are allowed; values are still scanned)
# and in CHANGELOG.md (not scanned). Hyphen counts as part of the name so e.g.
# "foo-review-process" is not a false match for "review-process".
# Removed names = deprecated_skills keys, minus keys still live under the same
# name in ruby-core-skills, plus sibling-pack removals that are not keys here.
LIVE_ELSEWHERE='create-service-object|integrate-api-client|model-domain'
REMOVED_SIBLING='code-workflow generate-tdd-tasks work-router task-complexity-classifier create-retrospective llm-judgment-layer review-prd requirements-clarifier estimate-tasks create-prd plan-tickets prioritize-backlog identify-risks tdd-process refactor-process review-process security-review-process test-planning-process'
DEPRECATED_KEYS=$(jq -r '.deprecated_skills | keys[]' "$DIRECTORY_FILE")
[ -n "$DEPRECATED_KEYS" ] || { echo "directory.json deprecated_skills has no keys" >&2; exit 1; }
REMOVED_NAMES=$({ echo "$DEPRECATED_KEYS" | grep -vxE "$LIVE_ELSEWHERE"; printf '%s\n' $REMOVED_SIBLING; } | sort -u | paste -sd '|' -)
REMOVED_SKILLS_RE="(^|[^A-Za-z0-9_-])(${REMOVED_NAMES})([^A-Za-z0-9_-]|\$)"
# Blank out mentions of `/code-review`, Claude Code's built-in command (not our
# removed skill). Only that name: a stale "/rails-review" must still fail. Paths
# (skills/code-review), backticked and bare names are still flagged; backtick-only
# would miss prose. Plain [ \t] instead of [[:space:]] for older mawk on CI.
SLASH_CMD_RE="(^|[ \t\`(])/code-review([^A-Za-z0-9_-]|\$)"
removed_hits=""
while IFS= read -r f; do
  [ -z "$f" ] && continue
  if [ "$f" = "$DIRECTORY_FILE" ]; then
    hits=$(jq '.deprecated_skills |= [.[]?]' "$f" | awk -v s="$SLASH_CMD_RE" '{gsub(s, " "); print}' | grep -nE "$REMOVED_SKILLS_RE" | sed "s|^|$f (filtered):|" || true)
  else
    hits=$(awk -v s="$SLASH_CMD_RE" '{gsub(s, " "); print}' "$f" | grep -nE "$REMOVED_SKILLS_RE" | sed "s|^|$f:|" || true)
  fi
  [ -n "$hits" ] && removed_hits="${removed_hits}${hits}"$'\n'
done < <(git ls-files '*.md' '*.json' | grep -v '^CHANGELOG\.md$')

if [ -z "$removed_hits" ]; then
  check_pass "No references to removed skill names"
else
  check_fail "References to removed skill names (see directory.json deprecated_skills for the replacement):"
  printf '%s' "$removed_hits"
fi

section "Summary"
echo -e "Passed: ${GREEN}$CHECKS_PASSED${NC}"
echo -e "Failed: ${RED}$CHECKS_FAILED${NC}"

if [ "$CHECKS_FAILED" -eq 0 ]; then
  echo -e "${GREEN}All validations passed!${NC}"
  exit 0
else
  echo -e "${RED}$CHECKS_FAILED validation(s) failed.${NC}"
  exit 1
fi
