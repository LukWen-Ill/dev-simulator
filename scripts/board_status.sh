#!/usr/bin/env bash
set -euo pipefail

# board_status.sh
# Run from project directory. Shows status of both boards.

GH_USER=$(gh api user --jq '.login')
PROJECT_NAME=$(basename "$(pwd)")

echo "=== $PROJECT_NAME — Board Status ==="
echo ""

show_board() {
    local title="$1"
    local proj_num

    proj_num=$(gh project list --owner "$GH_USER" --format json 2>/dev/null | \
        python3 -c "
import sys,json
data=json.load(sys.stdin)
for p in data.get('projects',[]):
    if p.get('title')=='$title':
        print(p.get('number',''))
        sys.exit(0)
print('')" 2>/dev/null || echo "")

    if [[ -z "$proj_num" ]]; then
        echo "  Project not found: $title"
        return
    fi

    echo "📋 $title"

    # Get items with status
    gh project item-list "$proj_num" --owner "$GH_USER" --format json 2>/dev/null | \
        python3 -c "
import sys,json
data=json.load(sys.stdin)
items=data.get('items',[])
if not items:
    print('  (empty)')
    sys.exit(0)

buckets={}
for item in items:
    status=item.get('status','No Status') or 'No Status'
    title=item.get('title','?')
    buckets.setdefault(status,[]).append(title)

order=['Backlog','Ready','In Progress','Review','Done']
for col in order:
    if col in buckets:
        print(f'  {col}: ({len(buckets[col])})')
        for t in buckets[col]:
            print(f'    • {t}')
for col in buckets:
    if col not in order:
        print(f'  {col}: ({len(buckets[col])})')
        for t in buckets[col]:
            print(f'    • {t}')
" 2>/dev/null || echo "  (could not fetch)"

    echo ""
}

show_board "$PROJECT_NAME — Backend"
show_board "$PROJECT_NAME — Frontend"

# Show milestone progress
echo "📊 Milestones"
gh api "repos/$GH_USER/$PROJECT_NAME/milestones" --jq '.[] | "  \(.title): \(.closed_issues)/\(.open_issues + .closed_issues) done"' 2>/dev/null || echo "  (no milestones)"
