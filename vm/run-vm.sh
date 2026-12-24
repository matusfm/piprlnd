#!/bin/sh
# Piprlnd VM na macmini, arm64 natívne cez HVF, 4 GB RAM ako pi400.
# VNC len na tailnet adrese macmini, SSH len localhost macmini port 2226.
set -eu
DIR="$HOME/piprlnd-vm"
QEMU=/opt/homebrew/bin/qemu-system-aarch64
TAILNET_IP="$(/Applications/Tailscale.app/Contents/MacOS/Tailscale ip -4 2>/dev/null | head -1)"
mkdir -p "$DIR"
exec "$QEMU" \
  -machine virt,accel=hvf,highmem=on \
  -cpu host -smp 4 -m 4096 \
  -bios /opt/homebrew/share/qemu/edk2-aarch64-code.fd \
  -drive file="$DIR/piprlnd.qcow2",format=qcow2,if=virtio \
  -drive file="$DIR/seed.iso",format=raw,if=virtio,readonly=on \
  -device virtio-gpu-pci \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -netdev user,id=net0,hostfwd=tcp:127.0.0.1:2226-:22 \
  -device virtio-net-pci,netdev=net0 \
  -vnc "${TAILNET_IP:-127.0.0.1}:1" \
  -monitor unix:"$DIR/monitor.sock",server,nowait \
  -name piprlnd-vm
