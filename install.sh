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
  echo "Error: This script should not be executed directly by the root account."
  echo "Please run it as a normal user, or using sudo (e.g., 'sudo ./install.sh')."
  exit 1
fi

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========================================="
echo "  Arch Rice Installer (Hyprland)         "
echo "========================================="
echo "Real user detected: $REAL_USER"
echo "Real home directory: $REAL_HOME"
echo "========================================="
echo

# Helper function for interactive yes/no confirmations
ask_confirm() {
  local prompt="$1"
  local reply
  read -p "$prompt [Y/n]: " reply
  case "$reply" in
    [Nn][Oo]|[Nn]) return 1 ;;
    *) return 0 ;; # Default to Yes
  esac
}

# --- 1. CONFIG BACKUP ---
if ask_confirm "Do you want to create a backup of your current ~/.config directory?"; then
  BACKUP_DIR="$REAL_HOME/.config.backup-$(date +%Y%m%d-%H%M%S)"
  if [ -d "$REAL_HOME/.config" ]; then
    echo "Creating backup of ~/.config to $BACKUP_DIR..."
    sudo -u "$REAL_USER" cp -r "$REAL_HOME/.config" "$BACKUP_DIR"
    echo "Backup created successfully!"
  else
    echo "No ~/.config directory found to back up."
  fi
fi
echo

# --- 2. XDG USER DIRS ---
if ask_confirm "Do you want to update the XDG user directories (xdg-user-dirs)?"; then
  echo "Updating user directories..."
  sudo -u "$REAL_USER" xdg-user-dirs-update
  echo "User directories updated."
fi
echo

# --- 3. LIGHTWEIGHT DISPLAY MANAGER (greetd) ---
if ask_confirm "Do you want to configure and enable Greetd as your display manager?"; then
  echo "Configuring Greetd..."
  sudo mkdir -p /etc/greetd
  sudo cp root_configs/etc/greetd/config.toml /etc/greetd/config.toml
  sudo mkdir -p /etc/systemd/system/greetd.service.d
  sudo cp root_configs/etc/systemd/system/greetd.service.d/override.conf /etc/systemd/system/greetd.service.d/override.conf
  sudo systemctl enable greetd.service
  echo "Greetd configured and enabled."
fi
echo

# --- 4. NETWORK & NOTIFICATIONS ---
if ask_confirm "Do you want to install and configure NetworkManager along with Wi-Fi notifications?"; then
  echo "Installing networkmanager..."
  sudo pacman -S --needed --noconfirm networkmanager
  echo "Enabling NetworkManager service..."
  sudo systemctl enable NetworkManager
  
  echo "Configuring Wi-Fi notification script..."
  sudo mkdir -p /etc/NetworkManager/dispatcher.d
  sed "s/USER_NAME=richard/USER_NAME=$REAL_USER/g" root_configs/etc/NetworkManager/dispatcher.d/50-wifi-notify > /tmp/50-wifi-notify
  sudo cp /tmp/50-wifi-notify /etc/NetworkManager/dispatcher.d/50-wifi-notify
  sudo chmod +x /etc/NetworkManager/dispatcher.d/50-wifi-notify
  rm -f /tmp/50-wifi-notify
  echo "NetworkManager and notifications configured."
fi
echo

# --- 5. SOUND (Pipewire) ---
if ask_confirm "Do you want to install and enable PipeWire audio services?"; then
  echo "Installing PipeWire packages..."
  sudo pacman -S --needed --noconfirm pipewire pipewire-pulse wireplumber alsa-utils
  
  echo "Enabling user-level services..."
  sudo -u "$REAL_USER" systemctl --user enable pipewire pipewire-pulse wireplumber
  echo "Audio (PipeWire) enabled."
fi
echo

# --- 6. BLUETOOTH & SYSTEM PORTS ---
if ask_confirm "Do you want to install and enable Bluetooth and port utilities (usbutils, udisks2)?"; then
  echo "Installing packages..."
  sudo pacman -S --needed --noconfirm bluez bluez-utils usbutils udisks2
  echo "Enabling Bluetooth service..."
  sudo systemctl enable bluetooth
  echo "Bluetooth enabled."
fi
echo

# --- 7. SECRET AGENT & AUTHENTICATION ---
if ask_confirm "Do you want to install gnome-keyring and hyprpolkitagent for credential and authentication management?"; then
  echo "Installing keyring and polkit agent..."
  sudo pacman -S --needed --noconfirm gnome-keyring hyprpolkitagent
  echo "Enabling user-level services..."
  sudo -u "$REAL_USER" systemctl --user enable gnome-keyring-daemon.service
  sudo -u "$REAL_USER" systemctl --user enable --now hyprpolkitagent.service
  echo "Keyring and Polkit configured."
fi
echo

# --- 8. DETECT OR INSTALL AUR HELPER (paru/yay) ---
echo "Searching for AUR helper (paru or yay)..."
AUR_HELPER=""
if command -v paru &> /dev/null; then
  AUR_HELPER="paru"
elif command -v yay &> /dev/null; then
  AUR_HELPER="yay"
fi

if [ -z "$AUR_HELPER" ]; then
  echo "No paru or yay helper detected."
  echo "Please select which helper you want to install:"
  select helper_choice in "paru" "yay" "None/Cancel"; do
    case $helper_choice in
      paru)
        echo "Installing Paru from AUR..."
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
        echo "Installing Yay from AUR..."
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
        echo "AUR helper installation skipped."
        break
        ;;
    esac
  done
else
  echo "Detected '$AUR_HELPER' as your AUR helper."
fi
echo

# --- 9. INSTALL AUR PACKAGES ---
if [ -n "$AUR_HELPER" ]; then
  if ask_confirm "Do you want to install required AUR packages using $AUR_HELPER?"; then
    echo "Installing AUR packages (wlogout, xdg-desktop-portal-termfilechooser, pipes.sh, tty-clock, unimatrix)..."
    sudo -u "$REAL_USER" $AUR_HELPER -S --needed --noconfirm wlogout xdg-desktop-portal-termfilechooser pipes.sh tty-clock unimatrix-git cbonsai
  fi
else
  echo "Warning: Without an AUR helper, some key components like wlogout, xdg-desktop-portal-termfilechooser, and CLI decoration tools cannot be installed automatically."
fi
echo

# --- 10. INSTALL PACMAN CORE PACKAGES & FONTS ---
if ask_confirm "Do you want to install the core packages, fonts, and official utilities from Pacman?"; then
  echo "Installing core packages..."
  sudo pacman -S --needed --noconfirm \
    hyprland waybar mako foot kitty fish hyprlock hypridle hyprsunset \
    brightnessctl playerctl power-profiles-daemon wl-clipboard cliphist grim slurp satty \
    wf-recorder fastfetch btop imagemagick bash-completion gedit rofi-wayland rofi-calc rofi-emoji \
    matugen mpd awww rmpc pamixer libnotify xdg-desktop-portal xdg-desktop-portal-hyprland \
    xdg-desktop-portal-gtk ffmpeg jq fd ripgrep fzf poppler xsel resvg chafa perl-image-exiftool wob cava \
    ttf-jetbrains-mono-nerd noto-fonts-emoji noto-fonts-cjk
fi
echo

# --- 11. DEPLOY USER CONFIGURATIONS ---
if ask_confirm "Do you want to deploy the user configurations (.config, .bashrc, .inputrc) to your home directory?"; then
  echo "Creating directories and copying configurations..."
  sudo -u "$REAL_USER" mkdir -p "$REAL_HOME/.config"
  
  # Copy config folders
  sudo -u "$REAL_USER" cp -r .config/* "$REAL_HOME/.config/"
  
  # Copy root home files
  sudo -u "$REAL_USER" cp .bashrc "$REAL_HOME/"
  sudo -u "$REAL_USER" cp .inputrc "$REAL_HOME/"
  
  # Apply dynamic username substitutions in copied configurations
  echo "Updating user paths in configurations..."
  sed -i "s|/home/richard|/home/$REAL_USER|g" "$REAL_HOME/.config/gtk-3.0/bookmarks" 2>/dev/null || true
  sed -i "s|/home/richard|/home/$REAL_USER|g" "$REAL_HOME/.config/xdg-desktop-portal-termfilechooser/config" 2>/dev/null || true
  
  # Enable Waybar & battery monitor systemd user services
  if [ -f "$REAL_HOME/.config/systemd/user/waybar.service" ]; then
    echo "Enabling Waybar systemd user service..."
    sudo -u "$REAL_USER" systemctl --user enable waybar.service || echo "Warning: Failed to enable waybar.service"
  fi

  if [ -f "$REAL_HOME/.config/systemd/user/battery-check.timer" ]; then
    echo "Enabling Battery monitor systemd user timer..."
    sudo -u "$REAL_USER" systemctl --user enable --now battery-check.timer || echo "Warning: Failed to enable battery-check.timer"
  fi
  
  echo "Configurations copied and customized for user $REAL_USER."
fi
echo

# --- 12. WALLPAPERS SETUP ---
if ask_confirm "Do you want to download and install the Wallpapers pack from GitHub (~/Pictures/Wallpapers)?"; then
  echo "Downloading wallpapers repository..."
  sudo -u "$REAL_USER" mkdir -p "$REAL_HOME/Pictures"
  
  # Clone the dedicated wallpapers repository directly to the user's Pictures folder
  sudo -u "$REAL_USER" rm -rf "$REAL_HOME/Pictures/Wallpapers"
  if sudo -u "$REAL_USER" git clone --depth 1 "https://github.com/RichardKastark/Arch_Wallpapers.git" "$REAL_HOME/Pictures/Wallpapers"; then
    # Initialize Matugen palette and wallpaper symlink
    FIRST_WALL=$(find "$REAL_HOME/Pictures/Wallpapers" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) 2>/dev/null | head -n 1)
    if [ -n "$FIRST_WALL" ] && command -v matugen &> /dev/null; then
      echo "Initializing Matugen palette with wallpaper: $FIRST_WALL..."
      sudo -u "$REAL_USER" mkdir -p "$REAL_HOME/.config/hypr"
      sudo -u "$REAL_USER" ln -sf "$FIRST_WALL" "$REAL_HOME/.config/hypr/current_wallpaper"
      sudo -u "$REAL_USER" matugen image "$FIRST_WALL"
    fi
    echo "Wallpapers downloaded and Matugen initialized successfully."
  else
    echo "Warning: Failed to clone Wallpapers repository from GitHub."
    echo "Make sure the repository exists and is public, or check your connection."
  fi
fi
echo

# --- 13. MUSIC PLAYER SETUP (MPD & RMPC) ---
if ask_confirm "Do you want to configure and initialize MPD and RMPC as your music players?"; then
  echo "Creating local MPD directories..."
  sudo -u "$REAL_USER" mkdir -p "$REAL_HOME/.local/share/mpd/playlists"
  sudo -u "$REAL_USER" touch "$REAL_HOME/.local/share/mpd/database"
  
  echo "Enabling user-level MPD systemd service..."
  sudo -u "$REAL_USER" systemctl --user enable --now mpd.service
  echo "MPD and RMPC configured successfully."
fi
echo

# --- 14. AUTOMATIC POWER PROFILES & SYSTEM TIMEOUTS ---
if ask_confirm "Do you want to install system root configurations (power profiles rule, shutdown timeout, zram)?"; then
  echo "Configuring power profile Udev rule..."
  REAL_UID=$(id -u "$REAL_USER")
  sed -e "s/-u richard/-u $REAL_USER/g" -e "s/run\/user\/1000/run\/user\/$REAL_UID/g" root_configs/etc/udev/rules.d/99-power-profile.rules > /tmp/99-power-profile.rules
  sudo cp /tmp/99-power-profile.rules /etc/udev/rules.d/99-power-profile.rules
  rm -f /tmp/99-power-profile.rules
  
  echo "Deploying system shutdown timeout (15s limit)..."
  sudo mkdir -p /etc/systemd/system.conf.d
  sudo cp root_configs/etc/systemd/system.conf.d/timeout.conf /etc/systemd/system.conf.d/timeout.conf
  
  if [ -f "root_configs/etc/systemd/zram-generator.conf" ]; then
    echo "Deploying ZRAM memory compression configuration..."
    sudo cp root_configs/etc/systemd/zram-generator.conf /etc/systemd/zram-generator.conf
  fi

  echo "Reloading udev rules..."
  sudo udevadm control --reload-rules && sudo udevadm trigger
  echo "System root configurations installed."
fi
echo

# --- 15. OPTIONAL USER PRODUCTIVITY & SYSTEM UTILITIES ---
if ask_confirm "Do you want to install optional functional user applications (mpv, gthumb, libreoffice, nwg-displays, gdu, duf, powertop, reflector, flatseal, qalculate, compression tools)?"; then
  echo "Installing optional official repository applications..."
  sudo pacman -S --needed --noconfirm \
    nwg-displays 7zip unzip unrar gdu duf powertop reflector flatseal qalculate-gtk \
    mpv gthumb gst-plugins-ugly gst-libav libreoffice-fresh
  
  if [ -n "$AUR_HELPER" ]; then
    if ask_confirm "Do you also want to install optional AUR applications (visual-studio-code-bin, google-chrome, masterpdfeditor)?"; then
      echo "Installing optional AUR packages..."
      sudo -u "$REAL_USER" $AUR_HELPER -S --needed --noconfirm visual-studio-code-bin google-chrome masterpdfeditor
    fi
  fi
  echo "Optional user utilities installed."
fi
echo

# --- 16. CLEANUP INSTALLATION DIRECTORY ---
if ask_confirm "Do you want to delete the cloned repository directory ($DIR) to keep the system clean?"; then
  echo "Cleaning up installation files..."
  cd "$REAL_HOME"
  rm -rf "$DIR"
  echo "Installation directory removed successfully!"
fi
echo

# --- 17. RELOAD AND REBOOT ---
echo "Reloading Hyprland configuration..."
if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
  sudo -u "$REAL_USER" hyprctl reload || true
fi

echo "========================================="
echo "  Installation Completed Successfully!   "
echo "========================================="
echo

if ask_confirm "A system reboot is highly recommended to apply all changes. Reboot now?"; then
  echo "Rebooting system..."
  sudo reboot
else
  echo "Installation finished. Please reboot your system manually later."
fi
