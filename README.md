# IntelliJ IDEA Setup for ChromeOS Crostini

This guide provides step-by-step instructions for setting up IntelliJ IDEA on ChromeOS with Linux (Crostini) using Debian 12 (Bookworm). It includes solutions for common issues like file watcher warnings and temporary directory problems.

## Prerequisites

- ChromeOS with Linux (Crostini) enabled
- Debian 12 (Bookworm) Linux container
- At least 4GB of RAM (8GB recommended)
- At least 10GB of free storage space

## Installation Steps

### 1. Install Required Dependencies

```bash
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
```

### 2. Download and Install IntelliJ IDEA

```bash
# Create installation directory
mkdir -p ~/Applications
cd ~/Applications

# Download IntelliJ IDEA (replace with the latest version)
wget https://download.jetbrains.com/idea/ideaIU-2023.2.5.tar.gz

# Extract the archive
tar -xzf ideaIU-*.tar.gz
rm ideaIU-*.tar.gz

# Find the extracted directory (replace with actual directory name)
IDEA_DIR=$(ls -d idea-IU-* | head -n 1)

# Create a symlink for easy access
ln -sf "$PWD/$IDEA_DIR" ~/idea
```

### 3. Create Desktop Entry

```bash
cat > ~/.local/share/applications/jetbrains-idea-ultimate.desktop << 'EOL'
[Desktop Entry]
Version=1.0
Type=Application
Name=IntelliJ IDEA Ultimate
Icon=/home/soto/idea/bin/idea.svg
Exec=env TMPDIR=/home/soto/.local/tmp XDG_CACHE_HOME=/home/soto/.local/cache JBR_DISABLE_GPU=true _JAVA_AWT_WM_NONREPARENTING=1 /home/soto/idea/bin/idea
Comment=The Drive to Develop
Categories=Development;IDE;
Terminal=false
StartupWMClass=jetbrains-idea
EOL

# Update desktop database
update-desktop-database ~/.local/share/applications
```

### 4. Configure File System Watchers

```bash
# Create necessary directories
mkdir -p ~/.config/JetBrains/IntelliJIdea2023.2
mkdir -p ~/.local/share/JetBrains/IntelliJIdea2023.2/system
mkdir -p ~/.local/share/JetBrains/IntelliJIdea2023.2/log
mkdir -p ~/.local/share/JetBrains/IntelliJIdea2023.2/plugins
mkdir -p ~/.local/tmp

# Create idea.properties
cat > ~/.config/JetBrains/IntelliJIdea2023.2/idea.properties << 'EOL'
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
```

### 5. Fix File Watcher Permissions

```bash
# Make fsnotifier executable
chmod +x ~/idea/bin/fsnotifier

# Create a wrapper script for fsnotifier
cat > /tmp/fsnotifier-wrapper << 'EOL'
#!/bin/bash
export LD_LIBRARY_PATH="$HOME/idea/jbr/lib:$HOME/idea/jbr/lib/jli"
exec "$HOME/idea/bin/fsnotifier" "$@"
EOL

chmod +x /tmp/fsnotifier-wrapper
```

## Troubleshooting

### File Watcher Issues

**Symptom**: "File watcher failed to start" or "Cannot run fsnotifier"

**Solutions**:
1. Ensure fsnotifier is executable:
   ```bash
   chmod +x ~/idea/bin/fsnotifier
   ```

2. Try using JNA-based file watcher (slower but more reliable):
   ```bash
   echo "idea.filewatcher.use.native.watcher=false" >> ~/.config/JetBrains/IntelliJIdea2023.2/idea.properties
   ```

3. Disable file watcher (not recommended):
   ```bash
   echo "idea.filewatcher.disabled=true" >> ~/.config/JetBrains/IntelliJIdea2023.2/idea.properties
   ```

### Performance Issues

**Symptom**: IntelliJ is slow or unresponsive

**Solutions**:
1. Increase memory allocation in `~/idea/bin/idea64.vmoptions`:
   ```
   -Xms512m
   -Xmx2048m
   -XX:ReservedCodeCacheSize=512m
   ```

2. Disable unnecessary plugins
3. Enable "Power Save Mode" in IntelliJ (File > Power Save Mode)

### Graphics Issues

**Symptom**: Rendering issues or crashes

**Solutions**:
1. Disable GPU acceleration:
   ```bash
   echo "-Dide.no.platform.update=true" >> ~/idea/bin/idea64.vmoptions
   echo "-Dide.no.plugin.manager=true" >> ~/idea/bin/idea64.vmoptions
   ```

2. Use software rendering:
   ```bash
   echo "-Dprism.order=sw" >> ~/idea/bin/idea64.vmoptions
   ```

### Stuck Processes

```bash
# Kill all IntelliJ processes
pkill -f 'idea'
pkill -f 'jbr'

# Remove lock file
rm -f ~/.config/JetBrains/IntelliJIdea2023.2/.lock
```

## Updating IntelliJ IDEA

1. Download the new version
2. Extract it to a new directory
3. Update the symlink:
   ```bash
   ln -sf "$PWD/idea-IU-new-version" ~/idea
   ```
4. Restart IntelliJ IDEA

## Uninstalling

```bash
# Remove application files
rm -rf ~/idea ~/Applications/idea-IU-*

# Remove configuration files
rm -rf ~/.config/JetBrains/IntelliJIdea2023.2
rm -rf ~/.local/share/JetBrains/IntelliJIdea2023.2

# Remove desktop entry
rm ~/.local/share/applications/jetbrains-idea-ultimate.desktop
update-desktop-database ~/.local/share/applications
```

## Pushing to GitHub

To share your setup with others or back it up on GitHub, you can use the included setup script:

```bash
# Make the script executable
chmod +x setup-github.sh

# Run the script
./setup-github.sh
```

The script will guide you through the process of creating a new GitHub repository and pushing your code.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- JetBrains for creating IntelliJ IDEA
- Google for ChromeOS and Crostini
- The open-source community for various solutions and workarounds

## Contributing

Contributions are welcome! Please read our [Contributing Guidelines](CONTRIBUTING.md) for details on how to contribute to this project.

## Code of Conduct

This project adheres to the Contributor Covenant [Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code.
