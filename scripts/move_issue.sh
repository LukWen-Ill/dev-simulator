#!/usr/bin/env bash
set -euo pipefail

# move_issue.sh <issue-number> <column>
# column: backlog | ready | in-progress | review | done
# Detects which board the issue belongs to via labels.

ISSUE_NUM="${1:?Usage: move_issue.sh <issue-number> <column>}"
COLUMN="${2:?Usage: move_issue.sh <issue-number> <column>}"

GH_USER=$(gh api user --jq '.login')
PROJECT_NAME=$(basename "$(pwd)")
REPO="$GH_USER/$PROJECT_NAME"

# Map column names to GitHub Project status values
declare -A COL_MAP=(
    ["backlog"]="Backlog"
    ["ready"]="Ready"
    ["in-progress"]="In Progress"
    ["review"]="Review"
    ["done"]="Done"
)

TARGET="${COL_MAP[$COLUMN]:-}"
[[ -z "$TARGET" ]] && echo "Error: Invalid column '$COLUMN'. Use: backlog|ready|in-progress|review|done" && exit 1

# Detect board from issue labels
BOARD=$(gh issue view "$ISSUE_NUM" --repo "$REPO" --json labels --jq '.labels[].name' 2>/dev/null | grep -E '^(backend|frontend)$' | head -1)
[[ -z "$BOARD" ]] && echo "Error: Issue #$ISSUE_NUM has no backend/frontend label" && exit 1

PROJ_TITLE="$PROJECT_NAME — $(echo $BOARD | sed 's/^b/B/;s/^f/F/')"

# Find project number
PROJ_NUM=$(gh project list --owner "$GH_USER" --format json 2>/dev/null | \
    python3 -c "
import sys,json
data=json.load(sys.stdin)
for p in data.get('projects',[]):
    if p.get('title')=='$PROJ_TITLE':
        print(p.get('number',''))
        sys.exit(0)
print('')" 2>/dev/null || echo "")

[[ -z "$PROJ_NUM" ]] && echo "Error: Project not found: $PROJ_TITLE" && exit 1

# Find the item ID and status field ID
ITEM_ID=$(gh project item-list "$PROJ_NUM" --owner "$GH_USER" --format json 2>/dev/null | \
    python3 -c "
import sys,json
data=json.load(sys.stdin)
for item in data.get('items',[]):
    content=item.get('content',{})
    if content.get('number')==$ISSUE_NUM:
        print(item.get('id',''))
        sys.exit(0)
print('')" 2>/dev/null || echo "")

[[ -z "$ITEM_ID" ]] && echo "Error: Issue #$ISSUE_NUM not found on $PROJ_TITLE board" && exit 1

# Get project ID and status field
PROJ_ID=$(gh project list --owner "$GH_USER" --format json 2>/dev/null | \
    python3 -c "
import sys,json
data=json.load(sys.stdin)
for p in data.get('projects',[]):
    if p.get('number')==$PROJ_NUM:
        print(p.get('id',''))
        sys.exit(0)
print('')" 2>/dev/null || echo "")

# Get status field ID and option ID
FIELD_INFO=$(gh project field-list "$PROJ_NUM" --owner "$GH_USER" --format json 2>/dev/null | \
    python3 -c "
import sys,json
data=json.load(sys.stdin)
for f in data.get('fields',[]):
    if f.get('name')=='Status':
        fid=f.get('id','')
        for opt in f.get('options',[]):
            if opt.get('name')=='$TARGET':
                print(f'{fid}|{opt[\"id\"]}')
                sys.exit(0)
print('')" 2>/dev/null || echo "")

[[ -z "$FIELD_INFO" ]] && echo "Error: Could not find Status field or '$TARGET' option" && exit 1

FIELD_ID=$(echo "$FIELD_INFO" | cut -d'|' -f1)
OPTION_ID=$(echo "$FIELD_INFO" | cut -d'|' -f2)

gh project item-edit --project-id "$PROJ_ID" --id "$ITEM_ID" --field-id "$FIELD_ID" --single-select-option-id "$OPTION_ID"

echo "✓ Issue #$ISSUE_NUM → $TARGET ($PROJ_TITLE)"
