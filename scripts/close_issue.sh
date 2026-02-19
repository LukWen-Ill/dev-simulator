#!/usr/bin/env bash
set -euo pipefail

# close_issue.sh <issue-number> "comment text"

ISSUE_NUM="${1:?Usage: close_issue.sh <issue-number> \"comment\"}"
COMMENT="${2:?Usage: close_issue.sh <issue-number> \"comment\"}"

gh issue close "$ISSUE_NUM" --comment "$COMMENT"
echo "✓ Issue #$ISSUE_NUM closed"

# Also move to Done on board (best effort)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
"$SCRIPT_DIR/move_issue.sh" "$ISSUE_NUM" done 2>/dev/null || true
