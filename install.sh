#!/usr/bin/env bash
set -e

DEVGAME_HOME="$HOME/.devgame"
PROJECTS_DIR="$HOME/projects"
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "╔══════════════════════════════════╗"
echo "║       DevGame Installer          ║"
echo "╚══════════════════════════════════╝"
echo ""

# Check if Claude Code is installed
if ! command -v claude &> /dev/null; then
    echo -e "${RED}Error:${NC} Claude Code is not installed."
    echo "Install it first: https://docs.anthropic.com/en/docs/claude-code/overview"
    exit 1
fi

echo -e "${GREEN}✓${NC} Claude Code found"

# Check if GitHub CLI is installed
if ! command -v gh &> /dev/null; then
    echo -e "${RED}Error:${NC} GitHub CLI (gh) is not installed."
    echo "Install it: https://cli.github.com/"
    exit 1
fi

echo -e "${GREEN}✓${NC} GitHub CLI found"

# Check if gh is authenticated
if ! gh auth status &> /dev/null; then
    echo -e "${YELLOW}!${NC} GitHub CLI not authenticated. Run: gh auth login"
fi

# Check we're running from the right place
if [ ! -f "$DEVGAME_HOME/install.sh" ]; then
    echo -e "${RED}Error:${NC} This script must be run from ~/.devgame/"
    echo "Run: git clone <repo-url> ~/.devgame && ~/.devgame/install.sh"
    exit 1
fi

# Create projects directory
if [ ! -d "$PROJECTS_DIR" ]; then
    mkdir -p "$PROJECTS_DIR"
    echo -e "${GREEN}✓${NC} Created ~/projects/"
else
    echo -e "${GREEN}✓${NC} ~/projects/ already exists"
fi

# Initialize player profile if it doesn't exist
if [ ! -f "$DEVGAME_HOME/player_profile.md" ]; then
    cp "$DEVGAME_HOME/templates/player_profile.md" "$DEVGAME_HOME/player_profile.md"
    echo -e "${GREEN}✓${NC} Created player profile"
else
    echo -e "${YELLOW}!${NC} Player profile already exists, skipping"
fi

# Make the devgame script and helper scripts executable
chmod +x "$DEVGAME_HOME/devgame.sh"
chmod +x "$DEVGAME_HOME/scripts/"*.sh 2>/dev/null || true
echo -e "${GREEN}✓${NC} Made scripts executable"

# Check optional tools
if command -v newman &> /dev/null; then
    echo -e "${GREEN}✓${NC} Newman (Postman CLI) found"
else
    echo -e "${YELLOW}!${NC} Newman not found (optional). Install for automated API testing: npm install -g newman"
fi

if command -v python3 &> /dev/null; then
    echo -e "${GREEN}✓${NC} Python3 found (used by helper scripts)"
else
    echo -e "${RED}!${NC} Python3 not found — helper scripts require it"
fi

# Add shell integration
SHELL_LINE='# DevGame - Developer Training Simulation
export DEVGAME_HOME="$HOME/.devgame"
alias devgame="source \$DEVGAME_HOME/devgame.sh"'

add_to_shell_config() {
    local config_file="$1"
    if [ -f "$config_file" ]; then
        if grep -q "DEVGAME_HOME" "$config_file"; then
            echo -e "${YELLOW}!${NC} Already in $(basename $config_file), skipping"
        else
            echo "" >> "$config_file"
            echo "$SHELL_LINE" >> "$config_file"
            echo -e "${GREEN}✓${NC} Added to $(basename $config_file)"
        fi
    fi
}

add_to_shell_config "$HOME/.bashrc"
add_to_shell_config "$HOME/.zshrc"

# Done
echo ""
echo -e "${GREEN}══════════════════════════════════${NC}"
echo -e "${GREEN}  DevGame installed successfully  ${NC}"
echo -e "${GREEN}══════════════════════════════════${NC}"
echo ""
echo "Next steps:"
echo ""
echo "  1. Reload your shell:"
echo "     source ~/.bashrc  (or source ~/.zshrc)"
echo ""
echo "  2. Create your first project:"
echo "     devgame init <project-name>"
echo ""
echo "  3. Start talking to Per-Olof (your Product Owner):"
echo "     devgame po <project-name>"
echo ""
