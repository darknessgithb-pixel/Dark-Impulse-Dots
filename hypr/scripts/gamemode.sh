#!/bin/bash
# ╔══════════════════════════════════════════════════════════╗
# ║  gamemode.sh — Toggle + detección automática            ║
# ║  SUPER+G para activar/desactivar manualmente            ║
# ║  Se activa solo cuando gamemoded detecta un juego       ║
# ╚══════════════════════════════════════════════════════════╝

GAME_MODE_FILE="/tmp/dark-impulse-gamemode"

# ── Funciones de activación/desactivación ─────────────────────
activate() {
    [ -f "$GAME_MODE_FILE" ] && return   # Ya activo
    touch "$GAME_MODE_FILE"

    # Apagar blur completamente
    hyprctl keyword decoration:blur:enabled false

    # Sin gaps
    hyprctl keyword general:gaps_in 0
    hyprctl keyword general:gaps_out 0

    # Sin animaciones
    hyprctl keyword animations:enabled false

    # Sin dim
    hyprctl keyword decoration:dim_inactive false

    # Sin sombras (consume GPU)
    hyprctl keyword decoration:shadow:enabled false

    # Opacidad total en todas las ventanas (sin transparencia)
    hyprctl keyword decoration:active_opacity 1.0
    hyprctl keyword decoration:inactive_opacity 1.0

    # Notificación
    notify-send "🎮 Game Mode" "Activado — rendimiento máximo" \
        --icon=applications-games-symbolic --urgency=low --expire-time=2000
}

deactivate() {
    [ ! -f "$GAME_MODE_FILE" ] && return   # Ya inactivo
    rm "$GAME_MODE_FILE"

    # Restaurar blur
    hyprctl keyword decoration:blur:enabled true

    # Restaurar gaps
    hyprctl keyword general:gaps_in 5
    hyprctl keyword general:gaps_out 12

    # Restaurar animaciones
    hyprctl keyword animations:enabled true

    # Restaurar dim
    hyprctl keyword decoration:dim_inactive true

    # Restaurar sombras
    hyprctl keyword decoration:shadow:enabled true

    # Restaurar transparencia
    hyprctl keyword decoration:active_opacity 0.97
    hyprctl keyword decoration:inactive_opacity 0.88

    notify-send "🎮 Game Mode" "Desactivado — modo normal" \
        --icon=computer-symbolic --urgency=low --expire-time=2000
}

# ── Modo: toggle manual (SUPER+G) ────────────────────────────
if [ "$1" = "toggle" ] || [ -z "$1" ]; then
    if [ -f "$GAME_MODE_FILE" ]; then
        deactivate
    else
        activate
    fi
    exit 0
fi

# ── Modo: llamado por gamemoded automáticamente ───────────────
# gamemoded llama a este script con el PID del juego como argumento
# Si el juego arranca → activar
# Si el juego termina → desactivar (gamemoded pasa "stop")
if [ "$1" = "start" ]; then
    activate
elif [ "$1" = "stop" ]; then
    deactivate
fi
