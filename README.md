# vlc-gstdecode

An attempt at hardware video decoding for VLC 3 on ARM boards with V4L2 stateless decoders
(Rockchip rkvdec/Hantro, Allwinner Cedrus, etc.). **It doesn't work well. On an RK3229 it's
worse than VLC's software decoding.**

Debian builds VLC with `--disable-gst-decode`. This is VLC 3.0.24's own GStreamer decoder
module built out of tree, with one change (`hw-only.patch`): it takes priority over avcodec,
but only for codecs a GStreamer `v4l2sl*` decoder can handle.

## Why it doesn't work

- **Copying is too slow.** VLC 3 needs each frame copied into its own picture buffers, and
  the CPU reads the decoder's output buffers very slowly. On an RK3229, 1080p H.264:

  | | fps |
  |---|---|
  | `v4l2slh264dec ! fakevideosink` (no copy) | 123 |
  | `v4l2slh264dec ! fakesink` (decoder copies to system memory) | 13 |

  Video needs 24, so 1080p can't play smoothly through VLC. Your board may differ.

- **Black screen after a seek.** Starting playback mid-file (e.g. VLC resuming where you
  left off) leaves the picture black. The module only outputs a frame when it gets new
  input, and after a seek VLC holds back input until it gets a frame. The GStreamer buffer
  pool can also use up VLC's picture pool.

- **No allocation answer.** decodebin asks downstream how to allocate buffers before the
  module links it to its sink, so the decoder gets no reply and falls back to copying.

What does work is keeping frames in DMABuf all the way to the compositor, e.g.
`playbin3` with `waylandsink` or `gtkwaylandsink`. That's under 25% CPU for 1080p24 on the
same board, with no dropped frames. Use that rather than VLC on these boards.

## Build

Debian 13 / Armbian:

    sudo apt install gcc make pkg-config libvlccore-dev libgstreamer-plugins-base1.0-dev
    make
    sudo make install

Check that it loaded: `vlc --list | grep gstdecode`. Remove it with `sudo make uninstall`.
`--gstdecode-all` uses it for every codec.

## License

LGPL-2.1-or-later, same as the VLC sources it comes from. See `COPYING`.
