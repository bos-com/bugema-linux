# Reproducing the Bugema Linux Xfce Desktop

This guide rebuilds the Bugema Linux desktop prototype on a clean Ubuntu 26.04 LTS machine.

## What you get

- Xfce desktop with the LightDM login screen
- Bugema wallpaper and branding
- Greybird theme and Papirus icons
- Default applications: Firefox, Thunar, LibreOffice, Mousepad, Evince, Xfce Terminal
- A welcome message shown at login, and a Welcome Guide

## Requirements

- A clean Ubuntu 26.04 LTS installation (a virtual machine is recommended for testing)
- A user account with sudo rights
- Internet access

## Steps

1. Install git:

        sudo apt update && sudo apt install -y git

2. Get the project files:

        git clone https://github.com/bos-com/bugema-linux.git
        cd bugema-linux

   To test work that is not yet merged, clone the contributor branch instead:

        git clone -b feature/issue-45-xfce-desktop-branding https://github.com/talemwasharon/bugema-linux.git
        cd bugema-linux

3. Run the installer:

        sudo ./desktop/install.sh

   If LightDM asks which display manager to use, choose lightdm.

4. Restart the computer:

        sudo reboot

5. On the login screen, open the session menu and choose Xfce Session, then log in.

6. The first login applies the Bugema theme, icons, wallpaper and default applications, then shows the welcome message. Wait about 10 seconds for the settings to apply.

## Verify

- The desktop background shows the Bugema wallpaper.
- The welcome message appears at login.
- Settings > Appearance shows the Greybird style and Papirus icons.
- Settings > Default Applications lists Firefox, Thunar and Xfce Terminal.

## Re-applying the settings

The settings run once per user. To apply them again:

    rm ~/.config/bugema-desktop-applied

Then log out and log in again.

## Rebuilding the wallpaper

The wallpaper is generated from the university logo with ImageMagick:

    sudo apt install -y imagemagick fonts-dejavu-core
    ./desktop/scripts/make-wallpaper.sh

## Uninstalling the Bugema files

    sudo rm -f /usr/local/bin/bugema-welcome /usr/local/bin/bugema-apply-settings
    sudo rm -f /etc/xdg/autostart/bugema-welcome.desktop /etc/xdg/autostart/bugema-apply-settings.desktop
    sudo rm -rf /usr/share/backgrounds/bugema /usr/share/doc/bugema-welcome
    rm -f ~/.config/bugema-desktop-applied

## Troubleshooting

- **Xfce Session is not in the session menu:** restart the computer after installing so LightDM takes over from GDM.
- **Theme or wallpaper not applied:** remove the marker file (see Re-applying) and log in again.
- **No welcome message:** run bugema-welcome in a terminal to check zenity is installed.
- **Black screen after login:** press Ctrl+Alt+F3, log in, and read ~/.xsession-errors.
