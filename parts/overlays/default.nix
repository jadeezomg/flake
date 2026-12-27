# Central overlay list. Add new overlays here and in their own file under ./.
# Each overlay is included per-system. Platform-only workarounds are grouped
# here so the overlay files stay plain patches.
#
# Workaround overlays take `expiry` and guard themselves with lib/expiry.nix, so
# they warn during evaluation once nixpkgs makes them redundant. The name bound
# here is what the warning points at — keep it matching the file name.
{
  inputs,
  system,
}:
let
  inherit (inputs.nixpkgs) lib;
  isLinux = lib.hasSuffix "-linux" system;
  isDarwin = lib.hasSuffix "-darwin" system;
  isX86_64Linux = system == "x86_64-linux";
  # Shared with modules as `dotfilesLib.expiry`; overlays name their own file.
  expiryFor = name: import ../../lib/expiry.nix { inherit lib; } "parts/overlays/${name}.nix";
in
[
  # Upstream's own build, not `overlays.shared-nixpkgs`. shared-nixpkgs rebuilds
  # every package against our nixpkgs, which changes each derivation hash and
  # misses cache.numtide.com for all of them (measured 2026-10-01: 0 of 10 hit).
  # Three of them are Rust compiles. Take the cached builds instead.
  (_final: _prev: { llm-agents = inputs.llm-agents.packages.${system}; })
  # Skillshare is not in nixpkgs. The upstream overlay builds it with our
  # nixpkgs (the pin follows nixpkgs).
  inputs.skillshare.overlays.default
  (import ./local-packages.nix { inherit lib system; })
  (import ./devenv-nix-components.nix {
    inherit lib;
    expiry = expiryFor "devenv-nix-components";
  })
  (import ./fastmcp-issuer-test.nix {
    inherit lib;
    expiry = expiryFor "fastmcp-issuer-test";
  })
  (import ./nix-du-rustc-test.nix {
    inherit lib;
    expiry = expiryFor "nix-du-rustc-test";
  })
  (import ./python-doc-tools-path.nix {
    inherit lib;
    expiry = expiryFor "python-doc-tools-path";
  })
  (import ./television-man-page.nix {
    inherit lib;
    expiry = expiryFor "television-man-page";
  })
  (import ./nix-update-flake-store-path.nix {
    inherit lib;
    expiry = expiryFor "nix-update-flake-store-path";
  })
]
++ lib.optionals isLinux [
  # Noctalia comes from its flake input so the package matches the pinned home
  # module; nixpkgs' copy lags at 5.7.0. The next overlay patches the controls.
  inputs.noctalia.overlays.default
  (import ./noctalia-control-radii.nix {
    inherit lib;
    expiry = expiryFor "noctalia-control-radii";
  })
  (import ./mission-center-nvtop-path.nix {
    inherit lib;
    expiry = expiryFor "mission-center-nvtop-path";
  })
  (import ./proton-vpn-metadata.nix {
    inherit lib;
    expiry = expiryFor "proton-vpn-metadata";
  })
  (import ./showtime-mpris-volume-deadlock.nix {
    inherit lib;
    expiry = expiryFor "showtime-mpris-volume-deadlock";
  })
  (import ./whisparr-code-search.nix {
    inherit lib;
    expiry = expiryFor "whisparr-code-search";
  })
]
++ lib.optionals isDarwin [
  (import ./slidev-cli-darwin-hmr-test.nix {
    inherit lib;
    expiry = expiryFor "slidev-cli-darwin-hmr-test";
  })
]
++ (
  if isX86_64Linux then
    [
      inputs.nix-cachyos-kernel.overlays.pinned
      # Upstream's own derivation (source build wrapped in steam-run-free).
      # Their flake only supports x86_64-linux, hence the gate.
      inputs.lightforge.overlays.default
    ]
  else
    [ ]
)
