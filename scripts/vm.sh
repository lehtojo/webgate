#!/bin/sh
set -eu

script_directory="$(cd "$(dirname "$0")" && pwd)"
project_directory="$(cd "$script_directory/.." && pwd)"
system_image="${project_directory}/out/system.img"

if [ ! -f "$system_image" ]; then
  echo "ERROR: Failed to find the system image at '$system_image'" >&2
  exit 1
fi

# Copy the firmware files, because the virtual machine requires write access to the variables
firmware_directory=$(mktemp -d)
cleanup() {
  rm -rf ${firmware_directory}
}
cp /usr/share/edk2-ovmf/x64/OVMF_CODE.4m.fd "$firmware_directory"
cp /usr/share/edk2-ovmf/x64/OVMF_VARS.4m.fd "$firmware_directory"
trap cleanup EXIT SIGHUP SIGINT SIGTERM

qemu-system-x86_64 \
  -enable-kvm \
  -m 4G \
  -smp 4 \
  -object memory-backend-memfd,id=mem1,size=4G,share=on \
  -machine q35,accel=kvm,memory-backend=mem1 \
  -vga none \
  -drive if=pflash,format=raw,readonly=on,file="$firmware_directory"/OVMF_CODE.4m.fd \
  -drive if=pflash,format=raw,file="$firmware_directory"/OVMF_VARS.4m.fd \
  -drive file="$system_image",format=raw,if=virtio,readonly=on \
  -device virtio-vga-gl,xres=1920,yres=1080,hostmem=256M,blob=on,venus=on \
  -display gtk,gl=on \
  -netdev user,id=vmnic0,hostfwd=tcp::2222-:22 \
  -device virtio-net-pci,netdev=vmnic0 \
  -serial stdio
