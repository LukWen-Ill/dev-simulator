#!/usr/bin/env bash

DEVGAME_HOME="$HOME/.devgame"
PROJECTS_DIR="$HOME/projects"
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

_devgame_help() {
    echo ""
    echo -e "${BOLD}DevGame${NC} — Developer Training Simulation"
    echo ""
    echo "Usage: devgame <command> [project-name]"
    echo ""
    echo "Commands:"
    echo "  init <name>      Create a new project"
    echo "  po <name>        Talk to Steve (Product Owner)"
    echo "  senior <name>    Talk to the Senior Dev"
    echo "  status [name]    Show project status"
    echo "  list             List all projects"
    echo "  help             Show this message"
    echo ""
}

_devgame_init() {
    local project_name="$1"

    if [ -z "$project_name" ]; then
        echo -e "${RED}Error:${NC} Project name required"
        echo "Usage: devgame init <project-name>"
        return 1
    fi

    local project_path="$PROJECTS_DIR/$project_name"

    if [ -d "$project_path" ]; then
        echo -e "${RED}Error:${NC} $project_path already exists"
        return 1
    fi

    # Create project structure
    mkdir -p "$project_path/.devgame"

    # Copy CLAUDE.md template and fill in project name
    sed "s/{{PROJECT_NAME}}/$project_name/g" "$DEVGAME_HOME/templates/CLAUDE.md" > "$project_path/CLAUDE.md"

    # Copy gitignore template
    cp "$DEVGAME_HOME/templates/gitignore" "$project_path/.gitignore"

    # Init git repo
    git -C "$project_path" init --quiet

    echo ""
    echo -e "${GREEN}✓${NC} Created project: $project_path"
    echo ""
    echo "Next:"
    echo -e "  ${CYAN}devgame po $project_name${NC}    — Talk to Steve and get your project brief"
    echo ""
}

_devgame_po() {
    local project_name="$1"

    if [ -z "$project_name" ]; then
        echo -e "${RED}Error:${NC} Project name required"
        echo "Usage: devgame po <project-name>"
        return 1
    fi

    local project_path="$PROJECTS_DIR/$project_name"
    local prompt_file="$DEVGAME_HOME/prompts/po_system_prompt.md"

    if [ ! -d "$project_path" ]; then
        echo -e "${RED}Error:${NC} Project not found: $project_path"
        echo "Run: devgame init $project_name"
        return 1
    fi

    if [ ! -f "$prompt_file" ]; then
        echo -e "${RED}Error:${NC} PO prompt not found at $prompt_file"
        return 1
    fi

    cd "$project_path"
    claude --append-system-prompt-file "$prompt_file"
}

_devgame_senior() {
    local project_name="$1"

    if [ -z "$project_name" ]; then
        echo -e "${RED}Error:${NC} Project name required"
        echo "Usage: devgame senior <project-name>"
        return 1
    fi

    local project_path="$PROJECTS_DIR/$project_name"
    local prompt_file="$DEVGAME_HOME/prompts/senior_system_prompt.md"

    if [ ! -d "$project_path" ]; then
        echo -e "${RED}Error:${NC} Project not found: $project_path"
        echo "Run: devgame init $project_name"
        return 1
    fi

    if [ ! -f "$prompt_file" ]; then
        echo -e "${RED}Error:${NC} Senior Dev prompt not found at $prompt_file"
        echo "Coming soon!"
        return 1
    fi

    cd "$project_path"
    claude --append-system-prompt-file "$prompt_file"
}

_devgame_status() {
    local project_name="$1"

    if [ -z "$project_name" ]; then
        _devgame_list
        return 0
    fi

    local project_path="$PROJECTS_DIR/$project_name"
    local brief="$project_path/.devgame/PROJECT_BRIEF.md"
    local review="$project_path/.devgame/REVIEW_LOG.md"

    if [ ! -d "$project_path" ]; then
        echo -e "${RED}Error:${NC} Project not found: $project_path"
        return 1
    fi

    echo ""
    echo -e "${BOLD}Project:${NC} $project_name"
    echo -e "${BOLD}Path:${NC}    $project_path"
    echo ""

    if [ -f "$brief" ]; then
        echo -e "${GREEN}✓${NC} Project brief exists"
        head -n 1 "$brief" | sed 's/^# /  Title: /'
    else
        echo -e "${YELLOW}○${NC} No project brief yet — run: devgame po $project_name"
    fi

    if [ -f "$project_path/.devgame/BOARD_URL.md" ]; then
        echo -e "${GREEN}✓${NC} Board: $(cat $project_path/.devgame/BOARD_URL.md)"
    fi

    if [ -f "$review" ]; then
        echo -e "${GREEN}✓${NC} Review log exists"
        local review_count=$(grep -c "^## Review" "$review" 2>/dev/null || echo "0")
        echo "  Reviews: $review_count"
    else
        echo -e "${YELLOW}○${NC} No reviews yet"
    fi

    echo ""
}

_devgame_list() {
    echo ""
    echo -e "${BOLD}DevGame Projects${NC}"
    echo ""

    local found=0
    for dir in "$PROJECTS_DIR"/*/; do
        if [ -d "${dir}.devgame" ]; then
            local name=$(basename "$dir")
            local status="initialized"

            if [ -f "${dir}.devgame/PROJECT_BRIEF.md" ]; then
                status="in progress"
            fi
            if [ -f "${dir}.devgame/REVIEW_LOG.md" ] && grep -q "This ships" "${dir}.devgame/REVIEW_LOG.md" 2>/dev/null; then
                status="completed"
            fi

            case $status in
                "initialized")  echo -e "  ${YELLOW}○${NC} $name  ($status)" ;;
                "in progress")  echo -e "  ${CYAN}◉${NC} $name  ($status)" ;;
                "completed")    echo -e "  ${GREEN}✓${NC} $name  ($status)" ;;
            esac
            found=1
        fi
    done

    if [ $found -eq 0 ]; then
        echo "  No projects yet. Run: devgame init <project-name>"
    fi
    echo ""
}

# Main routing
case "${1:-}" in
    init)    _devgame_init "$2" ;;
    po)      _devgame_po "$2" ;;
    senior)  _devgame_senior "$2" ;;
    status)  _devgame_status "$2" ;;
    list)    _devgame_list ;;
    help|--help|-h|"")  _devgame_help ;;
    *)
        echo -e "${RED}Unknown command:${NC} $1"
        _devgame_help
        ;;
esac
