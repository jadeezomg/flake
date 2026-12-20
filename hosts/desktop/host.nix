let
  inherit (import ../lib.nix) sharedNixOSHost sharedNixOSUser;
in
sharedNixOSHost
// {
  hostname = "desktop";
  user = sharedNixOSUser;
  buildCores = 24;
  dmsSettingsFile = "settings-desktop.json";
  niriOutputsFile = "outputs-desktop.kdl";
  gdmMonitorsFile = "monitors-desktop.xml";

  # Lightforge's WoW Forever client in the Steam Proton prefix, used by the
  # auxForever companion price timer.
  wowForeverDir = "${sharedNixOSHost.homeDirectory}/.local/share/Steam/steamapps/compatdata/3026738831/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_";

  # Public half of ~/.ssh/agent_push_ed25519, made by the first switch
  # (modules/profiles/devenv/agents/session-push.nix). mini lets it write into
  # /srv/agent-sessions/desktop only.
  agentPushKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICOMMFFHN8vxq/kEPy5lGoKBqjxWrYFCV0wIF1P217Et agent-push@desktop";
}
