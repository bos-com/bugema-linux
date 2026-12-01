#!/bin/bash
# Installs the Bugema Linux Xfce desktop prototype on Ubuntu.
# Usage (from the repo root): sudo ./desktop/install.sh
set -e
if [ "$EUID" -ne 0 ]; then echo "Run with sudo: sudo ./desktop/install.sh"; exit 1; fi
HERE="$(cd "$(dirname "$0")" && pwd)"

echo "==> Installing packages"
apt-get update
apt-get install -y xfce4 xfce4-goodies lightdm greybird-gtk-theme papirus-icon-theme \
  firefox libreoffice thunar xfce4-terminal mousepad evince zenity git

echo "==> Installing Bugema branding and scripts"
install -d /usr/share/backgrounds/bugema
install -m 644 "$HERE/bugema-wallpapers/bugema-wallpaper-1920x1080.png" /usr/share/backgrounds/bugema/
install -m 755 "$HERE/bugema-welcome/bugema-welcome.sh" /usr/local/bin/bugema-welcome
install -m 755 "$HERE/bugema-desktop/bugema-apply-settings.sh" /usr/local/bin/bugema-apply-settings
install -d /usr/share/doc/bugema-welcome
install -m 644 "$HERE/bugema-welcome/WELCOME.md" /usr/share/doc/bugema-welcome/WELCOME.md

echo "==> Enabling autostart for all users"
install -m 644 "$HERE"/bugema-desktop/autostart/*.desktop /etc/xdg/autostart/

echo "Done. Log out and choose 'Xfce Session' at the login screen."
