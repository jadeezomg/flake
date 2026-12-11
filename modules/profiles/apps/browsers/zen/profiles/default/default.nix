# NixOS default profile: composed from shared settings/search/extensions and spaces/pins.
# Regenerate spaces.nix / pins.nix from the live session: `just zen-sync` (or `zen-sync`).
# pins.nix must merge last: it re-emits `spaces` with each space's pins nested
# under it, built from the metadata in spaces.nix.
#
# `privatePins` come from the private mini-nix repo, keyed by space name. They
# join their space here, and zen-sync leaves their ids out of pins.nix.
#
# The zen-browser module derives every id from the attribute path, so pins and
# folders carry no ids. The private JSON is hand-written and may still name the
# live ids it had in the flat format: drop them here, and nest its folders into
# the public tree instead of replacing them.
{
  extensions,
  privatePins ? { },
  sharedSearch,
  sharedSettings,
  ...
}:
let
  spaces = import ./spaces.nix { };
  publicPins = import ./pins.nix { };

  stripLiveIds =
    pin:
    builtins.removeAttrs pin [
      "id"
      "folderParentId"
    ]
    // (if pin ? pins then { pins = builtins.mapAttrs (_: stripLiveIds) pin.pins; } else { });

  mergePins =
    base: extra:
    base
    // builtins.mapAttrs (
      name: pin:
      if base ? ${name} && ((base.${name}.pins or { }) != { } || (pin.pins or { }) != { }) then
        base.${name}
        // builtins.removeAttrs pin [
          "id"
          "folderParentId"
        ]
        // {
          pins = mergePins (base.${name}.pins or { }) (pin.pins or { });
        }
      else
        stripLiveIds pin
    ) extra;

  pinsModule = publicPins // {
    spaces = builtins.mapAttrs (
      name: space: space // { pins = mergePins (space.pins or { }) (privatePins.${name} or { }); }
    ) publicPins.spaces;
  };
in
{
  settings = sharedSettings // {
    "zen.workspaces.natural-scroll" = false;
    "zen.widget.linux.transparency" = true;
    "widget.dmabuf.force-enabled" = true;
  };

  search = sharedSearch;

  profileExtensions = {
    "78272b6fa58f4a1abaac99321d503a20@proton.me" = extensions.mkExtensionEntry {
      id = "proton-pass";
      pinned = true;
    };
    "amptra@keepa.com" = extensions.mkExtensionEntry {
      id = "keepa";
      pinned = false;
    };
    "jid1-OY8Xu5BsKZQa6A@jetpack" = extensions.mkExtensionEntry {
      id = "jdownloader";
      url = "https://extensions.jdownloader.org/firefox.xpi";
      pinned = false;
    };
  };

  containersForce = true;
  containers = {
    Shopping = {
      color = "yellow";
      icon = "dollar";
      id = 1;
    };
    Private = {
      color = "purple";
      icon = "fence";
      id = 2;
    };
  };
}
// spaces
// pinsModule
