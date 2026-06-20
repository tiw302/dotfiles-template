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

# recursively remove symlinks that point to the dotfiles repository
unlink_path() {
	local src=$1
	local dest=$2
	
	if [[ -d "$src" ]]; then
		local folder_name
		folder_name=$(basename "$src")
		# go deeper into merged shared directories
		if [[ "$folder_name" == ".config" || "$folder_name" == ".local" || "$folder_name" == "bin" ]]; then
			for item in "$src"/*; do
				# skip if no files exist to prevent glob issues
				[[ -e "$item" ]] || continue
				unlink_path "$item" "$dest/$(basename "$item")"
			done
			return
		fi
	fi
	
	# check if destination is a symlink pointing to the source file/folder
	if [[ -L "$dest" ]]; then
		local link_abs
		link_abs=$(readlink -f "$dest")
		local src_abs
		src_abs=$(readlink -f "$src")
		
		if [[ -n "$link_abs" && -n "$src_abs" && "$link_abs" == "$src_abs" ]]; then
			echo "    unlinked: $dest -> $src"
			rm "$dest"
		fi
	fi
}

# detect current hostname
hostname_str=$(hostname)
echo -e "${blue}[-]${nc} detected hostname: $hostname_str"

# map hostname to configuration directory
host_dir="$hostname_str"
# You can add custom hostname mapping here, for example:
# if [[ "$hostname_str" == "my-laptop" ]]; then
# 	host_dir="laptop_config"
# fi

# unlink common configurations
if [[ -d "common" ]]; then
	echo -e "${yellow}[*]${nc} unlinking common configurations..."
	find "$(pwd)/common" -mindepth 1 -maxdepth 1 | while read -r item; do
		base_name=$(basename "$item")
		unlink_path "$item" "$HOME/$base_name"
	done
fi

# unlink host-specific configurations
if [[ -d "$host_dir" ]]; then
	echo -e "${yellow}[*]${nc} unlinking configurations for $host_dir..."
	find "$(pwd)/$host_dir" -mindepth 1 -maxdepth 1 | while read -r item; do
		base_name=$(basename "$item")
		unlink_path "$item" "$HOME/$base_name"
	done
fi

# unlink configurations from other hosts if the user specifies
echo -e "${cyan}[?]${nc} would you like to unlink configurations of any other host? (leave empty to skip)"
# list available host directories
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
		echo -e "${yellow}[*]${nc} unlinking configurations for $chosen_host..."
		find "$(pwd)/$chosen_host" -mindepth 1 -maxdepth 1 | while read -r item; do
			base_name=$(basename "$item")
			unlink_path "$item" "$HOME/$base_name"
		done
	else
		echo -e "${red}[!]${nc} configuration directory for '$chosen_host' not found."
		exit 1
	fi
fi

echo -e "${green}[✓]${nc} cleanup completed!"
