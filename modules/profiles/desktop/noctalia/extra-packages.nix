# Binaries Noctalia shells out to for its plugins. `programs.noctalia.extraPackages`
# wraps Noctalia with these on its PATH only (default.nix); they do not land in
# the user profile. Missing tools only break the feature that needs them.
{ pkgs }:
with pkgs;
[
  satty # screen-toolkit annotation window

  # alexander/screen-toolkit plugin. `jq` and `curl` come from the minimal
  # profile (`lib/packages/minimal.nix`), and `stat`, `pkill`, and `xdg-open`
  # from the system profile.
  ffmpeg # recording thumbnail, MP4 finalize, GIF conversion (ships ffprobe)
  gpu-screen-recorder # fullscreen recording backend (NVENC)
  hyprpicker # color picker
  imagemagick # `magick`: crops, palette, OCR preprocessing
  pulseaudio # `pactl`: default audio source for wl-screenrec/wf-recorder
  qrencode # QR image for shared links
  slurp # region recording geometry, annotate-window click waiter
  tesseract # OCR; the nixpkgs build already ships the language packs
  translate-shell # `trans`: OCR translation
  wf-recorder # recording fallback
  wl-screenrec # preferred region recording backend
  zbar # `zbarimg`: QR/barcode decoding
]
