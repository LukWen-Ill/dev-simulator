#!/usr/bin/env bash
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "DevGame Uninstaller"
echo "==================="
echo ""

# Remove shell integration from config files
remove_from_shell_config() {
    local config_file="$1"
    if [ -f "$config_file" ] && grep -q "DEVGAME_HOME" "$config_file"; then
        sed -i.bak '/# DevGame - Developer Training Simulation/d' "$config_file"
        sed -i.bak '/DEVGAME_HOME/d' "$config_file"
        sed -i.bak '/alias devgame/d' "$config_file"
        rm -f "${config_file}.bak"
        echo -e "${GREEN}✓${NC} Removed from $(basename $config_file)"
    fi
}

remove_from_shell_config "$HOME/.bashrc"
remove_from_shell_config "$HOME/.zshrc"

echo ""
echo -e "${YELLOW}Note:${NC} Your projects in ~/projects/ were NOT deleted."
echo -e "${YELLOW}Note:${NC} Your player profile was NOT deleted."
echo ""
echo "To fully remove devgame:"
echo "  rm -rf ~/.devgame"
echo ""
echo "To also remove project game data (keeps your code):"
echo "  find ~/projects -name '.devgame' -type d -exec rm -rf {} +"
echo ""
