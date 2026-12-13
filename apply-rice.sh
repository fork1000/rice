#!/usr/bin/env bash
set -euo pipefail

REPO="fork1000/rice"
BRANCH="main"
BASE="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

CONFIG="${HOME}/.config"

echo "==> Removing old configs"
rm -rf "${CONFIG}/fuzzel" "${CONFIG}/sway" "${CONFIG}/waybar" "${CONFIG}/foot"
rm -f  "${HOME}/.tmux.conf"

echo "==> Creating dirs"
mkdir -p "${CONFIG}/fuzzel" "${CONFIG}/sway" "${CONFIG}/waybar" "${CONFIG}/foot"

echo "==> Downloading files"
curl -fsSL "${BASE}/fuzzel/fuzzel.ini"      -o "${CONFIG}/fuzzel/fuzzel.ini"
curl -fsSL "${BASE}/sway/config"            -o "${CONFIG}/sway/config"
curl -fsSL "${BASE}/waybar/config.jsonc"    -o "${CONFIG}/waybar/config.jsonc"
curl -fsSL "${BASE}/waybar/style.css"       -o "${CONFIG}/waybar/style.css"
curl -fsSL "${BASE}/foot/foot.ini"          -o "${CONFIG}/foot/foot.ini"
curl -fsSL "${BASE}/tmux.conf"              -o "${HOME}/.tmux.conf"

echo "==> Downloading wallpapers"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fsSL "https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz" -o "$TMP/rice.tar.gz"
tar -xzf "$TMP/rice.tar.gz" -C "$TMP"
if [ -d "$TMP/rice-${BRANCH}/wallpapers" ]; then
    rm -rf "${HOME}/wallpapers"
    mv "$TMP/rice-${BRANCH}/wallpapers" "${HOME}/wallpapers"
else
    echo "    (no wallpapers/ in repo, skipped)"
fi

echo "==> Reloading"
killall -SIGUSR2 waybar 2>/dev/null || true
swaymsg reload 2>/dev/null || true
tmux source-file "${HOME}/.tmux.conf" 2>/dev/null || true

echo "==> Done"
