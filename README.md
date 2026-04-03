# Dotfiles (ML4W / Hyprland)

Personal installer and Hyprland layer for **My Linux For Work (ML4W)** on Arch-based systems. It installs packages (official repo + AUR), writes `~/.config/hypr/conf/personal.conf`, and appends a `source` line to `hyprland.conf` when that file already exists.

## Requirements

- Arch Linux (or derivative) with `pacman` and `sudo`
- Network access for `pacman`, `git`, and AUR builds
- This flow is intended **after** ML4W is installed so Hyprland paths match; if `~/.config/hypr/hyprland.conf` is missing, the script prints the line to add later

The installer is a **Bash** script (`install.sh`). One-liners below pipe the script into `bash`, which works from **bash** or **fish**.

## One-line install

Replace `YOUR_GITHUB_USER`, `YOUR_REPO`, and optionally the branch (`main`) with your real GitHub details after you push this repository.

### Bash

```bash
curl -fsSL "https://raw.githubusercontent.com/YOUR_GITHUB_USER/YOUR_REPO/main/install.sh" | bash
```

### Fish

```fish
curl -fsSL https://raw.githubusercontent.com/YOUR_GITHUB_USER/YOUR_REPO/main/install.sh | bash
```

In fish, the pipeline is the same: `curl` downloads the script and `bash` runs it. Quotes around the URL are optional in fish unless the URL contains characters that need quoting.

### Safer variant (download, read, then run)

```bash
curl -fsSL -o install.sh "https://raw.githubusercontent.com/YOUR_GITHUB_USER/YOUR_REPO/main/install.sh"
less install.sh   # optional: review
bash install.sh
```

## Manual use (clone)

```bash
git clone https://github.com/YOUR_GITHUB_USER/YOUR_REPO.git
cd YOUR_REPO
bash install.sh
```

## After running

- Restart Hyprland (or log out and back in) so bindings and `personal.conf` apply.
- If the script reported that `hyprland.conf` was missing, create or open ML4W’s config once, then add:

  `source = ~/.config/hypr/conf/personal.conf`

  …or run `install.sh` again.

## Customizing

Edit `install.sh`: package lists (`REPO_APPS`, `AUR_APPS`) and the heredoc that writes `personal.conf` (apps, Hyprland variables, and `bind` lines).

## Security

Only run `curl | bash` from sources you trust. Prefer the “download, review, then run” flow for anything you have not read.
