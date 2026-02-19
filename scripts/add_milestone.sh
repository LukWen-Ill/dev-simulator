#!/usr/bin/env bash
set -euo pipefail

# add_milestone.sh "Phase 2: Core Features" "Main functionality and features."

TITLE="${1:?Usage: add_milestone.sh \"title\" \"description\"}"
DESC="${2:-}"

GH_USER=$(gh api user --jq '.login')
REPO="$GH_USER/$(basename "$(pwd)")"

gh api "repos/$REPO/milestones" -f title="$TITLE" -f description="$DESC" 2>/dev/null && \
    echo "✓ Milestone: $TITLE" || \
    echo "- Milestone exists: $TITLE"
