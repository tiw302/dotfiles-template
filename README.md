# Dotfiles Manager Template

A simple, bash-based dotfiles manager for keeping your configuration files synchronized across multiple machines. It uses symlinks and a modular directory structure to make managing dotfiles effortless.

## Features

- **Modular Structure**: Keep shared settings in `common/` and device-specific overrides in `hostname/` directories.
- **Smart Symlinking**: Safely merges `.config`, `.local`, and `bin` directories instead of replacing them entirely, preventing accidental deletion of non-tracked files.
- **Auto Backup**: Automatically backs up existing files before symlinking, appending a timestamp (e.g., `_backup_2026...`).
- **Interactive Syncing**: Prompts for confirmation before committing changes to avoid accidentally leaking secrets.
- **Cross-Platform Support**: Includes fallback detection for `pacman`, `xbps`, `apt-get`, and `pkg` to ensure required dependencies (like `git`) are installed.

---

## Directory Structure & Example

Here is an example of how you might structure your files in this repository:

```text
.
├── common/                  # Shared across all machines
│   ├── .config/
│   │   └── nvim/            # Neovim config (shared)
│   │       └── init.lua
│   └── .bashrc              # Shared bashrc aliases
│
├── my-laptop/               # Specific to a machine named "my-laptop"
│   ├── .config/
│   │   └── i3/              # i3 window manager config (laptop only)
│   │       └── config
│   └── .gitconfig           # Git config for work/personal
│
├── setup.sh                 # Creates symlinks from this repo to $HOME
├── sync.sh                  # Commits and pushes changes to GitHub
└── clean.sh                 # Removes symlinks created by setup.sh
```

When you run `./setup.sh` on `my-laptop`, the script will automatically create symlinks so that your `$HOME/.config/nvim` points to `common/.config/nvim` and your `$HOME/.config/i3` points to `my-laptop/.config/i3`.

---

## Getting Started

1. **Use this template**: Click the **"Use this template"** button on GitHub to create your own repository.
2. **Clone your repository** to your local machine:
   ```bash
   git clone https://github.com/your-username/your-repo-name.git ~/.dotfiles
   cd ~/.dotfiles
   ```
3. **Add your config files**:
   - Put files you want on *all* machines inside the `common/` directory.
   - Create a new directory named exactly after your machine's hostname (e.g., `my-laptop/`) for device-specific files.
4. **Run the setup script**:
   ```bash
   ./setup.sh
   ```

---

## Usage Examples

### 1. Installation (`setup.sh`)
Running `./setup.sh` will detect your hostname, safely merge directories, and create symlinks.

**Example Output:**
```text
[-] detected hostname: my-laptop
[*] linking common configurations...
    /home/user/.bashrc -> /home/user/.dotfiles/common/.bashrc
    /home/user/.config/nvim -> /home/user/.dotfiles/common/.config/nvim
[*] linking configurations for my-laptop...
    /home/user/.config/i3 -> /home/user/.dotfiles/my-laptop/.config/i3
    /home/user/.gitconfig -> /home/user/.dotfiles/my-laptop/.gitconfig
[✓] setup completed!
```

*Note: If your hostname directory isn't found, the script will gracefully ask if you want to link another host's directory instead.*

### 2. Synchronization (`sync.sh`)
When you modify a file in your `$HOME` that is symlinked to this repository, run `sync.sh` to push changes to GitHub.

**Example Usage:**
```bash
./sync.sh "update neovim keymaps"
```

**Example Output:**
```text
[*] changes detected:
 M common/.config/nvim/init.lua
Are you sure you want to add these changes and sync? [y/N]: y
[*] adding files...
[*] committing: update neovim keymaps (from my-laptop)
[✓] sync done. (my-laptop) /|\ ^._.^ /|\
```
*If no commit message is provided, it defaults to `"update from <hostname> - <timestamp>"`.*

### 3. Cleanup (`clean.sh`)
If you want to remove the symlinks created by `setup.sh` safely (it will only remove links pointing to this repository):
```bash
./clean.sh
```

---

## Custom Hostname Mapping

Sometimes your machine's `$HOSTNAME` might not be ideal for a folder name (e.g., `DESKTOP-98XYZ`). You can add custom mappings inside `setup.sh` and `clean.sh`.

Open `setup.sh` and `clean.sh`, and find the `host_dir` section:
```bash
# map hostname to configuration directory
host_dir="$hostname_str"

# You can add custom hostname mapping here, for example:
# if [[ "$hostname_str" == "DESKTOP-98XYZ" ]]; then
# 	host_dir="my-pc"
# elif [[ "$hostname_str" == "macbook-pro" ]]; then
#   host_dir="work-mac"
# fi
```

---

## License

This project is licensed under the [MIT License](LICENSE) - see the [LICENSE](LICENSE) file for details.
