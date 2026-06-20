#!/bin/bash
set -euo pipefail

# go to project directory
cd "$(dirname "$0")" || exit

# color definitions
green='\033[0;32m'
red='\033[0;31m'
yellow='\033[0;33m'
blue='\033[0;34m'
nc='\033[0m' # no color

# detect current hostname and time
hostname_str=$(hostname)
timestamp_str=$(date +'%Y-%m-%d %H:%M')

# prepare commit message: use argument if provided, otherwise default to timestamp/hostname
if [[ -n "${1:-}" ]]; then
	commit_message="$1 (from $hostname_str)"
else
	commit_message="update from $hostname_str - $timestamp_str"
fi

# check for changes in the repository
if [[ -n $(git status -s) ]]; then
	echo -e "${yellow}[*]${nc} changes detected:"
	git status -s
	
	# If running interactively, ask for confirmation to prevent accidental secrets leakage
	if [[ -t 0 ]]; then
		read -r -p "Are you sure you want to add these changes and sync? [y/N]: " confirm
		if [[ ! "$confirm" =~ ^[yY](es)?$ ]]; then
			echo -e "${red}[!]${nc} sync aborted by user."
			exit 0
		fi
	fi

	echo -e "${yellow}[*]${nc} adding files..."
	git add .
	
	echo -e "${yellow}[*]${nc} committing: $commit_message"
	git commit -m "$commit_message"
	
	# pull latest and push changes
	if git pull --rebase && git push; then
		echo -e "${green}[✓]${nc} sync done. ($hostname_str) /|\\ ^._.^ /|\\"
	else
		echo -e "${red}[!]${nc} sync failed: check for conflicts or network issues."
		exit 1
	fi
else
	echo -e "${blue}[-]${nc} no changes to sync."
fi
