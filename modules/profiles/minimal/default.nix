# minimal — system core + the user baseline HM halves (shells, ssh, sops
# plumbing, nix client settings). Always on, including the server.
{
  dotfilesLib,
  isDarwin,
  lib,
  ...
}@args:
dotfilesLib.mkProfile {
  path = [ "minimal" ];
  hm = [
    ./shells
    ./network
    ./git.nix
    ./nix-client.nix
    ./security.nix
    # Home Manager defaults xdg.enable to false on Darwin, which routes program
    # configs to ~/Library/Application Support. Several CLI tools (e.g. navi)
    # only read the XDG path, so enable it and keep config locations in sync
    # with the Linux hosts.
    (_: {
      xdg.enable = true;
    })
  ]
  ++ lib.optionals (!isDarwin) [ ./linux ];

  packages = dotfilesLib.minimalPackages;
} args
