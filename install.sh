#!/bin/bash

# Exit on error for non-interactive commands
set -e

# Detect real user and home directory
if [ "$EUID" -ne 0 ]; then
  REAL_USER="$USER"
  REAL_HOME="$HOME"
else
  REAL_USER="${SUDO_USER:-root}"
  REAL_HOME=$(eval echo "~$REAL_USER")
fi

if [ "$REAL_USER" = "root" ]; then
  echo "Error: Este script no debe ser ejecutado directamente por la cuenta root nativa."
  echo "Por favor ejecútalo como tu usuario normal, o usando sudo (ej. 'sudo ./install.sh')."
  exit 1
fi

echo "========================================="
echo "  Instalador del Rice Arch (Hyprland)    "
echo "========================================="
echo "Usuario real detectado: $REAL_USER"
echo "Directorio Home real:   $REAL_HOME"
echo "========================================="
echo

# Helper function for interactive yes/no confirmations
ask_confirm() {
  local prompt="$1"
  local reply
  read -p "$prompt [S/n]: " reply
  case "$reply" in
    [Nn][Oo]|[Nn]) return 1 ;;
    *) return 0 ;; # Default to Yes
  esac
}

# --- 1. CONFIG BACKUP ---
if ask_confirm "Quieres crear un backup de tu directorio ~/.config actual?"; then
  BACKUP_DIR="$REAL_HOME/.config.backup-$(date +%Y%m%d-%H%M%S)"
  if [ -d "$REAL_HOME/.config" ]; then
    echo "Creando backup de ~/.config en $BACKUP_DIR..."
    sudo -u "$REAL_USER" cp -r "$REAL_HOME/.config" "$BACKUP_DIR"
    echo "¡Backup creado con éxito!"
  else
    echo "No se encontró la carpeta ~/.config para respaldar."
  fi
fi
echo

# --- 2. XDG USER DIRS ---
if ask_confirm "Quieres actualizar los directorios de usuario xdg (xdg-user-dirs)?"; then
  echo "Actualizando directorios de usuario..."
  sudo -u "$REAL_USER" xdg-user-dirs-update
  echo "Directorios de usuario actualizados."
fi
echo

# --- 3. LIGHTWEIGHT DISPLAY MANAGER (greetd) ---
if ask_confirm "Quieres configurar y habilitar Greetd como gestor de entrada (display manager)?"; then
  echo "Configurando Greetd..."
  sudo mkdir -p /etc/greetd
  sudo cp Root_Configs/etc/greetd/config.toml /etc/greetd/config.toml
  sudo systemctl enable greetd.service
  echo "Greetd configurado y habilitado."
fi
echo

# --- 4. NETWORK & NOTIFICATIONS ---
if ask_confirm "Quieres instalar y configurar NetworkManager junto con las notificaciones de Wi-Fi?"; then
  echo "Instalando networkmanager..."
  sudo pacman -S --needed --noconfirm networkmanager
  echo "Habilitando servicio NetworkManager..."
  sudo systemctl enable NetworkManager
  
  echo "Configurando script de notificación de Wi-Fi..."
  sudo mkdir -p /etc/NetworkManager/dispatcher.d
  # Reemplazar 'richard' con el usuario real en el script del dispatcher de red
  sed "s/USER_NAME=richard/USER_NAME=$REAL_USER/g" Root_Configs/etc/NetworkManager/dispatcher.d/50-wifi-notify > /tmp/50-wifi-notify
  sudo cp /tmp/50-wifi-notify /etc/NetworkManager/dispatcher.d/50-wifi-notify
  sudo chmod +x /etc/NetworkManager/dispatcher.d/50-wifi-notify
  rm -f /tmp/50-wifi-notify
  echo "NetworkManager y notificaciones configurados."
fi
echo

# --- 5. SOUND (Pipewire) ---
if ask_confirm "Quieres instalar y habilitar los servicios de audio de PipeWire?"; then
  echo "Instalando paquetes de Pipewire..."
  sudo pacman -S --needed --noconfirm pipewire pipewire-pulse wireplumber alsa-utils
  
  echo "Habilitando servicios a nivel de usuario..."
  sudo -u "$REAL_USER" systemctl --user enable pipewire pipewire-pulse wireplumber
  echo "Audio (Pipewire) habilitado."
fi
echo

# --- 6. BLUETOOTH & SYSTEM PORTS ---
if ask_confirm "Quieres instalar y habilitar bluetooth y herramientas de puertos (usbutils, udisks2)?"; then
  echo "Instalando paquetes..."
  sudo pacman -S --needed --noconfirm bluez bluez-utils usbutils udisks2
  echo "Habilitando servicio de Bluetooth..."
  sudo systemctl enable bluetooth
  echo "Bluetooth habilitado."
fi
echo

# --- 7. SECRET AGENT & AUTHENTICATION ---
if ask_confirm "Quieres instalar gnome-keyring y hyprpolkitagent para el manejo de credenciales y autenticación?"; then
  echo "Instalando keyring y polkit agent..."
  sudo pacman -S --needed --noconfirm gnome-keyring hyprpolkitagent
  echo "Habilitando servicios a nivel de usuario..."
  sudo -u "$REAL_USER" systemctl --user enable gnome-keyring-daemon.service
  sudo -u "$REAL_USER" systemctl --user enable --now hyprpolkitagent.service
  echo "Keyring y Polkit configurados."
fi
echo

# --- 8. DETECT OR INSTALL AUR HELPER (paru/yay) ---
echo "Buscando helper de AUR (paru o yay)..."
AUR_HELPER=""
if command -v paru &> /dev/null; then
  AUR_HELPER="paru"
elif command -v yay &> /dev/null; then
  AUR_HELPER="yay"
fi

if [ -z "$AUR_HELPER" ]; then
  echo "No se detectó paru ni yay."
  echo "Por favor selecciona cuál deseas instalar:"
  select helper_choice in "paru" "yay" "Ninguno/Cancelar"; do
    case $helper_choice in
      paru)
        echo "Instalando Paru desde AUR..."
        sudo -u "$REAL_USER" bash -c '
          cd /tmp
          rm -rf paru
          git clone https://aur.archlinux.org/paru.git
          cd paru
          makepkg -si --noconfirm
        '
        AUR_HELPER="paru"
        break
        ;;
      yay)
        echo "Instalando Yay desde AUR..."
        sudo -u "$REAL_USER" bash -c '
          cd /tmp
          rm -rf yay
          git clone https://aur.archlinux.org/yay.git
          cd yay
          makepkg -si --noconfirm
        '
        AUR_HELPER="yay"
        break
        ;;
      *)
        echo "Instalación de helper AUR omitida."
        break
        ;;
    esac
  done
else
  echo "Se detectó '$AUR_HELPER' como helper de AUR."
fi
echo

# --- 9. INSTALL AUR PACKAGES ---
if [ -n "$AUR_HELPER" ]; then
  if ask_confirm "Quieres instalar los paquetes de AUR necesarios usando $AUR_HELPER?"; then
    echo "Instalando paquetes de AUR (incluyendo wlogout, xdg-desktop-portal-termfilechooser, rofi-wayland, matugen-bin, awww, rmpc-git)..."
    # Instalamos los paquetes específicos de AUR para evitar fallos de pacman
    sudo -u "$REAL_USER" $AUR_HELPER -S --needed --noconfirm wlogout xdg-desktop-portal-termfilechooser rofi-wayland matugen-bin awww rmpc-git
  fi
else
  echo "Advertencia: Sin un helper de AUR, algunos componentes clave como wlogout, matugen y rmpc no se podrán instalar automáticamente."
fi
echo

# --- 10. INSTALL PACMAN CORE PACKAGES ---
if ask_confirm "Quieres instalar los paquetes core y utilidades oficiales desde Pacman?"; then
  echo "Instalando paquetes core..."
  sudo pacman -S --needed --noconfirm hyprland waybar mako foot fish hyprlock hypridle hyprsunset brightnessctl playerctl power-profiles-daemon wl-clipboard cliphist grim slurp satty wf-recorder fastfetch btop imagemagick bash-completion gedit mpd
fi
echo

# --- 11. DEPLOY USER CONFIGURATIONS ---
if ask_confirm "Quieres desplegar las configuraciones (.config, .bashrc, .inputrc, Pictures) a tu usuario?"; then
  echo "Creando directorios y copiando configuraciones..."
  sudo -u "$REAL_USER" mkdir -p "$REAL_HOME/.config"
  
  # Copiar carpetas config
  sudo -u "$REAL_USER" cp -r .config/* "$REAL_HOME/.config/"
  
  # Copiar archivos root home
  sudo -u "$REAL_USER" cp .bashrc "$REAL_HOME/"
  sudo -u "$REAL_USER" cp .inputrc "$REAL_HOME/"
  
  # Copiar Wallpapers
  sudo -u "$REAL_USER" cp -r Pictures "$REAL_HOME/"
  
  # Aplicar sustitución de usuario dinámico en los archivos de configuración copiados
  echo "Actualizando rutas de usuario en configuraciones de usuario..."
  sed -i "s|/home/richard|/home/$REAL_USER|g" "$REAL_HOME/.config/gtk-3.0/bookmarks"
  sed -i "s|/home/richard|/home/$REAL_USER|g" "$REAL_HOME/.config/xdg-desktop-portal-termfilechooser/config"
  
  # Inicializar la paleta de Matugen y el enlace del wallpaper
  FIRST_WALL=$(find "$REAL_HOME/Pictures/Wallpapers" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) 2>/dev/null | head -n 1)
  if [ -n "$FIRST_WALL" ] && command -v matugen &> /dev/null; then
    echo "Inicializando paleta de Matugen con el wallpaper: $FIRST_WALL..."
    sudo -u "$REAL_USER" mkdir -p "$REAL_HOME/.config/hypr"
    sudo -u "$REAL_USER" ln -sf "$FIRST_WALL" "$REAL_HOME/.config/hypr/current_wallpaper"
    sudo -u "$REAL_USER" matugen image "$FIRST_WALL"
  fi
  
  echo "Configuraciones copiadas y personalizadas para el usuario $REAL_USER."
fi
echo

# --- 12. MUSIC PLAYER SETUP (MPD & RMPC) ---
if ask_confirm "Quieres configurar e inicializar MPD y RMPC como reproductores de música?"; then
  echo "Creando directorios locales de MPD..."
  sudo -u "$REAL_USER" mkdir -p "$REAL_HOME/.local/share/mpd/playlists"
  sudo -u "$REAL_USER" touch "$REAL_HOME/.local/share/mpd/database"
  
  echo "Habilitando servicio MPD a nivel de usuario..."
  sudo -u "$REAL_USER" systemctl --user enable --now mpd.service
  echo "MPD configurado correctamente."
fi
echo

# --- 13. AUTOMATIC POWER PROFILES ---
if ask_confirm "Quieres instalar la regla de Udev para el cambio automático de perfiles de energía (batería/corriente)?"; then
  echo "Configurando regla de Udev de energía..."
  REAL_UID=$(id -u "$REAL_USER")
  sed -e "s/-u richard/-u $REAL_USER/g" -e "s/run\/user\/1000/run\/user\/$REAL_UID/g" Root_Configs/etc/udev/rules.d/99-power-profile.rules > /tmp/99-power-profile.rules
  sudo cp /tmp/99-power-profile.rules /etc/udev/rules.d/99-power-profile.rules
  rm -f /tmp/99-power-profile.rules
  
  echo "Recargando reglas de udev..."
  sudo udevadm control --reload-rules && sudo udevadm trigger
  echo "Reglas de energía instaladas."
fi
echo

# --- 14. COMPILING RELOAD AND REBOOT ---
echo "Recargando configuraciones de Hyprland..."
if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
  sudo -u "$REAL_USER" hyprctl reload || true
fi

echo "========================================="
echo "  ¡Instalación completada con éxito!     "
echo "========================================="
echo

if ask_confirm "Se recomienda reiniciar el sistema para aplicar todos los cambios. ¿Quieres reiniciar ahora?"; then
  echo "Reiniciando el sistema..."
  sudo reboot
else
  echo "Instalación terminada. Por favor reinicia tu sistema manualmente más tarde."
fi
