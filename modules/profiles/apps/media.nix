{ dotfilesLib, ... }@args:
dotfilesLib.mkProfile {
  path = [ "apps" ];
  # HM half: pear-desktop desktop entry and custom YouTube Music CSS.
  hm = [
    ./media/home.nix
    {
      xdg.desktopEntries."pear-desktop" = {
        name = "Pear Desktop";
        genericName = "YouTube Music Desktop";
        exec = "pear-desktop";
        icon = "pear-desktop";
        terminal = false;
        categories = [
          "AudioVideo"
          "Audio"
          "Music"
          "Player"
        ];
        comment = "YouTube Music Desktop Client";
      };
    }
  ];

  packages =
    pkgs: with pkgs; [
      pear-desktop # YouTube Music desktop client
      gradia # Screenshot annotation
      pinta # Lightweight raster editor
      readest # Modern, feature-rich ebook reader
    ];

  # Keep the bundled CEF browser plugin: the default build (2.3 GiB closure)
  # is in the binary cache, while `browserSupport = false` is not and would
  # force a local OBS build.
  extra.programs.obs-studio.enable = true;
} args
