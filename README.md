# Pixelbook Go camera on Linux

Makes the built-in camera (Sony IMX208 behind an Intel IPU3) work on Linux.

The kernel already has drivers for this hardware. What was missing is support in
[libcamera](https://libcamera.org), which refused to use the sensor. This repo has a small
patch for libcamera 0.7.0 and a script that builds it into `/opt/libcamera-imx208`, next to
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

## What the patch does

- Adds the sensor's analogue gain model, so auto exposure works.
- Adds the sensor's pixel size and "test pattern off" mode, without which streaming fails to start.

## Status

- Tested on one Pixelbook Go: 1280x720 at about 60 fps, through libcamera, PipeWire and V4L2.
- The gain model is inferred from the kernel driver's range (codes 0 to 224) and other Sony sensors,
  not from a datasheet.
- There is no colour tuning, and black level and control delays are unmeasured, so expect plain colours.
- If your system moves to another libcamera version, uninstall and check here for an updated patch.

## License

LGPL-2.1-or-later, the same as the libcamera code it changes.
