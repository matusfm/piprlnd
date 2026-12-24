# Piprlnd

Osobný Frankenstein Linux pre Raspberry Pi 400. Nie je to distribúcia pre
všetkých a nemá vlastnú stránku. Kto to objaví, môže si to skúsiť.

*Personal Frankenstein Linux layer for the Raspberry Pi 400, built on
Raspberry Pi OS Lite arm64 (Debian 13). Slovak by default, one red colour.*

![Plocha Piprlnd](assets/desktop.png)

## Čo to je

Vrstva nad Raspberry Pi OS Lite arm64, nie vlastné ISO. Hyprland z
trixie-backports, waybar hore aj ako dock dole, fuzzel menu, foot terminál,
Vivaldi ako jediný prehliadač. Biela a jedna červená #D81E3A podľa loga,
červené monochromatické ikonky, logo v Plymouth pri boote a vo fastfetchi
ako ASCII malina. Plocha nabehne aj bez monitora (headless výstup), takže
noVNC na porte 6080 a Raspberry Pi Connect fungujú od prvého bootu.

Z tucniaK. si Piprlnd berie len to, čo sa hodí do práce: grafický výber
Wi-Fi namiesto textového nmtui (po pripojení sám skontroluje captive
portal a otvorí ho vo Vivaldi), snímky obrazovky, históriu schránky,
notifikácie, nočné svetlo a slovenské hodiny v lište.

![Grafický výber Wi-Fi](assets/wifi.png)

## Stiahnutie

Aktuálna verzia je vždy na R2:

- https://files.kacmar.online/piprlnd/piprlnd-current.tar.gz
- https://files.kacmar.online/piprlnd/piprlnd-current.tar.gz.sha256

## Inštalácia

Na čerstvom Raspberry Pi OS Lite 64 bit:

```sh
tar xzf piprlnd-current.tar.gz
cd piprlnd-*
sudo ./install.sh
sudo systemctl start piprlnd-desktop
```

install.sh je idempotentný, dá sa pustiť opakovane. Zmeny konfigurácie sa
nasadzujú cez deploy.sh bez preinštalovania:

```sh
./deploy.sh piprlnd@adresa-pi400
```

Šablóna cloud-init pre SD kartu je v sd/. Pred použitím si do nej daj
vlastné heslo alebo SSH kľúč, žiadne predvolené heslo tam nie je.

## Skratky

Super alebo Super+M menu, Super+Enter terminál, Super+B Vivaldi,
Super+E súbory, Super+V história schránky, Super+Shift+S snímka výrezu,
Print snímka celej plochy, Super+1 až 4 pracovné plochy. Celý zoznam je
v menu pod položkou Skratky.

## Poznámky

- Wi-Fi krajina je SK, inak je Wi-Fi blokovaná cez rfkill.
- fastfetch sa priznáva ako Piprlnd cez os-release, ID zostáva debian.
- Captive portal sa neobchádza. Skript ho len zistí a otvorí vo Vivaldi,
  prihlásenie je ručné.
- labwc zostáva len ako záchranná cesta, keby Hyprland nenabehol.

MIT licencia, pozri LICENSE.
