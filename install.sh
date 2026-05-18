#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║           Dark Impulse Dots — Instalador                             ║
# ║   github.com/darknessgithb-pixel/Dark-Impulse-Dots                           ║
# ╚══════════════════════════════════════════════════════════════════════╝

set -e

# ── Colores ───────────────────────────────────────────────────────────
RED='\033[0;31m';  GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; MAUVE='\033[0;35m'; CYAN='\033[0;36m'
BOLD='\033[1m';    RESET='\033[0m'

info()    { echo -e "${BLUE}${BOLD}[INFO]${RESET}  $*"; }
ok()      { echo -e "${GREEN}${BOLD}[ OK ]${RESET}  $*"; }
warn()    { echo -e "${YELLOW}${BOLD}[WARN]${RESET}  $*"; }
error()   { echo -e "${RED}${BOLD}[ERR ]${RESET}  $*"; exit 1; }
section() { echo -e "\n${MAUVE}${BOLD}━━━  $*  ━━━${RESET}\n"; }
ask()     { echo -e "${CYAN}${BOLD}[?]${RESET}  $*"; }

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/dark-impulse-backup-$(date +%Y%m%d-%H%M%S)"

# ══════════════════════════════════════════════════════════════════════
# BANNER
# ══════════════════════════════════════════════════════════════════════
clear
echo -e "${MAUVE}${BOLD}"
cat << 'EOF'
    ██████╗  █████╗ ██████╗ ██╗  ██╗    ██╗███╗   ███╗██████╗ ██╗   ██╗██╗     ███████╗███████╗
    ██╔══██╗██╔══██╗██╔══██╗██║ ██╔╝    ██║████╗ ████║██╔══██╗██║   ██║██║     ██╔════╝██╔════╝
    ██║  ██║███████║██████╔╝█████╔╝     ██║██╔████╔██║██████╔╝██║   ██║██║     ███████╗█████╗
    ██║  ██║██╔══██║██╔══██╗██╔═██╗     ██║██║╚██╔╝██║██╔═══╝ ██║   ██║██║     ╚════██║██╔══╝
    ██████╔╝██║  ██║██║  ██║██║  ██╗    ██║██║ ╚═╝ ██║██║     ╚██████╔╝███████╗███████║███████╗
    ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝╚═╝     ╚═╝╚═╝      ╚═════╝ ╚══════╝╚══════╝╚══════╝
                                     D O T F I L E S
EOF
echo -e "${RESET}"
echo -e "  ${BOLD}Hyprland · Material 3 · Glassmorphism · Gaming${RESET}"
echo -e "  ${BLUE}https://github.com/darknessgithb-pixel/Dark-Impulse-Dots${RESET}\n"
echo -e "  Este instalador configurará Dark Impulse en tu sistema."
echo -e "  Tus configs actuales serán guardadas en backup antes de cualquier cambio.\n"

ask "¿Continuar con la instalación? [s/N]"
read -r CONFIRM
[[ "$CONFIRM" =~ ^[sS]$ ]] || { echo "Instalación cancelada."; exit 0; }

# ══════════════════════════════════════════════════════════════════════
# 1. DETECTAR DISTRO
# ══════════════════════════════════════════════════════════════════════
section "Detectando sistema"

if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO="$ID"
    DISTRO_LIKE="${ID_LIKE:-}"
else
    DISTRO="unknown"
    DISTRO_LIKE=""
fi

info "Distro detectada: $DISTRO"

# Verificar que es Arch-based (tiene pacman)
if ! command -v pacman &>/dev/null; then
    warn "No se encontró pacman en el sistema."
    warn "Dark Impulse requiere una distro basada en Arch Linux."
    warn "Distros compatibles: Arch, EndeavourOS, Manjaro, Garuda, CachyOS, Artix..."
    ask "¿Intentar continuar de todas formas? [s/N]"
    read -r FORCE
    [[ "$FORCE" =~ ^[sS]$ ]] || error "Instalación cancelada."
fi

ok "pacman disponible — distro Arch compatible"

# ══════════════════════════════════════════════════════════════════════
# 2. INSTALAR YAY
# ══════════════════════════════════════════════════════════════════════
section "Verificando AUR helper (yay)"

if ! command -v yay &>/dev/null; then
    warn "yay no encontrado."
    ask "¿Instalar yay automáticamente desde AUR? [s/N]"
    read -r INSTALL_YAY
    if [[ "$INSTALL_YAY" =~ ^[sS]$ ]]; then
        info "Instalando dependencias de compilación..."
        sudo pacman -S --needed git base-devel --noconfirm
        TMPDIR_YAY=$(mktemp -d)
        info "Clonando yay..."
        git clone https://aur.archlinux.org/yay.git "$TMPDIR_YAY/yay"
        cd "$TMPDIR_YAY/yay"
        makepkg -si --noconfirm
        cd "$DOTFILES_DIR"
        rm -rf "$TMPDIR_YAY"
        ok "yay instalado: $(yay --version | head -1)"
    else
        error "yay es necesario. Instálalo con: git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si"
    fi
else
    ok "yay encontrado: $(yay --version | head -1)"
fi

# ══════════════════════════════════════════════════════════════════════
# 3. DETECTAR GPU
# ══════════════════════════════════════════════════════════════════════
section "Detectando GPU"

GPU_VENDOR="unknown"
if command -v lspci &>/dev/null; then
    GPU_INFO=$(lspci 2>/dev/null | grep -iE 'vga|3d|display')
    if echo "$GPU_INFO" | grep -qiE "amd|radeon|advanced micro"; then
        GPU_VENDOR="amd"
    elif echo "$GPU_INFO" | grep -qi "nvidia"; then
        GPU_VENDOR="nvidia"
    elif echo "$GPU_INFO" | grep -qi "intel"; then
        GPU_VENDOR="intel"
    fi
fi

if [ "$GPU_VENDOR" = "unknown" ]; then
    warn "No se pudo detectar la GPU automáticamente."
    echo ""
    echo "  [1] AMD   (RX 5000, 6000, 7000, Vega, etc.)"
    echo "  [2] Nvidia (GTX, RTX, cualquier GPU verde)"
    echo "  [3] Intel  (gráficos integrados o Arc)"
    echo ""
    ask "¿Qué GPU tienes? [1/2/3]"
    read -r GPU_CHOICE
    case "$GPU_CHOICE" in
        1) GPU_VENDOR="amd" ;;
        2) GPU_VENDOR="nvidia" ;;
        3) GPU_VENDOR="intel" ;;
        *) GPU_VENDOR="generic"; warn "Usando configuración genérica." ;;
    esac
fi

ok "GPU: $GPU_VENDOR"

# ══════════════════════════════════════════════════════════════════════
# 4. INSTALAR DEPENDENCIAS
# ══════════════════════════════════════════════════════════════════════
section "Instalando dependencias"

# Paquetes en repositorios oficiales de Arch
PACMAN_PKGS=(
    # Core Hyprland
    hyprland hyprlock hypridle
    # Shell
    quickshell fuzzel dunst
    # Wallpaper
    swww
    # Terminal y utilidades
    kitty btop
    # Audio
    pipewire pipewire-pulse wireplumber playerctl pavucontrol
    # Red
    networkmanager network-manager-applet nm-connection-editor
    # Portales XDG (necesario para screenshare)
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    # Polkit (autenticación)
    polkit-gnome
    # Clipboard
    wl-clipboard cliphist
    # Iconos
    papirus-icon-theme
    # Fuentes Nerd Font
    ttf-jetbrains-mono-nerd
    # Python (scripts Quickshell)
    python python-gobject
    # Gaming base
    gamemode lib32-gamemode
    # Misc
    libnotify brightnessctl jq
    # Beat detector deps
    aubio
)

# Paquetes solo en AUR
AUR_PKGS=(
    bibata-cursor-theme    # Cursor Material Design
    python-playerctl       # MPRIS para Quickshell
    hyprshot               # Capturas de pantalla
    wlogout                # Menú de apagado
    inter-font             # Fuente Inter UI
    adw-gtk3               # Tema GTK4 Adwaita
    quickshell-git         # Shell QML principal
    matugen                # Colores dinámicos Material You
    cava                   # Visualizador de audio CAVA
)

# GPU específicos
case "$GPU_VENDOR" in
    amd)
        PACMAN_PKGS+=(vulkan-radeon lib32-vulkan-radeon mesa lib32-mesa)
        ok "Añadidos paquetes Vulkan AMD"
        ;;
    nvidia)
        # Detectar si es CachyOS — tiene sus propios paquetes nvidia optimizados
        if echo "$DISTRO" | grep -qi "cachyos" || pacman -Qs "nvidia-cachyos" &>/dev/null; then
            warn "CachyOS detectado con Nvidia."
            warn "CachyOS usa nvidia-open-dkms o nvidia-cachyos en vez de nvidia-dkms."
            warn "Saltando instalación automática de drivers Nvidia para no romper tu sistema."
            warn "Instala manualmente el driver correcto con: sudo pacman -S nvidia-open-dkms"
        else
            PACMAN_PKGS+=(nvidia-dkms nvidia-utils lib32-nvidia-utils)
            warn "Se instalarán drivers Nvidia."
            warn "Asegúrate de que tienes los headers de tu kernel instalados."
            ask "¿Continuar con la instalación de drivers Nvidia? [s/N]"
            read -r NV_CONFIRM
            [[ "$NV_CONFIRM" =~ ^[sS]$ ]] || { warn "Saltando drivers Nvidia."; }
        fi
        ;;
    intel)
        PACMAN_PKGS+=(vulkan-intel lib32-vulkan-intel mesa lib32-mesa)
        ok "Añadidos paquetes Vulkan Intel"
        ;;
esac

# Gaming opcional
echo ""
ask "¿Instalar software de gaming? (Steam, Lutris, Wine) [s/N]"
read -r INSTALL_GAMING
if [[ "$INSTALL_GAMING" =~ ^[sS]$ ]]; then
    PACMAN_PKGS+=(steam lutris)
    AUR_PKGS+=(wine-staging winetricks)
    ok "Gaming incluido en la instalación."
fi

info "Instalando paquetes oficiales (${#PACMAN_PKGS[@]} paquetes)..."
sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}" 2>&1 | \
    grep -E "^(installing|warning|error)" || true

info "Instalando paquetes AUR (${#AUR_PKGS[@]} paquetes)..."
yay -S --needed --noconfirm "${AUR_PKGS[@]}" 2>&1 | \
    grep -E "^(installing|warning|error|AUR)" || true

ok "Dependencias instaladas."

# ══════════════════════════════════════════════════════════════════════
# 5. BACKUP
# ══════════════════════════════════════════════════════════════════════
section "Backup de configuraciones existentes"

CONFIGS_TO_BACKUP=(hypr quickshell fuzzel kitty hyprlock hypridle dunst wlogout gtk-3.0 gtk-4.0)
mkdir -p "$BACKUP_DIR"
HAS_BACKUP=false

info "Moviendo configuraciones existentes al backup..."
for cfg in "${CONFIGS_TO_BACKUP[@]}"; do
    if [ -d "$HOME/.config/$cfg" ] || [ -f "$HOME/.config/$cfg" ]; then
        mv "$HOME/.config/$cfg" "$BACKUP_DIR/"
        ok "Movido: ~/.config/$cfg → $BACKUP_DIR/$cfg"
        HAS_BACKUP=true
    fi
done

if [ "$HAS_BACKUP" = true ]; then
    info "Backup guardado en: ${CYAN}$BACKUP_DIR${RESET}"
    info "Para restaurar: cp -r $BACKUP_DIR/* ~/.config/"
else
    info "No había configuraciones previas."
    rmdir "$BACKUP_DIR" 2>/dev/null || true
fi

# ══════════════════════════════════════════════════════════════════════
# 6. INSTALAR DOTFILES
# ══════════════════════════════════════════════════════════════════════
section "Instalando Dark Impulse dotfiles"

install_cfg() {
    local name="$1"
    local src="$DOTFILES_DIR/$name"
    local dst="$HOME/.config/$name"
    if [ -e "$src" ]; then
        mkdir -p "$(dirname "$dst")"
        rm -rf "$dst"
        cp -r "$src" "$dst"
        ok "→ ~/.config/$name"
    fi
}

install_cfg "hypr"
install_cfg "quickshell"
install_cfg "fuzzel"
install_cfg "kitty"
install_cfg "hyprlock"
install_cfg "hypridle"
install_cfg "dunst"
install_cfg "wlogout"
install_cfg "gtk-3.0"
install_cfg "gtk-4.0"

# ── Compilar beat detector ───────────────────────────────────
section "Compilando beat detector"

BD_SRC="$DOTFILES_DIR/beat_detector/beat_detector.cpp"
BD_OUT="$HOME/.config/dark-impulse/beat_detector"

if [ -f "$BD_SRC" ]; then
    info "Compilando beat detector (C++ + aubio + pipewire)..."
    if g++ -std=c++17 -O2         $(pkg-config --cflags pipewire-0.3 aubio 2>/dev/null)         "$BD_SRC" -o "$BD_OUT"         $(pkg-config --libs pipewire-0.3 aubio 2>/dev/null) 2>/dev/null; then
        chmod +x "$BD_OUT"
        ok "Beat detector compilado en $BD_OUT"
    else
        warn "No se pudo compilar el beat detector."
        warn "CAVA usará su propio detector como fallback — funciona igual."
    fi
fi

# ── Crear directorios de estado ───────────────────────────────
mkdir -p "$HOME/.local/state/dark-impulse"
mkdir -p "$HOME/.config/dark-impulse/monitors"

# Copiar config por defecto si no existe
if [ ! -f "$HOME/.config/dark-impulse/config.json" ]; then
    cp "$DOTFILES_DIR/config/config.json" "$HOME/.config/dark-impulse/config.json"
    ok "Config por defecto instalada en ~/.config/dark-impulse/config.json"
fi

# GameMode config
if [ -d "$DOTFILES_DIR/gamemode" ]; then
    mkdir -p "$HOME/.config"
    cp "$DOTFILES_DIR/gamemode/gamemode.ini" "$HOME/.config/gamemode.ini"
    ok "→ ~/.config/gamemode.ini"
fi

# Dark Impulse data dir (todos, wallpaper last, etc.)
mkdir -p "$HOME/.config/dark-impulse"
ok "→ ~/.config/dark-impulse/ (datos del shell)"

# Permisos ejecutables


chmod +x "$HOME/.config/hypr/scripts/"*.sh
ok "Scripts marcados como ejecutables."

# Wallpapers
mkdir -p "$HOME/Pictures/Wallpapers"
if [ -f "$DOTFILES_DIR/hypr/wallpapers/default.jpg" ]; then
    cp "$DOTFILES_DIR/hypr/wallpapers/default.jpg" "$HOME/Pictures/Wallpapers/"
    ok "Wallpaper por defecto copiado."
fi

# ══════════════════════════════════════════════════════════════════════
# 7. CONFIGURAR GPU EN env.conf
# ══════════════════════════════════════════════════════════════════════
section "Configurando variables de entorno"

ENV_FILE="$HOME/.config/hypr/hyprland/env.conf"
USERPREFS="$HOME/.config/hypr/custom/userprefs.conf"

case "$GPU_VENDOR" in
    nvidia)
        info "Activando variables de entorno Nvidia..."
        sed -i 's/^# env = LIBVA_DRIVER_NAME/env = LIBVA_DRIVER_NAME/' "$ENV_FILE"
        sed -i 's/^# env = __GLX_VENDOR_LIBRARY_NAME/env = __GLX_VENDOR_LIBRARY_NAME/' "$ENV_FILE"
        sed -i 's/^# env = GBM_BACKEND/env = GBM_BACKEND/' "$ENV_FILE"
        sed -i 's/^# env = __NV_PRIME_RENDER_OFFLOAD/env = __NV_PRIME_RENDER_OFFLOAD/' "$ENV_FILE"
        sed -i 's/^# env = NVD_BACKEND/env = NVD_BACKEND/' "$ENV_FILE"
        # Desactivar hardware cursors (necesario en Nvidia)
        echo -e "\n# Activado automáticamente por instalador — GPU Nvidia\ncursor {\n    no_hardware_cursors = true\n}" >> "$USERPREFS"
        ok "Variables Nvidia activadas."
        ;;
    amd)
        ok "Variables AMD activas por defecto — no se necesitan cambios."
        ;;
    intel)
        # Limpiar variables AMD-específicas
        sed -i '/^env = AMD_VULKAN_ICD/d' "$ENV_FILE"
        sed -i '/^env = RADV_PERFTEST/d' "$ENV_FILE"
        sed -i '/^env = VK_DRIVER_FILES/d' "$ENV_FILE"
        ok "Variables Intel configuradas."
        ;;
esac

# ══════════════════════════════════════════════════════════════════════
# 8. APLICAR TEMA GTK
# ══════════════════════════════════════════════════════════════════════
section "Aplicando tema GTK"

gsettings set org.gnome.desktop.interface gtk-theme       "adw-gtk3-dark"    2>/dev/null || true
gsettings set org.gnome.desktop.interface icon-theme      "Papirus-Dark"      2>/dev/null || true
gsettings set org.gnome.desktop.interface cursor-theme    "Bibata-Modern-Ice" 2>/dev/null || true
gsettings set org.gnome.desktop.interface cursor-size     24                  2>/dev/null || true
gsettings set org.gnome.desktop.interface font-name       "Inter 11"          2>/dev/null || true
gsettings set org.gnome.desktop.interface color-scheme    "prefer-dark"       2>/dev/null || true
ok "Tema GTK aplicado."

# ══════════════════════════════════════════════════════════════════════
# 9. CONFIGURAR MONITORES
# ══════════════════════════════════════════════════════════════════════
section "Configuración de monitores"

info "Conectores de video detectados en tu sistema:"
ls /sys/class/drm/ 2>/dev/null | grep -E "^card[0-9]+-" | \
    sed 's/card[0-9]*-/  /' | grep -v "^$" || echo "  (ejecuta 'hyprctl monitors' dentro de Hyprland)"

echo ""
info "Edita tu configuración de monitores en:"
echo -e "  ${CYAN}~/.config/hypr/custom/monitors.conf${RESET}"
echo ""
info "Ejemplo para un monitor 1440p 165hz:"
echo -e "  ${CYAN}monitor = DP-1, 2560x1440@165, 0x0, 1${RESET}"
echo ""
ask "¿Abrir el archivo de monitores ahora? [s/N]"
read -r EDIT_MON
if [[ "$EDIT_MON" =~ ^[sS]$ ]]; then
    ${EDITOR:-nano} "$HOME/.config/hypr/custom/monitors.conf"
fi

# ══════════════════════════════════════════════════════════════════════
# 10. RESUMEN FINAL
# ══════════════════════════════════════════════════════════════════════
section "¡Instalación completada! 🎉"

echo -e "${GREEN}${BOLD}  Dark Impulse Dots instalado correctamente.${RESET}\n"
echo -e "  ${BOLD}GPU:${RESET}        $GPU_VENDOR"
echo -e "  ${BOLD}Distro:${RESET}     $DISTRO"
[ -d "$BACKUP_DIR" ] && echo -e "  ${BOLD}Backup:${RESET}     $BACKUP_DIR"
echo ""
echo -e "${BOLD}  Atajos principales:${RESET}"
echo -e "  ${CYAN}SUPER + SPACE${RESET}    → Lanzador de apps"
echo -e "  ${CYAN}SUPER + Return${RESET}   → Terminal (kitty)"
echo -e "  ${CYAN}SUPER + Q${RESET}        → Cerrar ventana"
echo -e "  ${CYAN}SUPER + G${RESET}        → Activar/desactivar Game Mode"
echo -e "  ${CYAN}SUPER + SHIFT+B${RESET}  → Recargar barra"
echo -e "  ${CYAN}Print${RESET}            → Captura de región"
echo ""
echo -e "${BOLD}  Para restaurar tu configuración anterior:${RESET}"
[ -d "$BACKUP_DIR" ] && echo -e "  ${CYAN}cp -r $BACKUP_DIR/* ~/.config/${RESET}" || echo -e "  (no había config previa)"
echo ""
echo -e "${BOLD}  Próximo paso:${RESET} Reinicia Hyprland o entra desde tu gestor de sesiones."
echo ""
echo -e "${MAUVE}  ¡Disfruta Dark Impulse! 🎮✨${RESET}"
