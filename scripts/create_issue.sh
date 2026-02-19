#!/usr/bin/env bash
set -euo pipefail

# create_issue.sh --title "..." --body "..." --board backend|frontend
#   --type discovery|design|feature|hardening|infrastructure
#   --priority must-have|should-have|nice-to-have
#   [--milestone "Phase 0: Discovery & Design"]
#   [--parent 5]
#
# Outputs the created issue number on the last line.

TITLE="" BODY="" BOARD="" TYPE="" PRIORITY="" MILESTONE="" PARENT=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --title) TITLE="$2"; shift 2 ;;
        --body) BODY="$2"; shift 2 ;;
        --body-file) BODY="$(cat "$2")"; shift 2 ;;
        --board) BOARD="$2"; shift 2 ;;
        --type) TYPE="$2"; shift 2 ;;
        --priority) PRIORITY="$2"; shift 2 ;;
        --milestone) MILESTONE="$2"; shift 2 ;;
        --parent) PARENT="$2"; shift 2 ;;
        *) echo "Unknown: $1"; exit 1 ;;
    esac
done

[[ -z "$TITLE" ]] && echo "Error: --title required" && exit 1
[[ -z "$BODY" ]] && echo "Error: --body or --body-file required" && exit 1
[[ -z "$BOARD" ]] && echo "Error: --board required" && exit 1
[[ -z "$TYPE" ]] && echo "Error: --type required" && exit 1
[[ -z "$PRIORITY" ]] && echo "Error: --priority required" && exit 1

# Prepend parent link
if [[ -n "$PARENT" ]]; then
    BODY="Part of #${PARENT}

${BODY}"
fi

# Build labels
LABELS="${PRIORITY},${TYPE},${BOARD}"
[[ "$BOARD" == "backend" && "$TYPE" == "feature" ]] && LABELS="${LABELS},postman"

# Create issue
GH_ARGS=(issue create --title "$TITLE" --body "$BODY" --label "$LABELS")
[[ -n "$MILESTONE" ]] && GH_ARGS+=(--milestone "$MILESTONE")

ISSUE_URL=$(gh "${GH_ARGS[@]}")
ISSUE_NUM=$(echo "$ISSUE_URL" | grep -o '[0-9]*$')

echo "✓ #$ISSUE_NUM: $TITLE [$BOARD/$TYPE/$PRIORITY]"

# Add to project (best effort)
GH_USER=$(gh api user --jq '.login')
PROJECT_NAME_BASE=$(basename "$(pwd)")
if [[ "$BOARD" == "backend" ]]; then
    PROJ_TITLE="$PROJECT_NAME_BASE — Backend"
else
    PROJ_TITLE="$PROJECT_NAME_BASE — Frontend"
fi

PROJ_NUM=$(gh project list --owner "$GH_USER" --format json 2>/dev/null | \
    python3 -c "
import sys,json
data=json.load(sys.stdin)
for p in data.get('projects',[]):
    if p.get('title')=='$PROJ_TITLE':
        print(p.get('number',''))
        sys.exit(0)
print('')" 2>/dev/null || echo "")

if [[ -n "$PROJ_NUM" ]]; then
    gh project item-add "$PROJ_NUM" --owner "$GH_USER" --url "$ISSUE_URL" 2>/dev/null && \
        echo "  → Added to $PROJ_TITLE" || true
fi

# Output issue number (for scripting)
echo "$ISSUE_NUM"
