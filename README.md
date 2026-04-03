# Dotfiles (ML4W / Hyprland)

Repository: **[Nikolaos-Gkionis/dotfiles](https://github.com/Nikolaos-Gkionis/dotfiles)**

Personal installer and Hyprland layer for **My Linux For Work (ML4W)** on Arch-based systems. It installs packages (official repo + AUR), writes `~/.config/hypr/conf/personal.conf`, and appends a `source` line to `hyprland.conf` when that file already exists.

**Included behavior:**

- **Super+Space** → **`wofi --show drun`** (search bar to launch apps from `.desktop` entries).
- **Full paths** for Chrome and Cursor in Hyprland variables — Hyprland’s `exec` often does **not** use your login shell `PATH`, so plain `cursor` can fail even when `/usr/bin/cursor` exists.
- **`update-desktop-database`** after install so launchers and app drawers can see new apps.
- **`sudo -v`** at the start and **`yay --sudoloop`** to reduce repeated sudo password prompts during long AUR builds.

## Requirements

- Arch Linux (or derivative) with `pacman` and `sudo`
- Network access for `pacman`, `git`, and AUR builds
- This flow is intended **after** ML4W is installed so Hyprland paths match; if `~/.config/hypr/hyprland.conf` is missing, the script prints the line to add later

The installer is a **Bash** script (`install.sh`). One-liners below pipe the script into `bash`, which works from **bash** or **fish**.

## One-line install

Use **exactly** one of these URLs (copy/paste as a single line). The file is fetched from GitHub’s **raw** host, not the normal `github.com` HTML page.

### Bash

```bash
curl -fsSL "https://raw.githubusercontent.com/Nikolaos-Gkionis/dotfiles/main/install.sh" | bash
```

### Fish

```fish
curl -fsSL "https://raw.githubusercontent.com/Nikolaos-Gkionis/dotfiles/main/install.sh" | bash
```

In fish, the pipeline is the same: `curl` downloads the script and `bash` runs it.

### Alternative URL (GitHub redirect)

If the `raw.githubusercontent.com` link misbehaves on your network, this form follows redirects to the same file:

```bash
curl -fsSL -L "https://github.com/Nikolaos-Gkionis/dotfiles/raw/main/install.sh" | bash
```

(`-L` is already part of common `curl -fsSL` flags; it is repeated here so you can copy a self-contained command.)

### Safer variant (download, read, then run)

```bash
curl -fsSL -o install.sh "https://raw.githubusercontent.com/Nikolaos-Gkionis/dotfiles/main/install.sh"
less install.sh   # optional: review
bash install.sh
```

## Manual use (clone)

```bash
git clone https://github.com/Nikolaos-Gkionis/dotfiles.git
cd dotfiles
bash install.sh
```

## If `curl` fails (error 22, HTTP 400, etc.)

`curl: (22) The requested URL returned error: 400` means the HTTP response was an error; with `curl -f` (`-f` inside `-fsSL`), curl exits with code 22.

1. **Check the URL** — For `raw.githubusercontent.com`, the path must be **`Nikolaos-Gkionis/dotfiles/main/...`** (repo name **`dotfiles`**, not `dotfiles.git`).
2. **Try the alternative** — Use the [Alternative URL](#alternative-url-github-redirect) above (`github.com/.../raw/main/install.sh` with `-L`).
3. **Inspect the response** — Run `curl -vI "https://raw.githubusercontent.com/Nikolaos-Gkionis/dotfiles/main/install.sh"` and confirm you see `HTTP/2 200` (or `HTTP/1.1 200`). Proxies or filters sometimes return 400; cloning the repo and running `bash install.sh` locally avoids that fetch path.
4. **Avoid smart quotes** — Paste the URL with normal ASCII `"` characters, not curly quotes from some web pages.

## After running

- Restart Hyprland (or log out and back in) so bindings and `personal.conf` apply.
- Use **Super+Space** to open the app launcher (`wofi`). If the list looks empty, log out once so the session picks up refreshed `.desktop` databases.
- If the script reported that `hyprland.conf` was missing, create or open ML4W’s config once, then add:

  `source = ~/.config/hypr/conf/personal.conf`

  …or run `install.sh` again.

## If something still fails

- **Many sudo password prompts** — The script runs `sudo -v` first and uses `yay --sudoloop`. You will still be prompted when `sudo` expires (default ~5 minutes) or for `makepkg` when installing `yay` for the first time.
- **One AUR package fails** — `yay` stops on the first error. Fix or remove that package from `AUR_APPS` in `install.sh`, then re-run (installed packages are skipped with `--needed`).
- **Cursor not in the launcher** — The script adds `~/.local/share/applications/cursor.desktop` if the package did not ship one visible to `wofi`. Run `update-desktop-database ~/.local/share/applications` and restart Hyprland.
- **`unbind = SUPER, SPACE` errors** — If your Hyprland version complains, open `~/.config/hypr/conf/personal.conf` and remove the `unbind` line; the `bind` for Super+Space can still be enough if your ML4W config loads `personal.conf` last.

## Customizing

Edit `install.sh`: package lists (`REPO_APPS`, `AUR_APPS`) and the heredoc that writes `personal.conf` (apps, Hyprland variables, and `bind` lines).

To use **rofi** instead of **wofi**, install `rofi` (or a Wayland-capable build), then change the launcher line in `personal.conf` to match your setup (for example `rofi -show drun`).

## Security

Only run `curl | bash` from sources you trust. Prefer the “download, review, then run” flow for anything you have not read.
