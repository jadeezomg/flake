let
  inherit (import ../lib.nix) sharedNixOSHost sharedNixOSUser;
  lanAddress = "192.168.178.100";
in
sharedNixOSHost
// {
  hostname = "mini";
  user = sharedNixOSUser;

  # Gates the local LLM stack (`mini-nix/services/llm`): it turns on the shared llama.cpp
  # router `dotfiles.profiles.llm.serve` with mini's models (`local-chat` +
  # `local-embed` on :8000) and adds open-webui. All serving knobs live there.
  miniLlmHosting = true;

  # Beszel hub + agent (mini-nix/services/beszel.nix): server/service/container monitoring.
  miniMonitoring = true;

  # Atuin sync server (mini-nix/services/atuin.nix): shell history for every host, on
  # the postgres this box already runs. Clients point at atuin.jadee.fyi.
  miniAtuinSync = true;

  # Tempo + Grafana (mini-nix/services/tracing.nix): OpenTelemetry traces of Nix builds
  # from the NixOS hosts (modules/nixos/nix-tracing.nix), at grafana.jadee.fyi.
  miniTracing = true;

  # Nixflix media stack (mini-nix/services/media/): automation and playback on mini,
  # with library and download payloads mounted from Unraid.
  miniMediaHosting = true;

  # FC2 catalogue (mini-nix/services/fc2-catalog.nix): JavArchive discovery,
  # SQLite, and a Prowlarr release preview at fc2.jadee.fyi.
  miniFc2Catalog = true;

  # Immich photo/video library (mini-nix/services/immich.nix) + its off-host backup to
  # Unraid (mini-nix/services/immich-backup.nix). Migrated off the Unraid container;
  # brings this host's first postgresql + redis. Unlike the media stack, the
  # payload lives on mini's local NVMe and Unraid is the backup target —
  # see mini-nix docs/adr/0007-immich-library-on-mini.md.
  miniImmich = true;

  # Agent session archive (mini-nix/services/agent-sessions.nix): hosts push their agent
  # session files here, agentsview indexes them, restic backs them up to Unraid.
  # Plan: docs/agents/session-management-plan.md.
  miniAgentSessions = true;

  # Agents run on mini in herdr-core or tuios sessions. mini-nix/services/agent-host.nix caps
  # their memory. Mode `mini` in the same plan.
  miniAgentHost = true;

  # Rex login server (mini-nix/services/rex.nix): Rex clients reach terminal
  # and agent sessions on mini over the tailnet, as jadee.
  miniRex = true;

  # The push reaches mini by its tailnet name on this port, where OpenSSH answers.
  # Port 22 on the tailnet belongs to Tailscale SSH, which ignores the forced
  # rrsync command in authorized_keys. Read by both ends of the push.
  tailnetAddress = "mini.quokka-qilin.ts.net";
  agentPushPort = 2222;

  # mini pushes its own agent sessions through the same path as the other hosts.
  # Public half of ~/.ssh/agent_push_ed25519; it can write into
  # /srv/agent-sessions/mini only.
  agentPushKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDp5petiiXM4hcsQasFR3unnOEqd0TiS58WYraEgg7LH agent-push@mini";

  # Static LAN address on enp2s0f0np0 (see default.nix mini-lan NM profile).
  miniLanAddress = lanAddress;

  # Reach mini by address, not by name: it is headless and `mini <cmd>`
  # must work before any name resolution does. Feeds the `mini` ssh alias via
  # data/network/ssh-destinations.nix.
  sshAddress = lanAddress;

  # Also serve Caddy vhosts on the LAN IP (same *.jadee.fyi names; needs local DNS).
  miniCaddyLanEnable = true;

  # No guest accounts on a headless server.
  extraUsers = [ ];

  # 24 GiB RAM: keep local rebuild parallelism modest on a headless server.
  buildCores = 2;

  # Disabled until sbctl keys exist on the installed host. Flip to true in git
  # after `sudo sbctl create-keys`, then switch to let lanzaboote sign /boot.
  secureBoot = false;

  stateVersion = "26.05";
  # Note: dmsSettingsFile / niriOutputsFile intentionally omitted.
  # The desktop profile (disabled here) carries the desktop HM tree.
}
