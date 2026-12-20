/*
 * wow-send-key: send one physical (evdev) key press and release through the
 * Wayland virtual-keyboard protocol. Wine/Proton keys off evdev keycodes, so
 * wtype -k (which maps keysyms to synthetic keycodes) reaches WoW as Escape
 * instead of the requested key. Pass the evdev keycode directly, e.g. 4 = 3.
 */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <wayland-client.h>
#include <xkbcommon/xkbcommon.h>
#include "virtual-keyboard-unstable-v1-client-protocol.h"

static struct wl_seat *seat;
static struct zwp_virtual_keyboard_manager_v1 *manager;
static struct zwp_virtual_keyboard_v1 *vk;

static void global_cb(void *data, struct wl_registry *registry, uint32_t name,
                      const char *interface, uint32_t version) {
  (void)data;
  if (!seat && strcmp(interface, wl_seat_interface.name) == 0) {
    seat = wl_registry_bind(registry, name, &wl_seat_interface, version < 7 ? version : 7);
  } else if (!manager &&
             strcmp(interface, zwp_virtual_keyboard_manager_v1_interface.name) == 0) {
    manager = wl_registry_bind(registry, name,
                               &zwp_virtual_keyboard_manager_v1_interface, 1);
  }
}

static void global_remove_cb(void *data, struct wl_registry *registry,
                             uint32_t name) {
  (void)data;
  (void)registry;
  (void)name;
}

static const struct wl_registry_listener registry_listener = {
    .global = global_cb,
    .global_remove = global_remove_cb,
};

int main(int argc, char **argv) {
  if (argc != 2) {
    fprintf(stderr, "usage: %s <evdev-keycode>\n", argv[0]);
    return 2;
  }
  char *end = NULL;
  long ev = strtol(argv[1], &end, 10);
  if (!end || *end || ev <= 0 || ev > 255) {
    fprintf(stderr, "wow-send-key: invalid keycode: %s\n", argv[1]);
    return 2;
  }

  struct wl_display *display = wl_display_connect(NULL);
  if (!display) {
    perror("wow-send-key: wl_display_connect");
    return 1;
  }
  struct wl_registry *registry = wl_display_get_registry(display);
  wl_registry_add_listener(registry, &registry_listener, NULL);
  wl_display_roundtrip(display);
  if (!seat || !manager) {
    fprintf(stderr, "wow-send-key: missing wl_seat or virtual keyboard manager\n");
    return 1;
  }
  vk = zwp_virtual_keyboard_manager_v1_create_virtual_keyboard(manager, seat);

  struct xkb_context *ctx = xkb_context_new(XKB_CONTEXT_NO_FLAGS);
  struct xkb_keymap *keymap =
      ctx ? xkb_keymap_new_from_names(ctx, NULL, XKB_KEYMAP_COMPILE_NO_FLAGS) : NULL;
  if (!keymap) {
    fprintf(stderr, "wow-send-key: failed to compile keymap\n");
    return 1;
  }
  char *text = xkb_keymap_get_as_string(keymap, XKB_KEYMAP_FORMAT_TEXT_V1);
  if (!text) {
    fprintf(stderr, "wow-send-key: failed to serialize keymap\n");
    return 1;
  }
  size_t len = strlen(text);
  char tmpl[] = "/tmp/wow-send-key-XXXXXX";
  int fd = mkstemp(tmpl);
  if (fd < 0) {
    perror("wow-send-key: mkstemp");
    return 1;
  }
  unlink(tmpl);
  if (write(fd, text, len) != (ssize_t)len) {
    perror("wow-send-key: write keymap");
    return 1;
  }
  lseek(fd, 0, SEEK_SET);
  zwp_virtual_keyboard_v1_keymap(vk, WL_KEYBOARD_KEYMAP_FORMAT_XKB_V1, fd, len);
  wl_display_roundtrip(display);
  close(fd);
  free(text);
  xkb_keymap_unref(keymap);
  xkb_context_unref(ctx);

  zwp_virtual_keyboard_v1_key(vk, 0, (uint32_t)ev,
                              WL_KEYBOARD_KEY_STATE_PRESSED);
  wl_display_roundtrip(display);
  usleep(2000);
  zwp_virtual_keyboard_v1_key(vk, 0, (uint32_t)ev,
                              WL_KEYBOARD_KEY_STATE_RELEASED);
  wl_display_roundtrip(display);

  zwp_virtual_keyboard_v1_destroy(vk);
  zwp_virtual_keyboard_manager_v1_destroy(manager);
  wl_seat_destroy(seat);
  wl_registry_destroy(registry);
  wl_display_disconnect(display);
  return 0;
}
