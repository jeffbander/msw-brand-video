#!/bin/bash
# MSW Brand Video — One-Line Installer
# Usage: curl -sL https://raw.githubusercontent.com/jeffbander/msw-brand-video/master/install.sh | bash
#    or: bash install.sh (from inside a checkout)

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}  MSW Brand Video Installer${NC}"
echo -e "${BLUE}  MSW AI Lab • Mount Sinai${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

SKILLS_DIR="$HOME/.claude/skills"
PLUGIN_NAME="msw-brand-video"

mkdir -p "$SKILLS_DIR"

if [ -d "$SKILLS_DIR/$PLUGIN_NAME" ]; then
  echo -e "${CYAN}Updating existing installation...${NC}"
  rm -rf "$SKILLS_DIR/$PLUGIN_NAME"
fi

# Source resolution in priority order:
#   1. bundled .plugin file alongside this script
#   2. local directory named msw-brand-video
#   3. running from inside the plugin's own directory
#   4. clone from GitHub
if [ -f "$PLUGIN_NAME.plugin" ]; then
  echo -e "${GREEN}Found .plugin file, extracting...${NC}"
  unzip -qo "$PLUGIN_NAME.plugin" -d "$SKILLS_DIR/$PLUGIN_NAME"
elif [ -d "$PLUGIN_NAME" ]; then
  echo -e "${GREEN}Found plugin directory, copying...${NC}"
  cp -r "$PLUGIN_NAME" "$SKILLS_DIR/$PLUGIN_NAME"
elif [ -f "SKILL.md" ] && [ -d "templates" ]; then
  echo -e "${GREEN}Inside plugin directory, copying...${NC}"
  CURRENT_DIR=$(pwd)
  cp -r "$CURRENT_DIR" "$SKILLS_DIR/$PLUGIN_NAME"
elif command -v git &> /dev/null; then
  echo -e "${GREEN}Cloning from GitHub...${NC}"
  git clone https://github.com/jeffbander/msw-brand-video.git "$SKILLS_DIR/$PLUGIN_NAME"
  rm -rf "$SKILLS_DIR/$PLUGIN_NAME/.git"
else
  echo -e "${RED}Error: Could not find plugin source.${NC}"
  echo "Options:"
  echo "  1. Run this from inside a msw-brand-video checkout"
  echo "  2. Download msw-brand-video.plugin and run from its directory"
  echo "  3. Install git and retry to clone from GitHub"
  exit 1
fi

# Make scripts executable
find "$SKILLS_DIR/$PLUGIN_NAME" -name "*.sh" -exec chmod +x {} \;

echo ""
echo -e "${GREEN}✓ MSW Brand Video installed successfully!${NC}"
echo ""
echo -e "  Location: ${CYAN}$SKILLS_DIR/$PLUGIN_NAME${NC}"
echo ""
echo -e "  How to use:"
echo -e "    Start a new Claude Code session and say:"
echo -e "      ${CYAN}\"make a new hero video\"${NC}"
echo -e "      ${CYAN}\"new branded video for the conference\"${NC}"
echo -e "      ${CYAN}\"background loop for the deck\"${NC}"
echo ""
echo -e "  Templates included:"
echo -e "    ${CYAN}full-hero${NC}  — 15s branded clip with logo + text + stats"
echo -e "    ${CYAN}bg-only${NC}    — 12s clean Ken Burns for HTML overlays"
echo ""
echo -e "${BLUE}Start a new Claude Code session to use the skill.${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
