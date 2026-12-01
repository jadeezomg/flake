{
  description = "jadee | NixOS & Darwin Flake";

  inputs = {
    # --- nixpkgs channels ---
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Pin skhd from a fixed nixpkgs rev: macOS keys skhd's Accessibility grant to
    # its exact store path, so nixpkgs bumps silently break the Vicinae
    # Option+Space hotkey until re-granted. Freezing the rev means the path (and
    # grant) only move on a deliberate bump here. Darwin-only overlay lives in
    # parts/overlays/skhd-pinned-darwin.nix. Bump rev + re-grant Accessibility together.
    nixpkgs-skhd.url = "github:NixOS/nixpkgs/61b7c44c4073f0b827768aff0049561b5110ea5a";
    # Shared by inputs that otherwise evaluate nix-systems/default, which still
    # includes x86_64-darwin. nixpkgs 26.11 dropped Intel macOS support.
    systems = {
      url = "path:./lib/systems.nix";
      flake = false;
    };
    # --- core infrastructure ---
    flake-parts.url = "github:hercules-ci/flake-parts";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";

    # --- system modules ---
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Private: mini's service modules and their secrets. A module bundle with
    # no inputs; hosts/mini/default.nix imports nixosModules.default. The SSH
    # URL is required because the repo is private.
    mini-nix.url = "git+ssh://git@github.com/jadeezomg/mini-nix";

    # --- desktop / UI ---
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dank-greeter = {
      url = "github:AvengeMedia/dank-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dankcalendar = {
      url = "github:AvengeMedia/dankcalendar";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quickshell = {
      url = "git+https://git.outfoxxed.me/quickshell/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
    vicinae.url = "github:vicinaehq/vicinae";
    vicinae-extensions.url = "github:vicinaehq/extensions";
    # Declarative `services.flatpak.{remotes,packages}`; nixpkgs only ships the
    # daemon. Wired in modules/profiles/integrations.nix.
    nix-flatpak.url = "github:gmodena/nix-flatpak/v0.7.0";

    # --- gaming ---
    # Native WoW/Battle.net launcher. Upstream maintains the Nix packaging: a
    # source build plus a steam-run-free wrapper, because Proton needs a 32-bit
    # loader in the standard paths and NixOS has none. x86_64-linux only; the
    # overlay is system-gated in parts/overlays/default.nix.
    lightforge = {
      url = "github:LightforgeProject/lightforge";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- macOS / Homebrew ---
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    homebrew-nkzw-tap = {
      url = "github:nkzw-tech/homebrew-tap";
      flake = false;
    };
    homebrew-shrimply-tap = {
      url = "github:soirihiroka/homebrew-tap";
      flake = false;
    };

    # --- hardware ---
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    corecycler.url = "github:Daaboulex/linux-corecycler";

    # --- AI / agents ---
    llm-agents.url = "github:numtide/llm-agents.nix";
    hermes-agent.url = "github:NousResearch/hermes-agent";
    # Shrimply video editor. Its flake needs git submodules (bundled ffmpeg),
    # and pins its own nixpkgs for that recipe, so do not make nixpkgs follow
    # ours. The github: fetcher cannot do submodules; use git+https.
    shrimply = {
      url = "git+https://github.com/soirihiroka/shrimply?submodules=1";
      flake = true;
    };
    # Rex server (superlogical, in beta) for mini (mini-nix/services/rex.nix).
    # The preview channel: tagged previews, since there is no stable release yet.
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Zed's Delta (proprietary binary, Linux only). Follows our nixpkgs so its
    # glibc matches the host Mesa/LLVM in /run/opengl-driver.
    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      flake-parts,
      systems,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./parts/hosts.nix
        ./parts/shells.nix
        ./parts/packages.nix
        ./parts/checks.nix
      ];

      systems = import systems;
    };
}
