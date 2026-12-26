{
  dotfilesLib,
  ...
}:
let
  aliases = (import ./data/aliases.nix).commonAliases;
  paths = dotfilesLib.shellPaths.commonPaths;
in
{
  programs.bash = {
    enable = true;
    shellAliases = aliases;

    initExtra = ''
      zz() { cd ${paths.home}; }
      zc() { cd ${paths.config}; }
      zd() { cd ${paths.downloads}; }
      p() {
        pi -p "$*"
      }
    '';
  };
}
