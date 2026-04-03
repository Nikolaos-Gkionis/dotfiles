#!/bin/bash
# install.sh - My Hyprland personal layer (ML4W)

set -euo pipefail

echo "--- Starting Personal App Installation ---"

# Refresh sudo timestamp once (fewer password prompts during pacman/yay)
sudo -v

# 1. Ensure yay is installed (build in a temp dir so cwd stays clean)
if ! command -v yay &> /dev/null; then
    sudo pacman -S --needed base-devel git
    tmpdir=$(mktemp -d)
    trap 'rm -rf "$tmpdir"' EXIT
    git clone https://aur.archlinux.org/yay.git "$tmpdir/yay"
    (cd "$tmpdir/yay" && makepkg -si)
    trap - EXIT
    rm -rf "$tmpdir"
    sudo -v
fi

# 2. Define App Lists
# wofi: Wayland app launcher (Super+Space → search/run apps)
# desktop-file-utils: update-desktop-database so drun shows .desktop entries
REPO_APPS=(
    wofi
    desktop-file-utils
    steam
    rhythmbox
    krita
    godot
    signal-desktop
    telegram-desktop
)
AUR_APPS=(
    google-chrome
    cursor-bin
    hey-mail-bin
    youtube-music-bin
    github-desktop-bin
    pamac-aur
)

# 3. Installation (single pacman invocation; yay keeps sudo alive with --sudoloop)
echo "Installing Official Repo Apps..."
sudo pacman -S --needed "${REPO_APPS[@]}"

echo "Installing AUR Apps..."
# --sudoloop: renew sudo while building (fewer password prompts)
yay -S --needed --sudoloop "${AUR_APPS[@]}"

# 4. Resolve binaries for Hyprland (exec often does NOT inherit your shell PATH)
BROWSER_CMD="$(command -v google-chrome-stable 2>/dev/null || command -v google-chrome 2>/dev/null || true)"
[[ -n "$BROWSER_CMD" ]] || BROWSER_CMD="google-chrome-stable"

EDITOR_CMD="$(command -v cursor 2>/dev/null || true)"
[[ -n "$EDITOR_CMD" ]] || EDITOR_CMD="/usr/bin/cursor"

LAUNCHER_CMD="$(command -v wofi 2>/dev/null || true)"
[[ -n "$LAUNCHER_CMD" ]] || LAUNCHER_CMD="/usr/bin/wofi"

# 5. Ensure Cursor appears in app menus (some AUR layouts omit or mis-cache .desktop)
mkdir -p "${HOME}/.local/share/applications"
if [[ -x /usr/bin/cursor ]]; then
    if [[ ! -f /usr/share/applications/cursor.desktop ]] && [[ ! -f "${HOME}/.local/share/applications/cursor.desktop" ]]; then
        cat > "${HOME}/.local/share/applications/cursor.desktop" << 'DESKTOP'
[Desktop Entry]
Name=Cursor
Comment=AI-first code editor
Exec=/usr/bin/cursor %F
Icon=cursor
Terminal=false
Type=Application
Categories=Development;IDE;TextEditor;
StartupWMClass=Cursor
DESKTOP
    fi
fi

# Refresh desktop DB so wofi --drun and app drawers see new apps
update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true
sudo update-desktop-database /usr/share/applications 2>/dev/null || true

# 6. Create Personal Config for ML4W Compatibility
# ML4W usually sources files from ~/.config/hypr/conf/
mkdir -p "${HOME}/.config/hypr/conf/"
cat << EOF > "${HOME}/.config/hypr/conf/personal.conf"
# --- Widen PATH for child processes (Hyprland exec is minimal by default) ---
env = PATH,/usr/local/sbin:/usr/local/bin:/usr/bin:/bin

# --- PERSONAL DEFAULTS (full paths so keybinds work even without shell PATH) ---
\$browser = ${BROWSER_CMD}
\$editor = ${EDITOR_CMD}
\$launcher = ${LAUNCHER_CMD}
\$mail = hey-mail
\$music = youtube-music

# --- APP LAUNCHER: Super + Space (search / run installed apps) ---
unbind = SUPER, SPACE
bind = SUPER, SPACE, exec, \$launcher --show drun

# --- DIRECT KEYBINDS (same apps as before) ---
bind = SUPER, B, exec, \$browser
bind = SUPER, C, exec, \$editor
bind = SUPER, M, exec, \$mail
bind = SUPER, Y, exec, \$music
bind = SUPER, G, exec, godot
bind = SUPER, S, exec, signal-desktop
bind = SUPER, T, exec, telegram-desktop
bind = SUPER, P, exec, pamac-manager
EOF

# 7. Inject into ML4W load order (only if main config exists — avoids set -e + missing file)
HYPR_MAIN="${HOME}/.config/hypr/hyprland.conf"
SOURCE_LINE='source = ~/.config/hypr/conf/personal.conf'
if [[ -f "$HYPR_MAIN" ]]; then
    if ! grep -qF "$SOURCE_LINE" "$HYPR_MAIN"; then
        echo "$SOURCE_LINE" >> "$HYPR_MAIN"
        echo "Personal config injected into Hyprland."
    fi
else
    echo "Note: $HYPR_MAIN not found yet. After ML4W creates it, add this line (or re-run this script):"
    echo "  $SOURCE_LINE"
fi

# 8. Set Default Browser (XDG) — may fail without a graphical session
if ! xdg-settings set default-web-browser google-chrome.desktop 2>/dev/null; then
    if ! xdg-settings set default-web-browser google-chrome-stable.desktop 2>/dev/null; then
        echo "Note: could not set default browser (run this script from a graphical session or set it manually)."
    fi
fi

echo "--- Setup Complete! Log out or restart Hyprland, then try Super+Space for the app launcher. ---"
