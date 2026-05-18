# Dark Impulse Dots — Guía de instalación
## EndeavourOS + Hyprland (dark-impulse → Dark Impulse)

---

## 🔒 Cómo probarlo de forma segura (sin scripts)

El método más seguro y sencillo es **mover tus configs actuales a una carpeta
backup**, probar los nuevos dotfiles, y si no te gustan, volver a moverlos.
Son solo 3 comandos.

### Paso 0 — Hacer backup de tus configs actuales

```bash
# Crea la carpeta de backup con la fecha de hoy
mkdir -p ~/dotfiles-backup-$(date +%Y%m%d)

# Mueve tus configs actuales ahí
mv ~/.config/hypr        ~/dotfiles-backup-$(date +%Y%m%d)/
mv ~/.config/quickshell      ~/dotfiles-backup-$(date +%Y%m%d)/
mv ~/.config/fuzzel      ~/dotfiles-backup-$(date +%Y%m%d)/
mv ~/.config/kitty       ~/dotfiles-backup-$(date +%Y%m%d)/
```

Para **restaurar** en cualquier momento:
```bash
cp -r ~/dotfiles-backup-YYYYMMDD/hypr   ~/.config/
cp -r ~/dotfiles-backup-YYYYMMDD/quickshell ~/.config/
# etc.
```

---

## 📦 Dependencias necesarias

Instala todo de una vez con yay (AUR helper de EndeavourOS):

```bash
# Dependencias principales
sudo pacman -S --needed \
  hyprland hyprlock hypridle \
  quickshell fuzzel dunst \
  swww hyprshot \
  kitty \
  pipewire pipewire-pulse wireplumber \
  playerctl \
  wl-clipboard cliphist \
  polkit-gnome \
  nm-connection-editor network-manager-applet \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  wlogout \
  brightnessctl \
  python-gobject \
  inter-font \
  papirus-icon-theme \
  adw-gtk3

# Desde AUR
yay -S --needed \
  bibata-cursor-theme \
  python-playerctl \
  gamemode \
  lib32-gamemode
```

### Para gaming
```bash
sudo pacman -S --needed \
  steam \
  gamemode lib32-gamemode \
  gamescope \
  lutris \
  wine-staging \
  winetricks \
  vulkan-radeon lib32-vulkan-radeon \
  vulkan-icd-loader lib32-vulkan-icd-loader \
  mesa lib32-mesa

# Opcional: para ver uso GPU AMD en el dashboard
yay -S radeontop
```

---

## 📁 Instalar los dotfiles

```bash
# Copia los archivos de Dark Impulse a tu .config
cp -r ~/dark-impulse/hypr          ~/.config/
cp -r ~/dark-impulse/quickshell        ~/.config/
cp -r ~/dark-impulse/fuzzel        ~/.config/
cp -r ~/dark-impulse/hyprlock      ~/.config/
cp -r ~/dark-impulse/hypridle      ~/.config/
cp -r ~/dark-impulse/kitty         ~/.config/
cp -r ~/dark-impulse/gtk-3.0       ~/.config/
cp -r ~/dark-impulse/gtk-4.0       ~/.config/

# Hacer los scripts ejecutables
chmod +x ~/.config/quickshell/scripts/*.sh
chmod +x ~/.config/quickshell/scripts/*.py
chmod +x ~/.config/hypr/scripts/*.sh
```

---

## 🖥️ Configurar tus monitores

Edita **solo** este archivo:
```bash
nano ~/.config/hypr/custom/monitors.conf
```

Para ver los nombres de tus monitores:
```bash
hyprctl monitors
```

Ejemplo para un monitor 1440p 165hz:
```
monitor = DP-1, 2560x1440@165, 0x0, 1
```

---

## 🎨 Poner un wallpaper

```bash
mkdir -p ~/Pictures/Wallpapers
# Copia tus wallpapers ahí, luego:
swww img ~/Pictures/Wallpapers/tu-wallpaper.jpg \
  --transition-type grow \
  --transition-pos center \
  --transition-duration 1.5
```

---

## 🎮 Modo Gaming

- Activa/desactiva con **SUPER + G**
- Al activarlo: sin gaps, sin blur, sin animaciones → máximo FPS
- Steam detecta automáticamente tus juegos y les aplica reglas de rendimiento
- Para Lutris/Heroic también se aplican reglas automáticamente

---

## ✏️ Personalizar fácilmente

| Qué cambiar | Dónde |
|---|---|
| Monitores | `~/.config/hypr/custom/monitors.conf` |
| Gaps, bordes, opacidad | `~/.config/hypr/custom/userprefs.conf` |
| Atajos de teclado | `~/.config/hypr/hyprland/keybinds.conf` |
| Colores de la barra | `~/.config/quickshell/style.css` (variables al inicio) |
| Lanzador | `~/.config/fuzzel/fuzzel.ini` |
| Terminal | `~/.config/kitty/kitty.conf` |
| Tiempo hasta bloqueo | `~/.config/hypridle/hypridle.conf` |

---

## 🔧 Comandos útiles

```bash
# Recargar Quickshell sin cerrar sesión
pkill quickshell; quickshell &

# Recargar Hyprland config
hyprctl reload

# Ver logs de Hyprland (útil para debug)
cat /tmp/hypr/$(ls /tmp/hypr)/hyprland.log | tail -50

# Forzar repaint
hyprctl dispatch forcerendererreload
```

---

## ❓ Preguntas frecuentes

**El cursor parpadea o desaparece (Nvidia)**
→ Añade `cursor { no_hardware_cursors = true }` en `custom/userprefs.conf`

**La barra no arranca**
→ Ejecuta `quickshell` en una terminal para ver el error

**El blur no funciona**
→ Asegúrate de tener `mesa` o los drivers correctos instalados

**Los juegos no van a pantalla completa bien**
→ Añade `env = WLR_NO_HARDWARE_CURSORS,1` en `env.conf` (Nvidia)
→ Para AMD suele funcionar sin cambios extra
