# Dark Impulse Dots 🎮✨

> Dotfiles para Hyprland con estética **Material 3 + Glassmorphism**, optimizados para gaming en Linux.  
> Inspirados en [dark-impulse](https://github.com/dark-impulse/dots-hyprland) y [dark-impulse](https://github.com/dark-impulse-dots).

---

## ✨ Características

- **Barra inferior** glassmorphism con workspaces, música, CPU/RAM/GPU, reloj y controles
- **Dashboard superior** estilo Dark Impulse — aparece al pasar el ratón por el borde superior con stats del sistema, reproductor de música y hora en tiempo real
- **Material 3** con paleta Catppuccin Mocha y animaciones suaves tipo Android/iOS
- **Game Mode** (`SUPER+G`) — desactiva blur, gaps y animaciones para máximo rendimiento
- **Reglas automáticas** para Steam, Lutris, Heroic, Wine/Proton — fullscreen y tearing listo
- **Multi-monitor** con configuración fácil
- **AMD activo por defecto**, Nvidia listo con un comentario
- **Instalador automático** con detección de GPU, backup y soporte para yay

---

## 🖥️ Compatibilidad

| Distro | Estado |
|--------|--------|
| EndeavourOS | ✅ Recomendada |
| Arch Linux | ✅ |
| Manjaro | ✅ |
| Garuda Linux | ✅ |
| CachyOS | ✅ |
| Artix Linux | ✅ |
| Otras (pacman) | ⚠️ Posible |

> Requiere una distro basada en **Arch Linux** con `pacman`.

---

## 📦 Dependencias principales

| Componente | Paquete |
|------------|---------|
| Compositor | `hyprland` |
| Barra | `quickshell` |
| Lanzador | `fuzzel` |
| Notificaciones | `dunst` |
| Wallpaper | `swww` |
| Terminal | `kitty` |
| Lock screen | `hyprlock` |
| Idle | `hypridle` |
| Menú apagado | `wlogout` (AUR) |
| Audio | `pipewire` + `wireplumber` |
| Cursor | `bibata-cursor-theme` (AUR) |
| Fuente UI | `inter-font` (AUR) |
| Fuente terminal | `ttf-jetbrains-mono-nerd` |

El instalador gestiona todo automáticamente.

---

## 🚀 Instalación

```bash
# 1. Clona el repositorio
git clone https://github.com/darknessgithb-pixel/Dark-Impulse-Dots
cd dark-impulse-dots

# 2. Ejecuta el instalador
bash install.sh
```

El instalador:
- Detecta tu distro y GPU (AMD/Nvidia/Intel)
- Instala `yay` si no lo tienes
- Instala todas las dependencias
- Hace **backup automático** de tus configs actuales
- Copia los dotfiles
- Configura variables de entorno según tu GPU
- Te guía para configurar tus monitores

---

## 🔒 Backup y restauración

Antes de tocar nada, el instalador guarda tus configs en:
```
~/.config/dark-impulse-backup-YYYYMMDD-HHMMSS/
```

Para restaurar en cualquier momento:
```bash
cp -r ~/.config/dark-impulse-backup-FECHA/* ~/.config/
```

---

## ✏️ Personalización

Todos los ajustes de usuario están en archivos separados para que las actualizaciones no los sobreescriban:

| Qué cambiar | Archivo |
|-------------|---------|
| Monitores | `~/.config/hypr/custom/monitors.conf` |
| Gaps, bordes, opacidad, rounding | `~/.config/hypr/custom/userprefs.conf` |
| Atajos de teclado | `~/.config/hypr/hyprland/keybinds.conf` |
| Colores de la barra | `~/.config/quickshell/style.css` (variables al inicio) |
| Lanzador | `~/.config/fuzzel/fuzzel.ini` |
| Terminal | `~/.config/kitty/kitty.conf` |
| Tiempo hasta bloqueo | `~/.config/hypridle/hypridle.conf` |

### Cambiar colores rápido

Abre `~/.config/quickshell/style.css` y edita las variables al inicio del archivo:

```css
* {
  --blue:  #89b4fa;   /* Color principal */
  --mauve: #cba6f7;   /* Acento */
  --green: #a6e3a1;   /* Música / OK */
  /* ... */
}
```

---

## ⌨️ Atajos principales

| Atajo | Acción |
|-------|--------|
| `SUPER + SPACE` | Lanzador de apps |
| `SUPER + Return` | Terminal (kitty) |
| `SUPER + Q` | Cerrar ventana |
| `SUPER + F` | Pantalla completa |
| `SUPER + T` | Flotante |
| `SUPER + G` | **Game Mode** on/off |
| `SUPER + S` | Scratchpad |
| `SUPER + 1-0` | Cambiar workspace |
| `SUPER + SHIFT + 1-0` | Mover ventana a workspace |
| `SUPER + SHIFT + B` | Recargar barra |
| `SUPER + SHIFT + W` | Wallpaper aleatorio |
| `Print` | Captura de región |
| `SHIFT + Print` | Captura de ventana |

---

## 🎮 Gaming

- **SUPER+G** — Game Mode: sin gaps, sin blur, sin animaciones → FPS máximo
- Steam, Lutris, Heroic y Wine detectados automáticamente con reglas de rendimiento
- Tearing habilitado para juegos en fullscreen
- Variables Vulkan/DXVK configuradas para AMD (Nvidia listo con comentarios)

### Nvidia

Descomenta las líneas Nvidia en `~/.config/hypr/hyprland/env.conf` y añade a `~/.config/hypr/custom/userprefs.conf`:
```ini
cursor {
    no_hardware_cursors = true
}
```

---

## 🗂️ Estructura del repositorio

```
dark-impulse-dots/
├── install.sh                  ← Instalador principal
├── hypr/
│   ├── hyprland.conf           ← Entrada principal (solo sources)
│   ├── hyprland/               ← Config del sistema (no editar)
│   │   ├── env.conf
│   │   ├── animations.conf
│   │   ├── decorations.conf
│   │   ├── input.conf
│   │   ├── keybinds.conf
│   │   ├── rules.conf
│   │   └── autostart.conf
│   ├── custom/                 ← TUS cambios (edita aquí)
│   │   ├── monitors.conf
│   │   └── userprefs.conf
│   ├── scripts/
│   │   └── gamemode.sh
│   └── wallpapers/
│       └── default.jpg
├── quickshell/
│   ├── config                  ← Barra inferior + dashboard top
│   ├── style.css
│   └── scripts/
│       ├── dashboard_system.sh
│       ├── dashboard_media.sh
│       ├── dashboard_clock.sh
│       ├── gamemode_status.sh
│       └── mediaplayer.py
├── fuzzel/fuzzel.ini
├── kitty/kitty.conf
├── hyprlock/hyprlock.conf
├── hypridle/hypridle.conf
├── dunst/dunstrc
├── wlogout/
│   ├── layout
│   └── style.css
├── gtk-3.0/settings.ini
└── gtk-4.0/settings.ini
```

---

## 🐛 Problemas comunes

**El cursor parpadea o desaparece (Nvidia)**  
Añade en `~/.config/hypr/custom/userprefs.conf`:
```ini
cursor { no_hardware_cursors = true }
```

**Quickshell no arranca**  
Ejecuta `quickshell` en una terminal para ver el error exacto.

**El blur no funciona**  
Verifica que tienes los drivers de GPU instalados correctamente.

**Juego no va a fullscreen bien**  
Añade una windowrule en `~/.config/hypr/hyprland/rules.conf`:
```ini
windowrulev2 = fullscreen, class:^(nombre-del-juego)$
```

**Screenshare no funciona**  
Asegúrate de tener `xdg-desktop-portal-hyprland` instalado y reinicia Hyprland.

---

## 📝 Créditos

- Inspirado en [dark-impulse](https://github.com/dark-impulse/dots-hyprland) por dark-impulse
- Inspirado en [dark-impulse-dots](https://github.com/dark-impulse-dots) por dark-impulse
- Paleta de colores: [Catppuccin Mocha](https://github.com/catppuccin/catppuccin)
- Iconos: [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)

---

## 📄 Licencia

Este proyecto está bajo la licencia **GPL-3.0**.

Puedes usarlo, modificarlo y redistribuirlo libremente siempre que:
- Mantengas la misma licencia GPL-3.0 en versiones derivadas
- El código fuente de versiones modificadas esté disponible públicamente

El beat detector incluido está bajo GPL-3.0.
Las dependencias externas mantienen sus licencias originales (MIT, LGPL, BSD).

Ver [LICENSE](LICENSE) para más detalles.
