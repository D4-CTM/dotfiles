/*
 * river-bigbuf: raise River's per-client Wayland buffer from 4 KB to 1 MB.
 *
 * River 0.3.x never calls wl_display_set_default_max_buffer_size(), so
 * libwayland-server keeps the old 4 KB limit and disconnects any client
 * that falls briefly behind ("Data too big for buffer (4092 + 12 > 4096)"
 * in ~/.local/state/river.log). Ghostty hit this when switching tabs.
 * GNOME's compositor (Mutter 47) fixed the same problem with 1 MB.
 *
 * Loaded into River only, via LD_PRELOAD in /usr/local/bin/river-session:
 *   exec dbus-run-session env LD_PRELOAD=$HOME/.local/lib/river-bigbuf.so river
 * Build: sh ~/dotfiles/wm/river/build-bigbuf.sh
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>

#define MAX_BUFFER_SIZE (1024 * 1024)

struct wl_display;

/* Keep the preload out of every program River launches. */
__attribute__((constructor)) static void drop_preload(void)
{
    unsetenv("LD_PRELOAD");
}

struct wl_display *wl_display_create(void)
{
    struct wl_display *(*real_create)(void) =
        (struct wl_display *(*)(void))dlsym(RTLD_NEXT, "wl_display_create");
    if (!real_create)
        return NULL;

    struct wl_display *display = real_create();

    void (*set_max)(struct wl_display *, size_t) =
        (void (*)(struct wl_display *, size_t))dlsym(
            RTLD_DEFAULT, "wl_display_set_default_max_buffer_size");
    if (display && set_max) {
        set_max(display, MAX_BUFFER_SIZE);
        fprintf(stderr, "river-bigbuf: client buffer limit set to %d bytes\n",
                MAX_BUFFER_SIZE);
    } else {
        fprintf(stderr, "river-bigbuf: could not raise client buffer limit\n");
    }
    return display;
}
