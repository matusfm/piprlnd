#!/bin/sh
# Piprlnd vrstva nad Raspberry Pi OS Lite arm64 alebo Debian 13 arm64.
# Idempotentne, da sa pustit opakovane. Spustat ako root alebo cez sudo.
set -eu
export DEBIAN_FRONTEND=noninteractive

if [ "$(id -u)" -ne 0 ]; then
  echo "Spusti ako root alebo cez sudo." >&2
  exit 1
fi

ARCH="$(dpkg --print-architecture)"
if [ "$ARCH" != "arm64" ]; then
  echo "Piprlnd je len pre arm64, toto je $ARCH." >&2
  exit 1
fi

# NetworkManager chce systemovu skupinu netdev. Cloud-init ju niekedy
# vytvori ako obycajnu, potom postinst padne. Oprav vopred.
if getent group netdev >/dev/null 2>&1; then
  GID="$(getent group netdev | cut -d: -f3)"
  if [ "$GID" -ge 1000 ]; then
    for N in $(seq 900 999); do
      if ! getent group "$N" >/dev/null 2>&1; then
        groupmod -g "$N" netdev
        break
      fi
    done
  fi
fi

# Nastroje na pridanie repozitarov, v Lite obraze nemusia byt.
apt-get update
apt-get install -y --no-install-recommends curl ca-certificates gnupg

# Backports kvoli Hyprlandu, v trixie stabilnom nie je.
if [ ! -f /etc/apt/sources.list.d/trixie-backports.sources ]; then
  cat > /etc/apt/sources.list.d/trixie-backports.sources <<'EOF'
Types: deb
URIs: http://deb.debian.org/debian
Suites: trixie-backports
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
fi

# Vivaldi oficialny repozitar, arm64 baliky tam su.
if [ ! -f /etc/apt/sources.list.d/vivaldi.sources ]; then
  install -d -m 0755 /etc/apt/keyrings
  if [ ! -f /etc/apt/keyrings/vivaldi.gpg ]; then
    curl -fsSL https://repo.vivaldi.com/archive/linux_signing_key.pub \
      | gpg --dearmor -o /etc/apt/keyrings/vivaldi.gpg
  fi
  cat > /etc/apt/sources.list.d/vivaldi.sources <<'EOF'
Types: deb
URIs: https://repo.vivaldi.com/archive/deb/
Suites: stable
Components: main
Architectures: arm64
Signed-By: /etc/apt/keyrings/vivaldi.gpg
EOF
fi

apt-get update

# Zaklad plochy. Hyprland je predvoleny, labwc je zachranna cesta.
# fastfetch ukazuje malinu z loga, chafa ju renderuje do ASCII.
apt-get install -y --no-install-recommends \
  labwc waybar foot fuzzel swaybg pcmanfm mousepad fonts-font-awesome plymouth plymouth-themes librsvg2-common \
  network-manager wpasupplicant curl ca-certificates gnupg \
  fonts-noto-core fonts-liberation \
  pipewire wireplumber xdg-desktop-portal xdg-desktop-portal-wlr \
  grim slurp wl-clipboard brightnessctl wayvnc novnc websockify seatd wlr-randr \
  openssh-server sudo locales fastfetch chafa \
  zenity cliphist wlsunset libnotify-bin mako-notifier pavucontrol

apt-get install -y --no-install-recommends -t trixie-backports hyprland xwayland || \
  echo "Hyprland z backports sa nepodaril, labwc zostava." >&2

# Waydroid: Android as a landscape tablet, dock icon next to Vivaldi.
# The Pi 400 needs psi=1 in cmdline or the session will not start. After
# first adding it a reboot is needed, install.sh does not reboot itself.
apt-get install -y --no-install-recommends -t trixie-backports waydroid || \
  echo "Waydroid from backports failed." >&2
if [ -f /boot/firmware/cmdline.txt ]; then
  if ! grep -qw 'psi=1' /boot/firmware/cmdline.txt; then
    cp -a /boot/firmware/cmdline.txt /boot/firmware/cmdline.txt.bak-waydroid
    sed -i 's/$/ psi=1/' /boot/firmware/cmdline.txt
    echo "Added psi=1 to cmdline.txt, reboot after install."
  fi
fi
# Initialize with GAPPS only once, the images are over a gigabyte.
if command -v waydroid >/dev/null 2>&1 && [ ! -d /var/lib/waydroid/images ]; then
  waydroid init -s GAPPS || echo "Waydroid init failed, try manually: sudo waydroid init -s GAPPS" >&2
fi
if [ -d /var/lib/waydroid ]; then
  # Landscape tablet mode: 1920x1080 at density 240, smallest width
  # works out to 720 dp, so Android uses the tablet layout.
  if [ -f /var/lib/waydroid/waydroid.cfg ]; then
    sed -i '/^persist\.waydroid\.width/d; /^persist\.waydroid\.height/d' /var/lib/waydroid/waydroid.cfg
    if grep -q '^\[properties\]' /var/lib/waydroid/waydroid.cfg; then
      sed -i '/^\[properties\]/a persist.waydroid.width = 1920\npersist.waydroid.height = 1080' /var/lib/waydroid/waydroid.cfg
    else
      printf '\n[properties]\npersist.waydroid.width = 1920\npersist.waydroid.height = 1080\n' >> /var/lib/waydroid/waydroid.cfg
    fi
  fi
  touch /var/lib/waydroid/waydroid_base.prop
  sed -i '/^ro\.sf\.lcd_density=/d; /^persist\.waydroid\.width=/d; /^persist\.waydroid\.height=/d' /var/lib/waydroid/waydroid_base.prop
  printf 'ro.sf.lcd_density=240\npersist.waydroid.width=1920\npersist.waydroid.height=1080\n' >> /var/lib/waydroid/waydroid_base.prop
  systemctl enable waydroid-container 2>/dev/null || true
  # The container mounts the user Pulse socket and will not start without it.
  systemctl --global enable pipewire-pulse 2>/dev/null || true
fi

# Vivaldi hlavny prehliadac.
apt-get install -y vivaldi-stable

# Vo VM cloudove jadro nema graficky ovladac. Na pi400 je jadro od
# Raspberry Pi a toto sa preskoci podla /boot/firmware/config.txt.
if [ ! -f /boot/firmware/config.txt ]; then
  apt-get install -y --no-install-recommends linux-image-arm64 seatd
  systemctl enable seatd 2>/dev/null || true
fi

# Raspberry Pi Connect len na skutocnom pi400, plny balik pre plochu aj
# terminal. Lite verzia zo zakladu dava len terminal. Prihlasenie zariadenia
# robi Matus cez rpi-connect signin, odkaz sa mu posiela do chatu.
if [ -f /boot/firmware/config.txt ]; then
  apt-get install -y rpi-connect || echo "rpi-connect sa nepodaril." >&2
fi

# Ladybird sa neriesi, rozhodnutie Matusa. Vivaldi je jediny prehliadac.

# Pouzivatel piprlnd, ak este nie je.
if ! id piprlnd >/dev/null 2>&1; then
  useradd -m -s /bin/bash -G sudo,video,render,audio,input,netdev piprlnd || \
  useradd -m -s /bin/bash piprlnd
fi
usermod -aG video,render,audio,input,netdev piprlnd 2>/dev/null || true
# Connect bezi ako user sluzba, bez monitora potrebuje linger.
loginctl enable-linger piprlnd 2>/dev/null || true
# Systemovy wayvnc z Raspberry Pi OS drzi port 5900, nas bezi v ploche.
systemctl disable --now wayvnc.service wayvnc-control.service 2>/dev/null || true

# Slovenčina a casove pasmo.
if command -v localectl >/dev/null 2>&1; then
  localectl set-locale LANG=sk_SK.UTF-8 || true
  localectl set-timezone Europe/Bratislava || true
fi
sed -i 's/^# sk_SK.UTF-8/sk_SK.UTF-8/' /etc/locale.gen 2>/dev/null || true
locale-gen sk_SK.UTF-8 2>/dev/null || true

systemctl enable NetworkManager ssh seatd piprlnd-novnc 2>/dev/null || true

# Wi-Fi je bez krajiny blokovana cez rfkill. Piprlnd je slovenske.
if command -v raspi-config >/dev/null 2>&1; then
  raspi-config nonint do_wifi_country SK || true
fi
rfkill unblock wifi 2>/dev/null || true
nmcli radio wifi on 2>/dev/null || true

# Vo fastfetchi sa priznavame ako Piprlnd. ID zostava debian, aby
# apt, raspi-config a Connect dalej vedeli, na com bezia.
if [ -f /usr/lib/os-release ]; then
  cp /usr/lib/os-release /etc/os-release.piprlnd-tmp
  sed -i 's|^PRETTY_NAME=.*|PRETTY_NAME="Piprlnd (Debian GNU/Linux 13 trixie)"|' /etc/os-release.piprlnd-tmp
  sed -i 's|^NAME=.*|NAME="Piprlnd"|' /etc/os-release.piprlnd-tmp
  grep -q '^ID_LIKE=' /etc/os-release.piprlnd-tmp || printf 'ID_LIKE=debian\n' >> /etc/os-release.piprlnd-tmp
  rm -f /etc/os-release
  mv /etc/os-release.piprlnd-tmp /etc/os-release
  chmod 0644 /etc/os-release
fi

# Overlay z repozitara, ak sa install.sh spusta z neho.
SRC="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
if [ -d "$SRC/overlay" ]; then
  install -d /usr/share/piprlnd /usr/share/plymouth/themes/piprlnd
  [ -f "$SRC/wallpaper.png" ] && install -m 0644 "$SRC/wallpaper.png" /usr/share/piprlnd/wallpaper.png
  cp -r "$SRC/overlay/usr/share/piprlnd/." /usr/share/piprlnd/ 2>/dev/null || true
  cp -r "$SRC/overlay/usr/share/plymouth/themes/piprlnd/." /usr/share/plymouth/themes/piprlnd/ 2>/dev/null || true
  chmod -R a+rX /usr/share/piprlnd /usr/share/plymouth/themes/piprlnd
  mkdir -p /home/piprlnd/.local
  cp -r "$SRC/overlay/home/piprlnd/.local/." /home/piprlnd/.local/ 2>/dev/null || true
  chown -R piprlnd:piprlnd /home/piprlnd/.local
  # Logo pred prihlasenim: Plymouth v strede na bielej, ako pri tucniaK.
  if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme -R piprlnd || true
  fi
  # Logo v boot menu: GRUB tema, vo VM aj na x86. Na pi400 GRUB nie je,
  # tam boot menu nahradza firmware, Plymouth zostava rovnaky.
  if [ -f /etc/default/grub ] && command -v update-grub >/dev/null 2>&1; then
    sed -i '/^GRUB_THEME=/d; /^GRUB_TIMEOUT=/d; /^GRUB_TIMEOUT_STYLE=/d' /etc/default/grub
    # GRUB_DEFAULT nemenime, vo VM je predvolene arm64 jadro s grafikou, cloud jadro ju nema.
    printf 'GRUB_THEME="/usr/share/piprlnd/grub/theme.txt"\nGRUB_TIMEOUT=5\nGRUB_TIMEOUT_STYLE=menu\n' >> /etc/default/grub
    if ! grep -q 'splash' /etc/default/grub; then
      sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="\(.*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 quiet splash plymouth.ignore-serial-consoles"/' /etc/default/grub
    fi
    # Cloud obraz ma timeout 0 v grub.d, ten by menu skryl.
    if [ -f /etc/default/grub.d/15_timeout.cfg ]; then
      sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=5/' /etc/default/grub.d/15_timeout.cfg
    fi
    update-grub || true
  fi
  # pi400: duhova obrazovka firmveru prec, nech hned nabieha Plymouth s logom.
  if [ -f /boot/firmware/config.txt ] && ! grep -q '^disable_splash=1' /boot/firmware/config.txt; then
    printf '\ndisable_splash=1\n' >> /boot/firmware/config.txt
  fi
  install -m 0755 "$SRC"/overlay/usr/local/bin/piprlnd-* /usr/local/bin/
  install -m 0644 "$SRC/overlay/etc/systemd/system/piprlnd-desktop.service" "$SRC/overlay/etc/systemd/system/piprlnd-novnc.service" /etc/systemd/system/
  mkdir -p /home/piprlnd/.config
  cp -r "$SRC/overlay/home/piprlnd/.config/." /home/piprlnd/.config/
  chown -R piprlnd:piprlnd /home/piprlnd/.config
  # Fastfetch raz pri kazdom novom interaktivnom terminali. Snippet je
  # v .config, do .bashrc patri len jeden riadok, idempotentne.
  touch /home/piprlnd/.bashrc
  if ! grep -qxF '[ -f "$HOME/.config/piprlnd/fastfetch.bash" ] && . "$HOME/.config/piprlnd/fastfetch.bash"' /home/piprlnd/.bashrc; then
    printf '\n# Piprlnd: fastfetch pri otvoreni terminalu.\n[ -f "$HOME/.config/piprlnd/fastfetch.bash" ] && . "$HOME/.config/piprlnd/fastfetch.bash"\n' >> /home/piprlnd/.bashrc
  fi
  chown piprlnd:piprlnd /home/piprlnd/.bashrc
  systemctl daemon-reload
  systemctl enable piprlnd-desktop piprlnd-novnc 2>/dev/null || true
fi

echo "Piprlnd vrstva nainstalovana. Plocha: systemctl start piprlnd-desktop"
