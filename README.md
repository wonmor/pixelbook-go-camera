# Pixelbook Go camera on Linux

Makes the built-in camera (Sony IMX208 behind an Intel IPU3) work on Linux.

The kernel already has drivers for this hardware. What was missing is support in
[libcamera](https://libcamera.org), which refused to use the sensor. This repo has two small
patches for libcamera 0.7.0 and a script that builds it into `/opt/libcamera-imx208`, next to
the version your system ships, and points PipeWire at it.

## Install

Needs libcamera 0.7.0 (tested on Ubuntu 26.04, kernel 7.0). Building takes several minutes.

    git clone https://github.com/wonmor/pixelbook-go-camera
    cd pixelbook-go-camera
    ./install.sh

Remove it with `./uninstall.sh`.

Apps that get their camera from PipeWire should find it on their own. For apps that only know plain
webcams (V4L2), start them through the bridge:

    /opt/libcamera-imx208/bin/with-camera ffplay /dev/video0

## What the patches do

1. **Make it work.** Adds the sensor's analogue gain model, so auto exposure works, plus its pixel size
   and "test pattern off" mode, without which streaming fails to start.
2. **Fix the colours.** Lets the IPU3 code read black level, colour matrix and gamma from a tuning file,
   and adds one for this sensor. Without it, shadows turn purple, highlights turn green and everything
   looks washed out. White balance stays automatic.

To adjust the look, edit `/opt/libcamera-imx208/share/libcamera/ipa/ipu3/imx208.yaml` and run
`systemctl --user restart pipewire wireplumber`.

## Status

- Tested on one Pixelbook Go with MrChromebox firmware: 1280x720 at about 60 fps, through libcamera,
  PipeWire and V4L2.
- Black level (64 at 10 bits) and gain were measured on that sensor. The colour strength and gamma were
  chosen by eye, not with a colour chart.
- Control delays are unmeasured, and there is no lens shading correction.
- If your system moves to another libcamera version, uninstall and check here for an updated patch.

## Other projects

Others got this camera working before this repo. They also cover older firmware, other distributions and
kernel changes:

- [ComradeSanta/pixelbookgo-archlinux-camera](https://github.com/ComradeSanta/pixelbookgo-archlinux-camera)
- [andrewagrahamhodges/pixelbook-go-imx208-camera](https://github.com/andrewagrahamhodges/pixelbook-go-imx208-camera)
- [mason-yb-zhang/pixelbook-go-2019-imx208-camera-fix](https://github.com/mason-yb-zhang/pixelbook-go-2019-imx208-camera-fix)
- [deepdream/atlas-imx208-camera](https://github.com/deepdream/atlas-imx208-camera)

## License

LGPL-2.1-or-later, the same as the libcamera code it changes.
