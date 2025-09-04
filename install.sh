#!/bin/bash
set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}Please run this script as a non-root user.${NC}"
    exit 1
fi

echo -e "${GREEN}Starting IntelliJ IDEA installation for ChromeOS Crostini...${NC}"

# Install required dependencies
echo -e "${YELLOW}Installing required dependencies...${NC}"
sudo apt-get update
sudo apt-get install -y \
    libxi6 \
    libxrender1 \
    libxtst6 \
    libfontconfig1 \
    libgtk-3-0 \
    mesa-utils \
    tar \
    dbus-user-session \
    wget \
    desktop-file-utils \
    xdg-utils \
    ca-certificates \
    fonts-noto \
    git

# Create installation directory
echo -e "${YELLOW}Setting up installation directory...${NC}"
mkdir -p ~/Applications
cd ~/Applications

# Download IntelliJ IDEA
echo -e "${YELLOW}Downloading IntelliJ IDEA...${NC}"
LATEST_VERSION=$(wget -qO- https://www.jetbrains.com/idea/download/download-thanks.html | grep -oP 'ideaIU-\d+\.\d+(\.\d+)?\.tar\.gz' | head -1)

if [ -z "$LATEST_VERSION" ]; then
    echo -e "${RED}Could not determine the latest version. Please download manually from https://www.jetbrains.com/idea/download/ and place the tar.gz file in ~/Applications/${NC}"
    exit 1
fi

if [ ! -f "$LATEST_VERSION" ]; then
    wget "https://download.jetbrains.com/idea/$LATEST_VERSION"
fi

# Extract the archive
echo -e "${YELLOW}Extracting IntelliJ IDEA...${NC}"
tar -xzf ideaIU-*.tar.gz
rm ideaIU-*.tar.gz

# Find the extracted directory
IDEA_DIR=$(ls -d idea-IU-* | head -n 1)

if [ -z "$IDEA_DIR" ]; then
    echo -e "${RED}Failed to find extracted IntelliJ IDEA directory.${NC}"
    exit 1
fi

# Create a symlink for easy access
echo -e "${YELLOW}Creating symlink...${NC}"
ln -sf "$PWD/$IDEA_DIR" ~/idea

# Create desktop entry
echo -e "${YELLOW}Creating desktop entry...${NC}"
cat > ~/.local/share/applications/jetbrains-idea-ultimate.desktop << EOL
[Desktop Entry]
Version=1.0
Type=Application
Name=IntelliJ IDEA Ultimate
Icon=/home/$USER/idea/bin/idea.svg
Exec=env TMPDIR=/home/$USER/.local/tmp XDG_CACHE_HOME=/home/$USER/.local/cache JBR_DISABLE_GPU=true _JAVA_AWT_WM_NONREPARENTING=1 /home/$USER/idea/bin/idea
Comment=The Drive to Develop
Categories=Development;IDE;
Terminal=false
StartupWMClass=jetbrains-idea
EOL

# Update desktop database
update-desktop-database ~/.local/share/applications

# Create necessary directories
echo -e "${YELLOW}Creating configuration directories...${NC}"
mkdir -p ~/.config/JetBrains/IntelliJIdea2023.2
mkdir -p ~/.local/share/JetBrains/IntelliJIdea2023.2/system
mkdir -p ~/.local/share/JetBrains/IntelliJIdea2023.2/log
mkdir -p ~/.local/share/JetBrains/IntelliJIdea2023.2/plugins
mkdir -p ~/.local/tmp

# Create idea.properties
echo -e "${YELLOW}Configuring IntelliJ IDEA...${NC}"
cat > ~/.config/JetBrains/IntelliJIdea2023.2/idea.properties << EOL
# Custom paths
idea.config.path=~/.config/JetBrains/IntelliJIdea2023.2
idea.system.path=~/.local/share/JetBrains/IntelliJIdea2023.2/system
idea.log.path=~/.local/share/JetBrains/IntelliJIdea2023.2/log
idea.plugins.path=~/.local/share/JetBrains/IntelliJIdea2023.2/plugins
idea.temp.path=~/.local/tmp

# File watcher configuration
idea.filewatcher.disabled=false
idea.filewatcher.use.native.watcher=true
idea.filewatcher.v2.enabled=true

# Performance optimizations
idea.max.intellisense.filesize=5000
idea.cycle.buffer.size=1024
idea.max.content.load.filesize=20000
EOL

# Make fsnotifier executable
echo -e "${YELLOW}Setting up file watcher...${NC}"
chmod +x ~/idea/bin/fsnotifier

# Create a wrapper script for fsnotifier
cat > /tmp/fsnotifier-wrapper << EOL
#!/bin/bash
export LD_LIBRARY_PATH="\$HOME/idea/jbr/lib:\$HOME/idea/jbr/lib/jli"
exec "\$HOME/idea/bin/fsnotifier" "\$@"
EOL

chmod +x /tmp/fsnotifier-wrapper

# Create uninstall script
echo -e "${YELLOW}Creating uninstall script...${NC}"
cat > ~/uninstall-intellij.sh << 'EOL'
#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Starting IntelliJ IDEA uninstallation...${NC}"

# Kill running instances
echo -e "${YELLOW}Stopping any running IntelliJ IDEA instances...${NC}"
pkill -f 'idea' || true
pkill -f 'jbr' || true

# Remove application files
echo -e "${YELLOW}Removing application files...${NC}"
rm -rf ~/idea
rm -rf ~/Applications/idea-IU-*

# Remove configuration files
echo -e "${YELLOW}Removing configuration files...${NC}"
rm -rf ~/.config/JetBrains/IntelliJIdea2023.2
rm -rf ~/.local/share/JetBrains/IntelliJIdea2023.2
rm -f ~/.local/share/applications/jetbrains-idea-ultimate.desktop
update-desktop-database ~/.local/share/applications

echo -e "${GREEN}IntelliJ IDEA has been successfully uninstalled.${NC}"
EOL

chmod +x ~/uninstall-intellij.sh

echo -e "${GREEN}Installation complete!${NC}"
echo -e "You can now launch IntelliJ IDEA from your application menu."
echo -e "If you encounter any issues, please refer to the troubleshooting section in the README."
echo -e "To uninstall, run: ~/uninstall-intellij.sh"
