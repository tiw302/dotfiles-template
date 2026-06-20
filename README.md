# Dotfiles Manager Template

A simple, bash-based dotfiles manager for keeping your configuration files synchronized across multiple machines. It uses symlinks and a modular directory structure to make managing dotfiles effortless.

> 💡 **Personal Note:** I personally use these exact scripts to sync my own dotfiles across all my devices, and they work incredibly well! Feel free to fork this template and use it as a solid foundation for your own setup.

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
├── update.sh                # Pulls latest changes and re-runs setup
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
3. **Add your config files (Migration)**:
   Instead of copying, you should **move** your existing configuration files into this repository so they can be tracked by Git, and then let `setup.sh` symlink them back.
   
   - Put files you want on *all* machines inside the `common/` directory.
   - Create a new directory named exactly after your machine's hostname (e.g., `my-laptop/`) for device-specific files.

   **Example: Moving your Neovim config to the 'common' directory**
   ```bash
   # 1. Create the destination folder in the repository
   mkdir -p ~/.dotfiles/common/.config
   
   # 2. Move your actual config folder into the repository
   mv ~/.config/nvim ~/.dotfiles/common/.config/
   ```

4. **Run the setup script**:
   ```bash
   cd ~/.dotfiles
   ./setup.sh
   ```

---

## Usage Examples

### 1. Installation (`setup.sh`)
Running `./setup.sh` will detect your hostname, safely merge directories, and create symlinks.

**Example Output:**
```text
[-] git is already installed.
[-] detected hostname: tiw-CachyOS
[*] linking common configurations...
    /home/tiw/.gitkeep -> /home/tiw/Public/dotfiles-template/common/.gitkeep
    /home/tiw/test-mock-config.txt -> /home/tiw/Public/dotfiles-template/common/test-mock-config.txt
[-] no host-specific configurations found for 'tiw-CachyOS' (hostname: 'tiw-CachyOS').
[?] would you like to link configuration from another host? (leave empty to skip)
available configurations:
  - example_host
enter host name: example_host
[*] linking configurations for example_host...
    /home/tiw/.gitkeep -> /home/tiw/Public/dotfiles-template/example_host/.gitkeep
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
?? common/test-mock-config.txt
Are you sure you want to add these changes and sync? [y/N]: y
[*] adding files...
[*] committing: test: add mock config (from tiw-CachyOS)
[master 4728a55] test: add mock config (from tiw-CachyOS)
 1 file changed, 1 insertion(+)
 create mode 100644 common/test-mock-config.txt
[✓] sync done. (tiw-CachyOS) /|\ ^._.^ /|\
```
*If no commit message is provided, it defaults to `"update from <hostname> - <timestamp>"`.*

### 3. Update (`update.sh`)
When you switch to another machine and want to pull the latest changes from GitHub, run `update.sh`. It will safely pull the latest commits and automatically re-run `setup.sh` to link any new files.

**Example Usage:**
```bash
./update.sh
```

**Example Output:**
```text
[-] detected hostname: tiw-CachyOS
[*] pulling latest changes from remote repository...
[✓] successfully pulled latest changes.
[*] re-running setup to link any new configurations...
[-] git is already installed.
[-] detected hostname: tiw-CachyOS
[*] linking common configurations...
    /home/tiw/.gitkeep -> /home/tiw/Public/dotfiles-template/common/.gitkeep
[-] no host-specific configurations found for 'tiw-CachyOS' (hostname: 'tiw-CachyOS').
[✓] setup completed!
[✓] update completed! dotfiles are up-to-date. /|\ ^._.^ /|\
```

### 4. Cleanup (`clean.sh`)
If you want to remove the symlinks created by `setup.sh` safely (it will only remove links pointing to this repository):
```bash
./clean.sh
```

**Example Output:**
```text
[-] detected hostname: tiw-CachyOS
[*] unlinking common configurations...
    unlinked: /home/tiw/test-mock-config.txt -> /home/tiw/Public/dotfiles-template/common/test-mock-config.txt
[?] would you like to unlink configurations of any other host? (leave empty to skip)
available configurations:
  - example_host
enter host name: example_host
[*] unlinking configurations for example_host...
    unlinked: /home/tiw/.gitkeep -> /home/tiw/Public/dotfiles-template/example_host/.gitkeep
[✓] cleanup completed!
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
