#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}GitHub Repository Setup${NC}"
echo -e "${YELLOW}========================${NC}\n"

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo -e "${RED}Git is not installed. Please install Git and try again.${NC}"
    echo "On Debian/Ubuntu, you can install it with: sudo apt-get install git"
    exit 1
fi

# Check if hub is installed
if ! command -v hub &> /dev/null; then
    echo -e "${YELLOW}GitHub CLI (hub) is not installed. Would you like to install it? (y/n)${NC}"
    read -r install_hub
    
    if [[ "$install_hub" =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Installing GitHub CLI...${NC}"
        sudo apt-get update
        sudo apt-get install -y hub
    else
        echo -e "${YELLOW}GitHub CLI is recommended but not required. Continuing with manual setup...${NC}"
    fi
fi

# Get repository name
echo -e "\n${GREEN}Enter the name for your GitHub repository (e.g., intellij-crostini-setup):${NC}"
read -r repo_name

# Get repository description
echo -e "\n${GREEN}Enter a description for your repository:${NC}"
read -r repo_description

# Check if hub is installed
if command -v hub &> /dev/null; then
    echo -e "\n${GREEN}Using GitHub CLI to create repository...${NC}"
    
    # Create repository using hub
    hub create -d "$repo_description" "$repo_name"
    
    if [ $? -ne 0 ]; then
        echo -e "${RED}Failed to create repository using GitHub CLI. Falling back to manual setup.${NC}"
        manual_setup=true
    else
        # Push to GitHub
        git remote add origin "git@github.com:$(git config user.name)/$repo_name.git"
        git push -u origin master
        
        echo -e "\n${GREEN}Repository created and pushed to GitHub!${NC}"
        echo -e "Visit: https://github.com/$(git config user.name)/$repo_name"
        exit 0
    fi
else
    manual_setup=true
fi

if [ "$manual_setup" = true ]; then
    echo -e "\n${YELLOW}Manual GitHub Repository Setup${NC}"
    echo -e "${YELLOW}============================${NC}"
    echo -e "1. Go to https://github.com/new"
    echo -e "2. Enter '$repo_name' as the repository name"
    echo -e "3. Add a description: '$repo_description'"
    echo -e "4. Choose 'Public' or 'Private'"
    echo -e "5. Click 'Create repository'"
    echo -e "\nAfter creating the repository, run the following commands:"
    echo -e "\n${GREEN}git remote add origin git@github.com:YOUR-USERNAME/$repo_name.git"
    echo -e "git branch -M main"
    echo -e "git push -u origin main${NC}"
    echo -e "\nReplace 'YOUR-USERNAME' with your GitHub username."
fi
