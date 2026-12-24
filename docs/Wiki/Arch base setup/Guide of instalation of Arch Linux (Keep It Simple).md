# Ultimate Guide — Arch Linux 
### BTRFS · LUKS 

> **Reference Hardware (update when switching laptops):**
> - Laptop: HP EliteBook G8
> - CPU: AMD Ryzen 7 Pro
> - GPU: Integrated AMD → `mesa + vulkan-radeon` drivers
>
> - Storage: `YOUR_DISC`
> - User: `YOUR_USER`
> 	- It is recommended that your username is a single lowercase word without spaces, such as: richard, jackson, elena, john
>
> **Target Partition Scheme (clean disk):**
> - `p1` → 600MB EFI (fat32)
> - `p2` → Arch (rest of disk, LUKS + BTRFS)

> **⚠️ FUTURE NOTE:** If any application in this guide is no longer maintained, look for its active alternative in:
> - https://archlinux.org/packages/ (official packages)
> - https://aur.archlinux.org (AUR)
> - https://flathub.org (Flatpak)
> Update the package name and corresponding command.

---

## ⚠️ Warnings Before Starting

1. **Backup** any important data before touching partitions.
2. Everything is done from the **Arch Linux ISO** — download it from https://archlinux.org/download/
3. Flash to USB using:
   ```bash
   sudo dd if=archlinux-*.iso of=/dev/sdX bs=4M status=progress
   ```
   (replace `sdX` with your USB, verify it with `lsblk`)
   Or use **Balena Etcher** / **Fedora Media Writer** if you prefer a graphical interface.
4. Disable **Secure Boot** in the BIOS before booting from the USB.
   - HP: `F10` → Security → Secure Boot → Disabled → `F10` Save
---

# PHASE 0 — Booting from Arch USB

Reboot and boot from the Arch Linux USB.

Select:
```
Arch Linux install medium (x86_64, UEFI)
```

ACPI BIOS Errors during boot are **harmless** on HP/Lenovo laptops.

Connect to WiFi (If using an Ethernet cable, check if the system detects it; if not, connect to WiFi):
```bash
iwctl
station wlan0 connect "WiFiNetworkName" 
exit
```

Verify connection:
```bash
ping archlinux.org -c 3
```

Optional — increase console font size for better visibility:
```bash
setfont ter-132b
# Adjust the size by varying the number 132 to your preference
```

---

# PHASE 1 — Disk Partitioning

## 1.1 Identify the Disk

```bash
lsblk
```

Identify your physical disk and keep its naming scheme in mind depending on the drive type. Throughout this guide, we will use the following placeholders that you must replace with your actual values:
- `YOUR_DEVICE`: Your entire disk identifier.
- `YOUR_DEVICE_PART1`: Your EFI partition (usually the first one).
- `YOUR_DEVICE_PART2`: Your encrypted system partition (usually the second one).

| Disk Type | Disk (`YOUR_DEVICE`) | EFI Partition (`YOUR_DEVICE_PART1`) | System Partition (`YOUR_DEVICE_PART2`) |
| :--- | :--- | :--- | :--- |
| **NVMe (M.2)** | `/dev/nvme0n1` | `/dev/nvme0n1p1` | `/dev/nvme0n1p2` |
| **SATA (SSD/HDD)** | `/dev/sda` | `/dev/sda1` | `/dev/sda2` |

## 1.2 Create Partitions with parted

```bash
parted /dev/YOUR_DEVICE
```

Within parted:
```
(parted) mklabel gpt
(parted) unit GiB
(parted) mkpart primary fat32 1MiB 601MiB
(parted) set 1 esp on
(parted) mkpart primary 601MiB 100%
(parted) quit
```

Verify that they were created correctly:
```bash
lsblk
```

## 1.3 Format EFI

```bash
mkfs.fat -F32 /dev/YOUR_DEVICE_PART1
```

---

# PHASE 2 — LUKS Encryption + BTRFS + Subvolumes

## 2.1 Encrypt with LUKS

```bash
cryptsetup luksFormat /dev/YOUR_DEVICE_PART2
# Type YES (uppercase) and define a secure password
```

Open the container:
```bash
cryptsetup open /dev/YOUR_DEVICE_PART2 cryptarch
```

## 2.2 Create BTRFS

```bash
mkfs.btrfs -L ARCH /dev/mapper/cryptarch
mount /dev/mapper/cryptarch /mnt
```

## 2.3 Create Subvolumes

```bash
btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
btrfs subvolume create /mnt/@snapshots
umount /mnt
```

## 2.4 Mount with Correct Options

```bash
mount -o subvol=@,noatime,compress=zstd /dev/mapper/cryptarch /mnt

mkdir -p /mnt/home /mnt/.snapshots /mnt/boot

mount -o subvol=@home,noatime,compress=zstd /dev/mapper/cryptarch /mnt/home
mount -o subvol=@snapshots,noatime,compress=zstd /dev/mapper/cryptarch /mnt/.snapshots
mount /dev/YOUR_DEVICE_PART1 /mnt/boot
```

---

# PHASE 3 — Install Base System

> 💡 **Note on the Kernel:** Replace `KERNEL` in the command below with your preferred option:
> - `linux-lts` *(Recommended)*: Long-Term Support kernel. Maximum stability, ideal for everyday use on laptops.
> - `linux`: The standard stable kernel. Ideal if you have state-of-the-art hardware that requires very new drivers.
> - `linux-zen`: Modified kernel with optimizations for lower latency, better interactive performance, and gaming.

```bash
pacstrap /mnt \
  base KERNEL linux-firmware \
  sudo base-devel git \
  xdg-user-dirs openssl \
  wayland xorg-xwayland \
  btrfs-progs cryptsetup \
  nano 
```

> If any package fails with "target not found", remove it from the command and try again.
> Run as a single line if the backslashes cause issues.

---

# PHASE 4 — Generate fstab

```bash
genfstab -U /mnt >> /mnt/etc/fstab
cat /mnt/etc/fstab
# Verify that /, /home, /.snapshots, and /boot appear
```

---

# PHASE 5 — Enter the System (chroot)

```bash
arch-chroot /mnt
```

---

# PHASE 6 — Basic Configuration

## Timezone

To configure your timezone, you must create a symbolic link from `/usr/share/zoneinfo/REGION/CITY` to `/etc/localtime`.

```bash
# 1. List regions (e.g. America, Europe, Asia)
ls /usr/share/zoneinfo/

# 2. Find your city within your region
ls /usr/share/zoneinfo/REGION  # Example: ls /usr/share/zoneinfo/America

# 3. Link your timezone (replace REGION/CITY with your actual details)
ln -sf /usr/share/zoneinfo/REGION/CITY /etc/localtime

# 4. Synchronize the system clock with hardware
hwclock --systohc
```

> 📌 **Examples of common timezones:**
> - Mexico: `/usr/share/zoneinfo/America/Mexico_City`
> - Colombia: `/usr/share/zoneinfo/America/Bogota`
> - Spain: `/usr/share/zoneinfo/Europe/Madrid`
> - Argentina: `/usr/share/zoneinfo/America/Argentina/Buenos_Aires`

## Locales (Language and Region)

The system language defines character encoding and localization. It is recommended to always keep the base English (`en_US.UTF-8`) enabled for console compatibility, in addition to your native region if desired.

```bash
nano /etc/locale.gen
```

Within the file, search for and uncomment (removing the `#` symbol at the beginning) the lines for your preferred languages:

> 📌 **Common locales to uncomment:**
> - English (Recommended base due to complete translation coverage): `en_US.UTF-8 UTF-8`
> - Mexico: `es_MX.UTF-8 UTF-8`
> - Spain: `es_ES.UTF-8 UTF-8`
> - Colombia: `es_CO.UTF-8 UTF-8`
> - Argentina: `es_AR.UTF-8 UTF-8`

Save and close (`Ctrl + O`, `Enter`, `Ctrl + X`), then run:

```bash
# Generate the locales you just uncommented
locale-gen

# Set the main language of your system (example: es_MX.UTF-8 or en_US.UTF-8)
echo "LANG=YOUR_LOCALE.UTF-8" > /etc/locale.conf
```

## Hostname and Hosts
```bash
echo arch > /etc/hostname

nano /etc/hosts
```
Content:
```
127.0.0.1   localhost
::1         localhost
127.0.1.1   arch.localdomain arch
```

---

# PHASE 7 — initramfs for LUKS ⚠️ CRITICAL

Without this step, Arch cannot decrypt your drive and will not boot.

```bash
nano /etc/mkinitcpio.conf
```

Find the line `HOOKS=` (the one without `#`) and replace it with:
```
HOOKS=(base udev autodetect microcode modconf block encrypt btrfs filesystems keyboard fsck)
```

Key changes: replace `systemd` with `udev`, keep `microcode`, remove `kms keymap sd-vconsole`, add `encrypt btrfs`.

Regenerate:
```bash
mkinitcpio -P
```

Verify that it says `Initcpio image generation successful` for the installed kernel (e.g. `linux-lts` or `linux`).

---

# PHASE 8 — GRUB (Bootloader)

## Install
```bash
pacman -S grub efibootmgr
```

## Get the UUID of the physical partition (`YOUR_DEVICE_PART2`, NOT the mapper)
```bash
blkid /dev/YOUR_DEVICE_PART2
# Copy the UUID="..." — save it
```

## Configure GRUB for LUKS
```bash
nano /etc/default/grub
```

Modify/add (replace `UUID-OF-P2` with the actual UUID):
```bash
GRUB_CMDLINE_LINUX="cryptdevice=UUID=UUID-OF-P2:cryptarch root=/dev/mapper/cryptarch rootflags=subvol=@"
GRUB_ENABLE_CRYPTODISK=y
```

Make sure they do NOT have `#` at the beginning.

## Install GRUB in EFI
```bash
grub-install \
  --target=x86_64-efi \
  --efi-directory=/boot \
  --bootloader-id=arch \
  --recheck
```

## Generate Configuration
```bash
grub-mkconfig -o /boot/grub/grub.cfg
```

> If the command errors due to backticks or quotes, check that `GRUB_CMDLINE_LINUX` uses normal double quotes `"`, not backticks `` ` ``.
> Pacman never overwrites `/etc/default/grub` — you can leave it alone after updates. After updating the `grub` package, you do need to regenerate using `grub-mkconfig`.

---

# PHASE 9 — User

```bash
useradd -m -G wheel,audio,video,storage -s /bin/bash YOUR_USER
passwd YOUR_USER
```

Enable sudo:
```bash
EDITOR=nano visudo
# Uncomment: %wheel ALL=(ALL:ALL) ALL
```

> It is not necessary to create a root password — `sudo -i` with the password of YOUR_USER is sufficient.

---

# PHASE 10 — Graphics Drivers

> Check which processor your laptop or computer has, whether Intel or AMD, and if it features an NVIDIA GPU

**AMD:**
```bash
pacman -S mesa vulkan-radeon 
```

**Intel:**
```bash
pacman -S mesa vulkan-intel 
```

**NVIDIA (if applicable):**
```bash
pacman -S nvidia nvidia-utils nvidia-dkms
```

To identify your GPU:
```bash
lspci | grep -i vga
```

---

# * PHASE 11 — Lightweight Display Manager (greetd and greetd-tuigreet)
> ⚠️ **Note:** If you are going to install a full Desktop Environment (such as KDE Plasma, GNOME, Cinnamon, or Xfce), skip this phase completely. These environments already include and install their own integrated display manager (GDM, SDDM, or LightDM).


```bash
pacman -S greetd greetd-tuigreet
systemctl enable greetd
mkdir -p /etc/greetd/
nano /etc/greetd/config.toml
```
Content:
```
[terminal]
# The VT to run the greeter on. Can be "next", "current" or a number
# designating the VT.
vt = 1

# The default session, also known as the greeter.
[default_session]

# `agreety` is the bundled agetty/login-lookalike. You can replace `/bin/sh`
# with whatever you want started, such as `sway`.
command = "tuigreet --time --remember --remember-session --sessions /usr/share/wayland-sessions --asterisks --greeting 'Arch Linux'"

# The user to run the command as. The privileges this user must have depends
# on the greeter. A graphical greeter may for example require the user to be
# in the `video` group.
user = "greeter"
```

# PHASE 12 — Network and RAM
## Network

```bash
pacman -S networkmanager 
systemctl enable NetworkManager
```

## RAM

```bash
pacman -S zram-generator earlyoom
systemctl enable earlyoom
```

Configure zram (RAM compression):
```bash
nano /etc/systemd/zram-generator.conf
```
Content:
```
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
```

# * PHASE 13 — Sound
> ⚠️ **Note:** If you are going to install a full Desktop Environment, you can skip this phase, as most DEs install and configure the sound subsystem (usually pipewire) automatically as part of their dependencies.


```bash
pacman -S pipewire pipewire-pulse wireplumber alsa-utils 
```

Enable audio:
```bash
systemctl --user enable pipewire pipewire-pulse wireplumber
```

---
# PHASE 14 — Bluetooth, Ports, and Mobile Devices

```bash
pacman -S bluez bluez-utils usbutils udisks2
systemctl enable bluetooth
```

---

# PHASE 15 — Security

## Snapshots (BTRFS + snapper)
```bash
pacman -S snapper grub-btrfs
snapper -c root create-config /
```

## Firewall
```bash
pacman -S ufw
systemctl enable ufw
ufw enable
```

## * Secrets Agent
> ⚠️ **Note:** If you are going to install a full Desktop Environment (GNOME, KDE), you can skip this section, as these desktops manage their own keyrings natively.

In Hyprland/Wayland sessions, NetworkManager needs a secrets agent to retrieve saved passwords. Without this, WiFi will fail silently or prompt for password on every boot.

```bash
pacman -S gnome-keyring
systemctl --user enable gnome-keyring-daemon.service
```

## * Secrets Agent Deployer
> ⚠️ **Note:** Skip if installing a full Desktop Environment, as they come built-in with their own privilege authentication agents (Polkit).

### If using Hyprland or Wayland
```bash
pacman -S hyprpolkitagent
systemctl --user enable --now hyprpolkitagent.service
```
### If using any other Window Manager
```bash
pacman -S polkit-gnome
# Look for a tutorial on how to activate it specifically in your own Window Manager
```

## Fingerprint (if supported by hardware)
```bash
pacman -S fprintd
```

# PHASE 16 — Exit and Reboot

```bash
exit
umount -R /mnt
cryptsetup close cryptarch
reboot
```

Extract the USB. You will see GRUB asking for your Arch LUKS password.

---

# Post-install (first boot from Arch)

Log in with your username. 

Connect to WiFi if you do not have Ethernet:
```bash
nmcli device wifi connect "NetworkName" password "password"
```

# Install AUR helper
> Only choose one, your preferred one:

It is recommended to install **Paru** directly as it is better optimized than yay: it has better optimization, runs faster, is easier to manage, and consumes less RAM since it is written in *Rust*, though it depends on the use cases and needs of each user. 

## Install Paru
```bash
cd /tmp
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
```

## Install yay
```bash
cd /tmp
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
```

# Flatpak
```bash
sudo pacman -S flatpak
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

# User Configuration

## Create Standard Folders
```bash
xdg-user-dirs-update
```

## Install Window Manager and Desktop Environment
- To install a desktop environment of your choice, search for tutorials specific to that environment, since this guide is limited to the base system setup of Arch Linux.

### Differences between Desktop Environment and Window Manager

| Feature       | Entorno de Escritorio (Desktop Environment - DE)                                                                       | Gestor de Ventanas (Window Manager - WM)                                                                           |
| :------------ | :--------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------- |
| **Concepto**  | A complete ecosystem that includes the window manager, control panel, file explorer, menus, and built-in applications. | An individual software component that only positions, draws borders, and controls the size/state of windows.       |
| **Consumo**   | Higher resource usage (RAM/CPU) due to the number of services and daemons running in the background.                   | Extremely lightweight and minimal consumption (ideal for laptops or machines with limited resources).              |
| **Facilidad** | Offers an out-of-the-box visual experience, configurable through simple graphical menus (Windows/macOS style).         | Requires the user to manually choose, install, and configure panels, launchers, and individual keyboard shortcuts. |
| **Enfoque**   | Visual convenience, traditional guided workflows, and full integrated support.                                         | Maximum productivity and visual customization (usually keyboard-driven via tiling layouts).                        |

### Most Common Desktop Environments
1. **KDE Plasma**: The absolute leader on Arch Linux. Famous for its extreme customizability and low resource footprint in recent versions.
2. **GNOME**: The second most installed. Offers a modern, clean, and minimalist interface focused on gesture navigation and clean workflows.
3. **Xfce**: The king of lightweight among traditional environments. It is fast, consumes very little RAM, and is ideal for older hardware or minimalistas.
4. **Cinnamon**: Popularized by Linux Mint, it is beloved by users looking for a classic and familiar desktop layout similar to Windows.

### Most Common Window Managers
1. **Hyprland**: The dynamic Wayland compositor with the fastest recent growth. Famous for its fluid animations, rounded corners, and modern visual effects written natively.
2. **i3wm**: The most popular and well-documented tiling window manager on X11. Highly stable, easy to configure via a single text file, and perfect for beginners to this style.
3. **Sway**: Considered the direct replacement of i3 for modern Wayland-based systems. It reads the same configuration file as i3 but leverages the security and performance benefits of Wayland.
4. **bspwm**: Organizes windows as a complete binary tree. Notable for its modular Unix approach, delegating keyboard shortcuts to an external utility named sxhkd.
5. **Awesome WM**: A highly powerful and customizable manager that uses the Lua programming language. It allows mixing floating and tiling window modes with ease.
6. **Openbox**: Ideal for those who want the lightweight nature of a WM but prefer moving and resizing windows traditionally with the mouse. Extremely minimalist and lightweight. It serves as a base for other desktops, but when used independently, it offers a blank canvas to customize from scratch.