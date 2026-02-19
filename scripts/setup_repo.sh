#!/usr/bin/env bash
set -euo pipefail

# setup_repo.sh <project-name>
# Creates: repo, labels, two GitHub Projects, Phase 0+1 milestones
# Saves: .devgame/BOARD_URLS.md

PROJECT_NAME="${1:?Usage: setup_repo.sh <project-name>}"

if ! gh auth status &>/dev/null; then
    echo "Error: gh not authenticated. Run: gh auth login"
    exit 1
fi

GH_USER=$(gh api user --jq '.login')
REPO="$GH_USER/$PROJECT_NAME"

# --- Repo ---
if gh repo view "$REPO" &>/dev/null; then
    echo "Repo exists: $REPO"
else
    gh repo create "$PROJECT_NAME" --public --source=. --remote=origin --push
    echo "✓ Repo created: $REPO"
fi

# --- Labels ---
create_label() { gh label create "$1" --color "$2" --description "$3" --repo "$REPO" 2>/dev/null && echo "  ✓ $1" || echo "  - $1 (exists)"; }

echo "Creating labels..."
create_label "must-have"       "D73A4A" "Required for completion"
create_label "should-have"     "FFA500" "Expected but not blocking"
create_label "nice-to-have"    "0E8A16" "Stretch goal"
create_label "discovery"       "D4C5F9" "Research quest"
create_label "design"          "C2E0C6" "Design quest"
create_label "feature"         "1D76DB" "Feature quest"
create_label "hardening"       "5319E7" "Quality quest"
create_label "infrastructure"  "BFD4F2" "Setup quest"
create_label "backend"         "0969DA" "Backend quest"
create_label "frontend"        "E99695" "Frontend quest"
create_label "postman"         "F9A825" "Requires Postman verification"
create_label "security"        "EE0701" "Security related"
create_label "ux"              "0052CC" "UX related"

# --- Milestones ---
echo "Creating milestones..."
gh api "repos/$REPO/milestones" -f title="Phase 0: Discovery & Design" -f description="Research, planning, design. No code." 2>/dev/null && echo "  ✓ Phase 0" || echo "  - Phase 0 (exists)"
gh api "repos/$REPO/milestones" -f title="Phase 1: Foundation" -f description="Project setup, infrastructure, auth." 2>/dev/null && echo "  ✓ Phase 1" || echo "  - Phase 1 (exists)"

# --- Projects ---
echo "Creating projects..."

get_or_create_project() {
    local title="$1"
    local url
    url=$(gh project list --owner "$GH_USER" --format json 2>/dev/null | \
        python3 -c "
import sys,json
data=json.load(sys.stdin)
for p in data.get('projects',[]):
    if p.get('title')=='$title':
        print(p.get('url',''))
        sys.exit(0)
print('')" 2>/dev/null || echo "")

    if [ -n "$url" ]; then
        echo "  - $title (exists)" >&2
        echo "$url"
        return
    fi

    url=$(gh project create --title "$title" --owner "$GH_USER" --format json 2>/dev/null | \
        python3 -c "import sys,json; print(json.load(sys.stdin).get('url',''))" 2>/dev/null || echo "")
    echo "  ✓ $title" >&2
    echo "$url"
}

BACKEND_URL=$(get_or_create_project "$PROJECT_NAME — Backend")
FRONTEND_URL=$(get_or_create_project "$PROJECT_NAME — Frontend")

# --- Save URLs ---
mkdir -p .devgame
cat > .devgame/BOARD_URLS.md << EOF
Backend Board: $BACKEND_URL
Frontend Board: $FRONTEND_URL
EOF

echo ""
echo "=== Setup Complete ==="
echo "Repo: https://github.com/$REPO"
cat .devgame/BOARD_URLS.md
