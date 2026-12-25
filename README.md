# Piprlnd

A small desktop layer for the Raspberry Pi 400, built for one machine and
one person. It is published here for anyone who stumbles across it, but it
makes no promises and has no website, roadmap or support desk.

![The Piprlnd desktop](assets/desktop.png)

## What it is

Piprlnd sits on top of Raspberry Pi OS Lite (64 bit, Debian 13). It is not
an ISO and not a distribution. An install script adds a Hyprland desktop
from trixie-backports, a top bar and a bottom dock built with waybar, a
fuzzel menu, the foot terminal and Vivaldi as the only browser.

The whole look comes from the logo: white, plus a single raspberry red,
#D81E3A. Icons are monochrome red, the terminal is white with red text,
the logo shows up in Plymouth while booting and as an ASCII raspberry in
fastfetch.

The desktop also starts with no monitor attached, on a headless output.
That keeps noVNC on port 6080 and Raspberry Pi Connect available from the
first boot, which is how the machine is normally reached.

A few ideas were borrowed from tucniaK., another project of mine, and only
the ones that earn their place on a desk at work:

- a graphical Wi-Fi picker instead of a text interface. After connecting
  it checks for a captive portal and opens it in Vivaldi. Signing in stays
  manual, nothing is bypassed and no password is stored.
- screenshots, clipboard history, notifications and a night light toggle
- a clock that follows the system language
- Waydroid next to Vivaldi in the dock, Android in a landscape tablet
  layout at 1920x1080

![Picking a Wi-Fi network](assets/wifi.png)

## Download

The current build is always kept at the same address:

- https://files.kacmar.online/piprlnd/piprlnd-current.tar.gz
- https://files.kacmar.online/piprlnd/piprlnd-current.tar.gz.sha256

## Install

On a fresh Raspberry Pi OS Lite 64 bit system:

```sh
tar xzf piprlnd-current.tar.gz
cd piprlnd-*
sudo ./install.sh
sudo systemctl start piprlnd-desktop
```

The installer is idempotent, so running it again is safe. Configuration
changes can be pushed to a running machine without reinstalling:

```sh
./deploy.sh piprlnd@your-pi400-address
```

There is also a cloud-init template for an SD card in `sd/`. Put your own
password hash or SSH key in it before use. It ships with no default
password.

## Shortcuts

Super or Super+M opens the menu, Super+Enter a terminal, Super+B Vivaldi,
Super+E files, Super+V clipboard history, Super+Shift+S a screenshot of a
selected area, Print the whole screen, Super+1 to 4 switches workspaces.
The full list lives in the menu, under Shortcuts.

## Notes

- The Wi-Fi country defaults to SK. Change it, or Wi-Fi stays blocked by
  rfkill.
- fastfetch reports the system as Piprlnd through os-release, while the
  ID stays `debian` so apt and raspi-config keep working.
- labwc remains installed purely as a fallback in case Hyprland ever
  fails to start.

MIT licensed, see LICENSE.
