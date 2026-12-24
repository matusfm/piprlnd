#!/bin/sh
# Nasadenie konfiguracie on the fly, bez preinstalovania.
# Pouzitie: ./deploy.sh piprlnd@host
set -eu
TARGET="${1:?Pouzitie: ./deploy.sh piprlnd@host}"
DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

rsync -av "$DIR/overlay/home/piprlnd/.config/" "$TARGET:.config/"
rsync -av "$DIR/overlay/home/piprlnd/.local/" "$TARGET:.local/"
rsync -av "$DIR/overlay/usr/local/bin/" "$TARGET:/tmp/piprlnd-bin/"
rsync -av "$DIR/overlay/usr/share/piprlnd/" "$TARGET:/tmp/piprlnd-share/"
rsync -av "$DIR/overlay/usr/share/plymouth/themes/piprlnd/" "$TARGET:/tmp/piprlnd-plymouth/"
rsync -av "$DIR/wallpaper.png" "$TARGET:/tmp/piprlnd-wallpaper.png"

ssh "$TARGET" 'set -e
  sudo install -m 0755 /tmp/piprlnd-bin/* /usr/local/bin/ 2>/dev/null || true
  sudo mkdir -p /usr/share/piprlnd /usr/share/plymouth/themes/piprlnd
  sudo cp -r /tmp/piprlnd-share/. /usr/share/piprlnd/
  sudo cp -r /tmp/piprlnd-plymouth/. /usr/share/plymouth/themes/piprlnd/
  sudo chmod -R a+rX /usr/share/piprlnd /usr/share/plymouth/themes/piprlnd
  sudo install -m 0644 /tmp/piprlnd-wallpaper.png /usr/share/piprlnd/wallpaper.png
  gtk-update-icon-cache -f "$HOME/.local/share/icons/Piprlnd" 2>/dev/null || true
  touch "$HOME/.bashrc"
  grep -qxF "[ -f \"\$HOME/.config/piprlnd/fastfetch.bash\" ] && . \"\$HOME/.config/piprlnd/fastfetch.bash\"" "$HOME/.bashrc" || printf "\n# Piprlnd: fastfetch pri otvoreni terminalu.\n[ -f \"\$HOME/.config/piprlnd/fastfetch.bash\" ] && . \"\$HOME/.config/piprlnd/fastfetch.bash\"\n" >> "$HOME/.bashrc"
  SOCK=$(ls -t "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/wayland-[0-9] 2>/dev/null | head -n 1)
  [ -n "$SOCK" ] && export WAYLAND_DISPLAY=$(basename "$SOCK")
  pkill waybar 2>/dev/null || true
  sleep 1
  nohup waybar >/tmp/waybar.log 2>&1 &
  nohup waybar -c "$HOME/.config/waybar/config-dock.jsonc" -s "$HOME/.config/waybar/style-dock.css" >/tmp/waybar-dock.log 2>&1 &
  pkill -HUP labwc 2>/dev/null || true
  pgrep -x mako >/dev/null 2>&1 || { command -v mako >/dev/null 2>&1 && nohup mako >/tmp/mako.log 2>&1 & }
  pgrep -f "cliphist store" >/dev/null 2>&1 || { command -v cliphist >/dev/null 2>&1 && nohup wl-paste --watch cliphist store >/tmp/cliphist.log 2>&1 & }
  hyprctl reload 2>/dev/null || true
  echo nasadene'
