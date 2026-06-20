# Dotfiles Manager Template

A simple, bash-based dotfiles manager for keeping your configuration files synchronized across multiple machines. It uses symlinks and a modular directory structure to make managing dotfiles effortless.

## Features

- **Modular Structure**: Keep shared settings in `common/` and device-specific overrides in `hostname/` directories.
- **Smart Symlinking**: Safely merges `.config`, `.local`, and `bin` directories instead of replacing them entirely, preventing accidental deletion of non-tracked files.
- **Auto Backup**: Automatically backs up existing files before symlinking, appending a timestamp (e.g., `_backup_2026...`).
- **Interactive Syncing**: Prompts for confirmation before committing changes to avoid accidentally leaking secrets.
- **Cross-Platform Support**: Includes fallback detection for `pacman`, `xbps`, `apt-get`, and `pkg` to ensure required dependencies (like `git`) are installed.

## Directory Structure

```text
.
├── common/             # Configurations shared across all machines
├── example_host/       # Replace 'example_host' with your machine's hostname
├── setup.sh            # Creates symlinks from this repository to $HOME
├── sync.sh             # Commits and pushes changes to GitHub
└── clean.sh            # Removes symlinks created by setup.sh
```

## Getting Started

1. **Use this template**: Click the "Use this template" button on GitHub to create your own repository.
2. **Clone your repository**:
   ```bash
   git clone https://github.com/your-username/your-repo-name.git ~/.dotfiles
   cd ~/.dotfiles
   ```
3. **Add your config files**:
   - Put files you want on *all* machines inside the `common/` directory (e.g., `common/.config/nvim`).
   - Create a new directory named after your machine's hostname (e.g., `my-laptop/`) for device-specific files.
4. **Run the setup script**:
   ```bash
   ./setup.sh
   ```

## Usage

### 1. Installation (`setup.sh`)
Running `./setup.sh` will:
- Detect your hostname.
- Symlink everything in `common/` to your `$HOME`.
- Symlink everything in `your-hostname/` (if it exists) to your `$HOME`.
- If your hostname directory isn't found, it will ask if you want to link another host's directory instead.

### 2. Synchronization (`sync.sh`)
When you modify a file in your `$HOME` that is symlinked to this repository, run:
```bash
./sync.sh
```
Or with a custom commit message:
```bash
./sync.sh "update neovim config"
```
It will automatically run `git add`, `git commit`, `git pull --rebase`, and `git push`.

### 3. Cleanup (`clean.sh`)
If you want to remove the symlinks created by `setup.sh`:
```bash
./clean.sh
```
It will safely detect and remove only the symlinks that point back to this repository.

## Custom Hostname Mapping

Sometimes your machine's `$HOSTNAME` might not be ideal for a folder name. You can add custom mappings in `setup.sh` and `clean.sh`.

Open `setup.sh` and `clean.sh`, and find the `host_dir` section:
```bash
# map hostname to configuration directory
host_dir="$hostname_str"
# You can add custom hostname mapping here, for example:
# if [[ "$hostname_str" == "my-laptop" ]]; then
# 	host_dir="laptop_config"
# fi
```
