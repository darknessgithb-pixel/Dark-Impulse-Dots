#!/bin/bash
# wallpaper-ipc.sh — Envía comandos al selector de wallpapers
# Uso: wallpaper-ipc.sh [toggle|next|prev|random]
# Llamado por los keybinds de Hyprland

CMD="${1:-toggle}"
PIPE="/tmp/dark-impulse/wallpaper-ipc"

if [ ! -p "$PIPE" ]; then
    notify-send "Dark Impulse" "El shell no está corriendo" \
        --icon=dialog-warning --urgency=low --expire-time=2000
    exit 1
fi

echo "$CMD" > "$PIPE"
