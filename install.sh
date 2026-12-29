#!/bin/bash
# Build libcamera with Sony IMX208 support into its own folder and point PipeWire at it.
# Ubuntu's own libcamera files are not touched. Undo with ./uninstall.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
tag=v0.7.0; prefix=/opt/libcamera-imx208
[ "$(id -u)" != 0 ] || { echo "Run as your normal user; it asks for sudo when needed." >&2; exit 1; }
have=$(dpkg-query -W -f='${Version}' libcamera0.7 2>/dev/null || true)
[[ $have == 0.7.0* ]] || { echo "Needs a system with libcamera 0.7.0 (found: ${have:-none})." >&2; exit 1; }
sudo apt-get install -y --no-install-recommends git g++ meson ninja-build pkg-config openssl \
  libyaml-dev libgnutls28-dev libudev-dev libevent-dev python3-yaml python3-ply python3-jinja2
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
git -c advice.detachedHead=false clone -q --depth 1 -b "$tag" https://git.libcamera.org/libcamera/libcamera.git "$work/src"
git -C "$work/src" apply "$here"/patches/*.patch
meson setup "$work/build" "$work/src" --prefix="$prefix" --libdir=lib --buildtype=release \
  -Dpipelines=ipu3 -Dipas=ipu3 -Dcam=enabled -Dv4l2=enabled -Dqcam=disabled -Dgstreamer=disabled \
  -Dpycamera=disabled -Dlc-compliance=disabled -Dtest=false -Ddocumentation=disabled -Dtracing=disabled -Dwerror=false
nice -n 15 ninja -j"${JOBS:-3}" -C "$work/build"
sudo meson install -C "$work/build" --no-rebuild
sudo install -m755 "$here/with-camera" "$prefix/bin/with-camera"
# WirePlumber finds the camera and PipeWire streams it, so both need the patched library
for unit in wireplumber pipewire; do
  drop=~/.config/systemd/user/$unit.service.d; mkdir -p "$drop"
  printf '[Service]\nEnvironment=LD_LIBRARY_PATH=%s/lib\n' "$prefix" > "$drop/libcamera-imx208.conf"
done
systemctl --user daemon-reload
systemctl --user restart pipewire wireplumber
echo "Installed to $prefix"
