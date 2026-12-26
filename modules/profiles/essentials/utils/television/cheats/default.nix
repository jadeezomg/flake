{
  common = [
    ./aliases.nix
    ./data.nix
    ./db.nix
    ./dev-nix.nix
    ./dev-python.nix
    ./dev-rust.nix
    ./dev-shell.nix
    ./flake.nix
    ./git.nix
    ./http.nix
    ./llm.nix
    ./pdf.nix
    ./search.nix
    ./secrets.nix
    ./system.nix
  ];
  nixos = [ ./nixos.nix ];
  darwin = [ ./darwin.nix ];
}
