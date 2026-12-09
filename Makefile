# Out-of-tree build of the VLC 3.0.24 gstdecode module.
PKGS = vlc-plugin gstreamer-video-1.0 gstreamer-app-1.0
CFLAGS += "-DN_(x)=x" -O2 -fPIC -Wall -std=gnu11 -DMODULE_STRING=\"gstdecode\" -DMODULE_NAME=gstdecode $(shell pkg-config --cflags $(PKGS))
LDLIBS = $(shell pkg-config --libs $(PKGS))
SRC = gstdecode.c gstvlcpictureplaneallocator.c gstvlcvideopool.c gstvlcvideosink.c fourcc.c
PLUGINS = $(shell pkg-config --variable=pluginsdir vlc-plugin)

libgstdecode_plugin.so: $(SRC)
	$(CC) $(CFLAGS) -shared -o $@ $(SRC) $(LDLIBS)

install: libgstdecode_plugin.so
	install -m644 $< $(PLUGINS)/codec/
	$(PLUGINS)/../vlc-cache-gen $(PLUGINS)

uninstall:
	rm -f $(PLUGINS)/codec/libgstdecode_plugin.so
	$(PLUGINS)/../vlc-cache-gen $(PLUGINS)

clean:
	rm -f libgstdecode_plugin.so

.PHONY: install uninstall clean
