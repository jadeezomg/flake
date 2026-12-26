{ pkgs, ... }:
let
  # Shared extension helper functions
  mkPluginUrl = id: "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";

  mkExtensionEntry =
    {
      id,
      pinned ? false,
      url ? null,
    }:
    let
      install_url = if url != null then url else mkPluginUrl id;
      base = {
        inherit install_url;
        installation_mode = "force_installed";
      };
    in
    if pinned then base // { default_area = "navbar"; } else base;

  mkExtensionSettings = builtins.mapAttrs (
    _: entry: if builtins.isAttrs entry then entry else mkExtensionEntry { id = entry; }
  );
in
{
  inherit mkPluginUrl mkExtensionEntry mkExtensionSettings;

  # Common extensions (shared across all profiles)
  commonExtensions = {
    "uBlock0@raymondhill.net" = "ublock-origin";
    "gdpr@cavi.au.dk" = "consent-o-matic";
    "addon@darkreader.org" = "darkreader";
    "{91aa3897-2634-4a8a-9092-279db23a7689}" = "zen-internet";
    "{74145f27-f039-47ce-a470-a662b129930a}" = "clearurls";
    # Blocked, not dropped: Zen keeps a dropped extension installed. Brave Search
    # 2.1.0 replaces the new tab page, so Ctrl+T no longer opens the URL bar.
    "brave-search-extension@brave.com" = {
      installation_mode = "blocked";
    };
    # https://addons.mozilla.org/firefox/addon/kagi-search-for-firefox/
    "search@kagi.com" = "kagi-search-for-firefox";
    "{135c3428-66bc-4b5b-9503-282dc00802e7}" = "toxcancel";
    # Userscript manager for the stash2whisparr script (see ./userscripts).
    "{aecec67f-0d10-4fa7-b7c7-609a2db280cf}" = "violentmonkey";
  }
  // pkgs.lib.optionalAttrs (!pkgs.stdenv.hostPlatform.isDarwin) {
    "firefox@vicinae.com" = "vicinae";
  };
}
