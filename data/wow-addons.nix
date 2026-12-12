# instawow add-ons for the WoW Forever profile.
#
# Each entry is an instawow definition URI. Append
#   #version_eq=<version>
# to pin an exact release; use the version string from `instawow list`.
# Unpinned entries follow the latest release. Entries prefixed with
# "local:" name a manually installed add-on folder; instawow does not manage
# those, so check/apply skip them and prune keeps their folders.
#
# Add more with `just wow-addons add <url>`, or run `just wow-addons add`
# and paste URLs one per line (Ctrl-D to finish).
[
  # Spoken: the last releases before the 2026-11-30 AI voice replacement.
  "curse:1700375#version_eq=Spoken 3.13.2_9853982"
  "curse:1660202#version_eq=SpokenQuestsAudioGossip 2.7.3_9763871"
  "curse:1636532#version_eq=SpokenPlacesAudio 2.1.2_9602791"
  "curse:1660198#version_eq=SpokenQuestsAudioHorde 2.7.3_9763852"
  "curse:1660199#version_eq=SpokenQuestsAudioShared-2.7.3.zip_9763885"
  "curse:1701520#version_eq=SpokenReadablesAudio-2.4.2.zip_9763877"

  # Everything else tracks the latest release.
  "curse:1727417" # auxForever
  "curse:1818770" # Clout
  "curse:1752523" # Crafter's Journal
  "curse:1822686" # CraftPath
  "curse:989270" # Dialogue UI
  "curse:1709161" # Does It Die
  "curse:1477613" # EllesmereUI
  "curse:967419" # Examiner
  "curse:1744269" # Forever Simple Scrolling Combat Text
  "curse:1724767" # Forever Simple Settings
  "curse:1724751" # Forever Simple Visibility
  "curse:1728535" # Forever Simple World Map
  "curse:1710286" # Layer-Swap
  "curse:1736834" # LuaWorkbench
  "curse:1731901" # NeedRoll
  "curse:1833538" # Questweaver
  "curse:486246" # RestedXP Guide
  "curse:368054" # SpellCoda
  "curse:1735511" # TrinketMenu Forever Edition
  "github:questie/questie" # Questie
  "curse:questiedb" # QuestieDB (Questie dependency)
  "github:pjeli/terminal" # Terminal
  "github:galacticwandereraddon/waymark" # Waymark

  # Manual add-ons: instawow does not manage these; apply leaves them alone.
  "local:EUI_GCDSpark" # EUI Extras
  "local:ForeverCombatTextFonts" # Forever Combat Text fonts
  "local:SharedMedia_Iosevka" # SharedMedia: Iosevka
  "curse:1824630" # Profession Cooldowns
  "curse:574050" # Profession Master - Guild Craft & Personal Trade Skills
  "curse:1847436" # RestedUI
  "curse:7474" # WIM (WoW Instant Messenger) v3
  "curse:1853910" # Driver Guild Lottery
  "curse:1805735" # CheapWrits
]
