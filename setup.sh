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

# helper to check and install a package
install_package() {
	local pkg=$1
	if command -v "$pkg" &> /dev/null; then
		echo -e "${blue}[-]${nc} $pkg is already installed."
		return 0
	fi

	echo -e "${yellow}[*]${nc} installing $pkg..."
	if command -v pacman &> /dev/null; then
		sudo pacman -S --noconfirm "$pkg"
	elif command -v xbps-install &> /dev/null; then
		sudo xbps-install -S -y "$pkg"
	elif command -v apt-get &> /dev/null; then
		sudo apt-get update && sudo apt-get install -y "$pkg"
	elif command -v pkg &> /dev/null; then
		pkg install -y "$pkg"
	else
		echo -e "${red}[!]${nc} package manager not found. please install $pkg manually."
		return 1
	fi
}

# recursively symlink files or directories to prevent overwriting whole folders
link_path() {
	local src=$1
	local dest=$2
	
	if [[ -d "$src" ]]; then
		local folder_name
		folder_name=$(basename "$src")
		# merge common shared directories instead of symlinking the whole folder
		if [[ "$folder_name" == ".config" || "$folder_name" == ".local" || "$folder_name" == "bin" ]]; then
			mkdir -p "$dest"
			for item in "$src"/*; do
				# skip if no files exist to prevent glob issues
				[[ -e "$item" ]] || continue
				link_path "$item" "$dest/$(basename "$item")"
			done
			return
		fi
	fi
	
	# link file or folder directly
	if [[ -e "$dest" || -L "$dest" ]]; then
		if [[ -L "$dest" ]]; then
			rm -f "$dest"
		else
			local backup_suffix
			backup_suffix="_backup_$(date +%Y%m%d_%H%M%S)"
			echo -e "${yellow}[!]${nc} backing up existing $dest to ${dest}${backup_suffix}"
			mv "$dest" "${dest}${backup_suffix}"
		fi
	fi
	echo "    $dest -> $src"
	ln -sf "$src" "$dest"
}

# ensure git is installed
install_package "git"

# detect current hostname
hostname_str=$(hostname)
echo -e "${blue}[-]${nc} detected hostname: $hostname_str"

# map hostname to configuration directory
host_dir="$hostname_str"
# You can add custom hostname mapping here, for example:
# if [[ "$hostname_str" == "my-laptop" ]]; then
# 	host_dir="laptop_config"
# fi

# link common configurations
if [[ -d "common" ]]; then
	echo -e "${yellow}[*]${nc} linking common configurations..."
	find "$(pwd)/common" -mindepth 1 -maxdepth 1 | while read -r item; do
		base_name=$(basename "$item")
		link_path "$item" "$HOME/$base_name"
	done
else
	echo -e "${red}[!]${nc} common directory not found."
fi

# link host-specific configurations
if [[ -d "$host_dir" ]]; then
	echo -e "${yellow}[*]${nc} linking configurations for $host_dir..."
	find "$(pwd)/$host_dir" -mindepth 1 -maxdepth 1 | while read -r item; do
		base_name=$(basename "$item")
		link_path "$item" "$HOME/$base_name"
	done
else
	echo -e "${blue}[-]${nc} no host-specific configurations found for '$host_dir' (hostname: '$hostname_str')."
	echo -e "${cyan}[?]${nc} would you like to link configuration from another host? (leave empty to skip)"
	# list available hosts
	echo "available configurations:"
	for dir in */; do
		dir=${dir%/}
		if [[ "$dir" != "common" && "$dir" != ".git" ]]; then
			echo "  - $dir"
		fi
	done
	read -r -p "enter host name: " chosen_host
	if [[ -n "$chosen_host" ]]; then
		if [[ "$chosen_host" =~ \.\. || "$chosen_host" =~ / ]]; then
			echo -e "${red}[!]${nc} invalid host name."
			exit 1
		fi
		if [[ -d "$chosen_host" ]]; then
			echo -e "${yellow}[*]${nc} linking configurations for $chosen_host..."
			find "$(pwd)/$chosen_host" -mindepth 1 -maxdepth 1 | while read -r item; do
				base_name=$(basename "$item")
				link_path "$item" "$HOME/$base_name"
			done
		else
			echo -e "${red}[!]${nc} configuration directory for '$chosen_host' not found."
			exit 1
		fi
	fi
fi

echo -e "${green}[✓]${nc} setup completed!"
