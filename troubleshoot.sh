#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}IntelliJ IDEA Troubleshooting Tool for ChromeOS Crostini${NC}"
echo -e "${YELLOW}====================================================${NC}\n"

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}Please run this script as a non-root user.${NC}"
    exit 1
fi

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check system information
echo -e "${GREEN}=== System Information ===${NC}"
uname -a
echo -e "\n${GREEN}=== Memory ===${NC}
$(free -h)"
echo -e "\n${GREEN}=== Disk Space ===${NC}
$(df -h /)"

# Check required dependencies
echo -e "\n${GREEN}=== Checking Dependencies ===${NC}"
for dep in libxi6 libxrender1 libxtst6 libfontconfig1 libgtk-3-0; do
    if dpkg -l | grep -q "^ii.*$dep"; then
        echo -e "${GREEN}✓ $dep${NC} is installed"
    else
        echo -e "${RED}✗ $dep${NC} is not installed"
    fi
done

# Check IntelliJ installation
echo -e "\n${GREEN}=== IntelliJ IDEA Installation Check ===${NC}"
if [ -d "$HOME/idea" ]; then
    echo -e "${GREEN}✓ IntelliJ IDEA is installed at: $HOME/idea${NC}"
    echo -e "Version: $(grep -oP 'build #IU-\K[^\n]+' "$HOME/idea/build.txt" 2>/dev/null || echo 'Unknown')"
else
    echo -e "${RED}✗ IntelliJ IDEA is not installed in $HOME/idea${NC}"
fi

# Check file watcher status
echo -e "\n${GREEN}=== File Watcher Status ===${NC}"
if [ -x "$HOME/idea/bin/fsnotifier" ]; then
    echo -e "${GREEN}✓ fsnotifier is executable${NC}"
    echo -e "File watcher version: $("$HOME/idea/bin/fsnotifier" --version 2>&1 || echo 'Could not get version')"
else
    echo -e "${RED}✗ fsnotifier is not executable or not found${NC}"
fi

# Check file watcher process
if pgrep -f fsnotifier >/dev/null; then
    echo -e "${GREEN}✓ File watcher is running${NC}"
else
    echo -e "${YELLOW}⚠ File watcher is not running${NC}"
fi

# Check for common issues
echo -e "\n${GREEN}=== Common Issues Check ===${NC}"

# Check for lock file
if [ -f "$HOME/.config/JetBrains/IntelliJIdea2023.2/.lock" ]; then
    echo -e "${YELLOW}⚠ Found a lock file. This might prevent IntelliJ from starting.${NC}"
    echo -e "   Run: rm -f ~/.config/JetBrains/IntelliJIdea2023.2/.lock"
fi

# Check for running instances
if pgrep -f 'idea' >/dev/null; then
    echo -e "${GREEN}✓ IntelliJ IDEA is running${NC}"
else
    echo -e "${YELLOW}⚠ IntelliJ IDEA is not running${NC}"
fi

# Check file watcher configuration
if [ -f "$HOME/.config/JetBrains/IntelliJIdea2023.2/idea.properties" ]; then
    echo -e "\n${GREEN}=== Current File Watcher Configuration ===${NC}"
    grep -E 'idea\.filewatcher' "$HOME/.config/JetBrains/IntelliJIdea2023.2/idea.properties" || 
        echo "No custom file watcher configuration found in idea.properties"
else
    echo -e "${YELLOW}⚠ idea.properties not found at ~/.config/JetBrains/IntelliJIdea2023.2/idea.properties${NC}"
fi

# Check for common solutions
echo -e "\n${GREEN}=== Recommended Solutions ===${NC}"

if ! pgrep -f fsnotifier >/dev/null; then
    echo -e "1. ${YELLOW}File watcher is not running. Try enabling JNA-based file watcher:${NC}"
    echo "   echo \"idea.filewatcher.use.native.watcher=false\" >> ~/.config/JetBrains/IntelliJIdea2023.2/idea.properties"
    echo "   Then restart IntelliJ IDEA"
    echo
fi

if [ ! -x "$HOME/idea/bin/fsnotifier" ]; then
    echo -e "2. ${YELLOW}fsnotifier is not executable. Try making it executable:${NC}"
    echo "   chmod +x ~/idea/bin/fsnotifier"
    echo
fi

if [ -f "$HOME/.config/JetBrains/IntelliJIdea2023.2/.lock" ]; then
    echo -e "3. ${YELLOW}Lock file detected. Remove it with:${NC}"
    echo "   rm -f ~/.config/JetBrains/IntelliJIdea2023.2/.lock"
    echo
fi

# Check for common performance issues
echo -e "${GREEN}=== Performance Recommendations ===${NC}"
echo "1. Increase memory allocation in ~/idea/bin/idea64.vmoptions if needed:"
echo "   -Xms512m"
echo "   -Xmx2048m"
echo "   -XX:ReservedCodeCacheSize=512m"
echo

echo -e "${GREEN}Troubleshooting complete.${NC}"
echo -e "For more information, refer to the README.md file."
