# Birds-of-Paradise local theme for tuicr (docs/CONFIG.md#local-theme-file-format).
# tuicr has no Stylix target, so the colors come from the host palette variant
# (config.dotfiles.theme.palette). The syntax theme maps the same roles as the
# OMP theme (data/agents/omp/themes/birds-of-paradise.json).
{ lib, palette }:
let
  p = palette;

  name = "birds-of-paradise";

  # tuicr makes diff backgrounds by mixing the accent into the panel color at
  # 16-20% (catppuccin_theme in src/theme/mod.rs). Local themes take only flat
  # #RRGGBB values, so blend() repeats that mix from the palette hex values.
  hexDigits = {
    "0" = 0;
    "1" = 1;
    "2" = 2;
    "3" = 3;
    "4" = 4;
    "5" = 5;
    "6" = 6;
    "7" = 7;
    "8" = 8;
    "9" = 9;
    a = 10;
    b = 11;
    c = 12;
    d = 13;
    e = 14;
    f = 15;
  };
  hexChars = "0123456789abcdef";
  hexToInt =
    s:
    builtins.foldl' (acc: c: acc * 16 + hexDigits.${c}) 0 (
      lib.strings.stringToCharacters (lib.strings.toLower s)
    );
  byteToHex =
    n: lib.strings.substring (n / 16) 1 hexChars + lib.strings.substring (n - (n / 16) * 16) 1 hexChars;
  rgb =
    hex:
    let
      s = lib.strings.removePrefix "#" hex;
    in
    [
      (hexToInt (lib.strings.substring 0 2 s))
      (hexToInt (lib.strings.substring 2 2 s))
      (hexToInt (lib.strings.substring 4 2 s))
    ];
  blend =
    base: accent: percent:
    let
      b = rgb base;
      a = rgb accent;
      mix = i: ((builtins.elemAt b i) * (100 - percent) + (builtins.elemAt a i) * percent) / 100;
    in
    "#" + byteToHex (mix 0) + byteToHex (mix 1) + byteToHex (mix 2);
in
{
  inherit name;

  theme = {
    panel_bg = p.bg-primary;
    bg_highlight = p.bg-tertiary;
    fg_primary = p.text-primary;
    fg_secondary = p.text-tertiary;
    fg_dim = p.ansi-bright-black;

    diff_add = p.ansi-green;
    diff_add_bg = blend p.bg-primary p.ansi-green 20;
    diff_del = p.ansi-bright-red;
    diff_del_bg = blend p.bg-primary p.ansi-bright-red 20;
    diff_context = p.text-primary;
    diff_hunk_header = p.accent-blue;
    expanded_context_fg = p.ansi-bright-black;

    syntax_add_bg = blend p.bg-primary p.ansi-green 16;
    syntax_del_bg = blend p.bg-primary p.ansi-bright-red 16;
    syntax_theme = "${name}.tmTheme";

    file_added = p.ansi-green;
    file_modified = p.ansi-yellow;
    file_deleted = p.ansi-bright-red;
    file_renamed = p.ansi-magenta;

    reviewed = p.ansi-green;
    pending = p.ansi-yellow;

    comment_note = p.accent-blue;
    comment_suggestion = p.ansi-cyan;
    comment_issue = p.ansi-bright-red;
    comment_praise = p.ansi-green;

    border_focused = p.accent-blue;
    border_unfocused = p.sidebar-border;
    status_bar_bg = p.bg-secondary;
    cursor_color = p.accent-yellow;
    cursor_line_bg = p.bg-secondary;
    branch_name = p.accent-blue;
    help_indicator = p.ansi-bright-black;

    message_info_fg = p.bg-secondary;
    message_info_bg = p.ansi-bright-cyan;
    message_warning_fg = p.bg-secondary;
    message_warning_bg = p.ansi-yellow;
    message_error_fg = p.bg-secondary;
    message_error_bg = p.ansi-bright-red;
    update_badge_fg = p.bg-secondary;
    update_badge_bg = p.accent-yellow;

    mode_fg = p.bg-secondary;
    mode_bg = p.accent-blue;
  };

  syntaxTheme = ''
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">
    <dict>
      <key>name</key>
      <string>Birds of Paradise</string>
      <key>settings</key>
      <array>
        <dict>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.text-primary}</string>
            <key>background</key>
            <string>${p.bg-primary}</string>
            <key>caret</key>
            <string>${p.accent-yellow}</string>
            <key>selection</key>
            <string>${p.bg-tertiary}</string>
            <key>lineHighlight</key>
            <string>${p.bg-secondary}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Comment</string>
          <key>scope</key>
          <string>comment, punctuation.definition.comment, comment.line.documentation, comment.block.documentation</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.ansi-bright-black}</string>
            <key>fontStyle</key>
            <string>italic</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Keyword and storage</string>
          <key>scope</key>
          <string>keyword, keyword.control, storage, storage.modifier</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.ansi-magenta}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>String</string>
          <key>scope</key>
          <string>string, string.quoted, string.template, constant.character, punctuation.definition.string</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.ansi-green}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Constant and number</string>
          <key>scope</key>
          <string>constant, constant.numeric, constant.language, support.constant</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.ansi-yellow}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Function and method names</string>
          <key>scope</key>
          <string>entity.name.function, support.function, meta.function-call, variable.function, entity.name.function.call</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.accent-blue}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Types</string>
          <key>scope</key>
          <string>entity.name.type, support.type, storage.type, entity.name.class, support.class</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.ansi-bright-cyan}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Variables and parameters</string>
          <key>scope</key>
          <string>variable, variable.parameter, variable.other, support.variable</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.text-primary}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Tags</string>
          <key>scope</key>
          <string>entity.name.tag, meta.tag</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.accent-blue}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Attributes</string>
          <key>scope</key>
          <string>entity.other.attribute-name</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.ansi-cyan}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Operators</string>
          <key>scope</key>
          <string>keyword.operator, keyword.operator.delimiter</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.ansi-cyan}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Punctuation</string>
          <key>scope</key>
          <string>punctuation, meta.brace</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.text-tertiary}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Headings</string>
          <key>scope</key>
          <string>markup.heading, entity.name.section</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.accent-yellow}</string>
          </dict>
        </dict>
        <dict>
          <key>name</key>
          <string>Invalid</string>
          <key>scope</key>
          <string>invalid, invalid.illegal</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${p.bg-secondary}</string>
            <key>background</key>
            <string>${p.ansi-bright-red}</string>
          </dict>
        </dict>
      </array>
    </dict>
    </plist>
  '';
}
