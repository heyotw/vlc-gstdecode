# vlc-gstdecode

Hardware video decoding for VLC 3 on ARM boards that use V4L2 stateless decoders
(Rockchip rkvdec/Hantro, Allwinner Cedrus, etc.).

VLC 3 can't use these decoders, and Debian builds VLC with `--disable-gst-decode`, so
VLC falls back to software decoding. On a quad-core Cortex-A7 that maxes out the CPU on 1080p.

This is VLC 3.0.24's own GStreamer decoder module, built out of tree, with one change
(`hw-only.patch`): it takes priority over avcodec, but only for codecs a GStreamer
`v4l2sl*` decoder can handle. Everything else still goes to avcodec.

## Build

Debian 13 / Armbian:

    sudo apt install gcc make pkg-config libvlccore-dev libgstreamer-plugins-base1.0-dev
    make
    sudo make install

Check that it loaded: `vlc --list | grep gstdecode`. Remove it with `sudo make uninstall`.

To use it for every codec (software decoding through GStreamer), start VLC with `--gstdecode-all`.

## Results

RK3229, 1080p24 H.264 at 8 Mbit/s:

| | CPU (one core = 100%) |
|---|---|
| avcodec (software) | 344% |
| gstdecode, decode only | 7% |
| gstdecode, full screen | ~80% |

## License

LGPL-2.1-or-later, same as the VLC sources it comes from. See `COPYING`.
