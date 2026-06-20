#!/bin/bash
set -euo pipefail

# go to project directory
cd "$(dirname "$0")" || exit

# color definitions
green='\033[0;32m'
red='\033[0;31m'
yellow='\033[0;33m'
blue='\033[0;34m'
cyan='\033[0;36m'
nc='\033[0m' # no color

# detect current hostname
hostname_str=$(hostname)
echo -e "${blue}[-]${nc} detected hostname: $hostname_str"

echo -e "${yellow}[*]${nc} pulling latest changes from remote repository..."

# pull latest changes
if git pull --rebase; then
	echo -e "${green}[✓]${nc} successfully pulled latest changes."
else
	echo -e "${red}[!]${nc} failed to pull changes. please check your network or resolve conflicts."
	exit 1
fi

echo -e "${yellow}[*]${nc} re-running setup to link any new configurations..."

# run setup script
if [[ -x "./setup.sh" ]]; then
	./setup.sh
else
	echo -e "${red}[!]${nc} setup.sh not found or not executable. attempting to run with bash..."
	bash ./setup.sh
fi

echo -e "${green}[✓]${nc} update completed! dotfiles are up-to-date. /|\\ ^._.^ /|\\"
