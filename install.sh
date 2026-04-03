#!/bin/bash
# install.sh - My Hyprland personal layer (ML4W)

set -e

echo "--- Starting Personal App Installation ---"

# 1. Ensure yay is installed (build in a temp dir so cwd stays clean)
if ! command -v yay &> /dev/null; then
    sudo pacman -S --needed base-devel git
    tmpdir=$(mktemp -d)
    trap 'rm -rf "$tmpdir"' EXIT
    git clone https://aur.archlinux.org/yay.git "$tmpdir/yay"
    (cd "$tmpdir/yay" && makepkg -si)
    trap - EXIT
    rm -rf "$tmpdir"
fi

# 2. Define App Lists
REPO_APPS=(steam rhythmbox krita godot signal-desktop telegram-desktop)
AUR_APPS=(google-chrome cursor-bin hey-mail-bin youtube-music-bin github-desktop-bin pamac-aur)

# 3. Installation
echo "Installing Official Repo Apps..."
sudo pacman -S --needed "${REPO_APPS[@]}"

echo "Installing AUR Apps..."
yay -S --needed "${AUR_APPS[@]}"

# 4. Create Personal Config for ML4W Compatibility
# ML4W usually sources files from ~/.config/hypr/conf/
mkdir -p ~/.config/hypr/conf/
cat <<EOF > ~/.config/hypr/conf/personal.conf
# --- PERSONAL DEFAULTS ---
\$browser = google-chrome
\$editor = cursor
\$mail = hey-mail
\$music = youtube-music

# --- OMARCHY INSPIRED BINDINGS ---
bind = SUPER, B, exec, \$browser
bind = SUPER, C, exec, \$editor
bind = SUPER, M, exec, \$mail
bind = SUPER, Y, exec, \$music
bind = SUPER, G, exec, godot
bind = SUPER, S, exec, signal-desktop
bind = SUPER, T, exec, telegram-desktop
bind = SUPER, P, exec, pamac-manager
EOF

# 5. Inject into ML4W load order (only if main config exists — avoids set -e + missing file)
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

# 6. Set Default Browser (XDG) — may fail without a graphical session
if ! xdg-settings set default-web-browser google-chrome.desktop 2>/dev/null; then
    echo "Note: could not set default browser (run this script from a graphical session or set it manually)."
fi

echo "--- Setup Complete! Restart Hyprland to see changes. ---"
