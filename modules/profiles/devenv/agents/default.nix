# Agents feature folder — agent CLI packages (system half) plus the HM halves:
# the agent-review command (./agent-review.nix), global config links, nono
# profiles, pi/omp package state, the session push to mini (./session-push.nix),
# and the cross-host resume with its tv channel (./session-resume.nix). Global
# skills and MCP registration belong to ~/git/flake-agents via skillshare
# (./skillshare.nix); nono profile data lives in `dotfilesLib.nonoProfiles`.
{
  dotfilesLib,
  host,
  isDarwin ? false,
  lib,
  ...
}@args:
dotfilesLib.mkProfile {
  path = [ "devenv" ];
  hm = [
    ./agent-review.nix
    ./dsh.nix
    ./global-config.nix
    ./nono-agent.nix
    ./nono-profiles.nix
    ./pi-packages.nix
    ./skillshare.nix
    ./tuicr.nix
  ]
  ++ lib.optionals (!isDarwin) [
    ./session-push.nix
    ./session-resume.nix
  ]
  ++ lib.optionals (isDarwin && (host.agentsviewLocal or false)) [ ./agentsview.nix ];

  packages =
    pkgs:
    let
      agents = pkgs.llm-agents;
      nonoAgents = dotfilesLib.nonoProfiles { inherit pkgs host; };
    in
    nonoAgents.agentPackages
    ++ (with agents; [
      agentsview
      codex
      codex-acp
      dsh
      claude-agent-acp
      agent-browser
      terminal-browser
      nono
      tuicr
    ])
    ++ (with pkgs; [
      kagi-cli

      # nixpkgs
      ctx7
      context7-mcp
      # herdr-core (`hc`): runs terminals and agents headless and keeps them
      # alive.
      herdr-core
    ])
    # mcp-nixos pulls python3.lupa → luajit_2_0, which nixpkgs 26.05 marks
    # unsupported on aarch64-darwin. Drop it on Darwin until fixed upstream.
    ++ lib.optionals (!isDarwin) [ pkgs.mcp-nixos ];
} args
