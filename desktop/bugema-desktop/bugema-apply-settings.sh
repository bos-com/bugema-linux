#!/bin/bash
# Applies the Bugema Linux Xfce look once per user, at first Xfce login.
MARK="$HOME/.config/bugema-desktop-applied"
[ -f "$MARK" ] && exit 0
sleep 5   # let the Xfce desktop finish starting

WALL=/usr/share/backgrounds/bugema/bugema-wallpaper-1920x1080.png

# Theme, icons, window borders
xfconf-query -c xsettings -p /Net/ThemeName -n -t string -s "Greybird"
xfconf-query -c xsettings -p /Net/IconThemeName -n -t string -s "Papirus"
xfconf-query -c xfwm4 -p /general/theme -n -t string -s "Greybird"

# Wallpaper on every monitor/workspace Xfce knows about
for p in $(xfconf-query -c xfce4-desktop -l | grep last-image); do
  xfconf-query -c xfce4-desktop -p "$p" -s "$WALL"
done

# Default applications
mkdir -p "$HOME/.config/xfce4"
cat > "$HOME/.config/xfce4/helpers.rc" <<HELPERS
FileManager=Thunar
TerminalEmulator=xfce4-terminal
WebBrowser=firefox
HELPERS

touch "$MARK"
