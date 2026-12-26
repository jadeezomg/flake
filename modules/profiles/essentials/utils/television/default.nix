# Television cable channels (TOML under ./cable/), symlinked into ~/.config/television/cable/
# so `tv <channel>` matches upstream layout. The generated `cheats` channel lists
# the reviewed snippets from ./cheats/.
{
  config,
  isDarwin,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.lib.dotfiles) mkLiveSymlink;

  flakeRoot = config.dotfiles.flakeRoot;
  justRecipes = "${flakeRoot}/modules/profiles/essentials/utils/television/cable/just-recipes.toml";

  cheatIndex = import ./cheats;
  topicFiles =
    cheatIndex.common
    ++ lib.optionals isDarwin cheatIndex.darwin
    ++ lib.optionals (!isDarwin) cheatIndex.nixos;

  records = lib.concatMap (
    path:
    let
      topic = lib.removeSuffix ".nix" (baseNameOf (toString path));
      groups = import path;
    in
    lib.concatLists (
      lib.imap0 (
        gi: group:
        lib.imap0 (si: snippet: {
          id = "${topic}-${toString gi}-${toString si}";
          inherit (group) tags;
          inherit (snippet) description command;
          inherit topic;
          notes = group.notes or [ ];
          vars = snippet.vars or [ ];
        }) group.snippets
      ) groups
    )
  ) topicFiles;

  sanitize = lib.replaceStrings [ "\t" "\n" "\r" ] [ " " " " " " ];

  tsv = pkgs.writeText "television-cheats.tsv" (
    lib.concatMapStringsSep "\n" (
      r:
      lib.concatStringsSep "\t" [
        r.id
        (lib.concatStringsSep "," r.tags)
        (sanitize r.description)
        (sanitize r.command)
      ]
    ) records
    + "\n"
  );

  catalog = pkgs.writeText "television-cheats.json" (
    builtins.toJSON (
      lib.listToAttrs (
        map (
          r:
          lib.nameValuePair r.id {
            inherit (r)
              topic
              tags
              notes
              description
              command
              vars
              ;
          }
        ) records
      )
    )
  );

  tvExe = "${pkgs.television}/bin/tv";
  jqExe = "${pkgs.jq}/bin/jq";

  resolve = pkgs.writeShellApplication {
    name = "cheat-resolve";
    runtimeInputs = with pkgs; [
      bash
      coreutils
      gnused
      jq
      television
    ];
    text = ''
      shopt -u patsub_replacement 2>/dev/null || true
      id=''${1:?usage: cheat-resolve <id>}
      # shellcheck disable=SC2016
      record="$(${jqExe} -er --arg id "$id" '.[$id]' ${catalog})"
      cmd="$(${jqExe} -r '.command' <<<"$record")"
      choices_file=""
      cleanup() {
        if [[ -n $choices_file ]]; then
          rm -f "$choices_file"
        fi
      }
      trap cleanup EXIT
      while IFS= read -r var; do
        name="$(${jqExe} -r '.name' <<<"$var")"
        generator="$(${jqExe} -r '.generator // empty' <<<"$var")"
        column="$(${jqExe} -r '.column // empty' <<<"$var")"
        if [[ -z $generator && -n $choices_file ]]; then
          rm -f "$choices_file"
          choices_file=""
        fi
        value=""
        if [[ -n $generator ]]; then
          if [[ -n $choices_file ]]; then
            rm -f "$choices_file"
          fi
          choices_file="$(mktemp)"
          bash -c "$generator" >"$choices_file" 2>/dev/null || true
          sed -i '/^[[:space:]]*$/d' "$choices_file"
        fi
        if [[ -n $choices_file && -s $choices_file ]]; then
          selected="$(${tvExe} --no-preview --no-remote --no-sort --no-status-bar --inline --input-header "$name" --input-prompt "$name › " --source-command "cat $choices_file" </dev/tty)" || {
            echo "cheat-resolve: cancelled" >&2
            exit 1
          }
          if [[ -z $selected ]]; then
            echo "cheat-resolve: cancelled" >&2
            exit 1
          fi
          if [[ -n $column ]]; then
            read -r -a fields <<<"$selected"
            value="''${fields[$((column - 1))]:-}"
          else
            value="$selected"
          fi
        else
          IFS= read -r -e -p "$name: " value </dev/tty || {
            echo "cheat-resolve: cancelled" >&2
            exit 1
          }
        fi
        cmd="''${cmd//"<$name>"/$value}"
      done < <(${jqExe} -c '.vars[]' <<<"$record")
      printf '%s\n' "$cmd"
    '';
  };

  preview = pkgs.writeShellApplication {
    name = "cheat-preview";
    runtimeInputs = with pkgs; [
      bat
      coreutils
      jq
    ];
    text = ''
      id=''${1:?usage: cheat-preview <id>}
      # shellcheck disable=SC2016
      record="$(${jqExe} -er --arg id "$id" '.[$id]' ${catalog})"
      printf 'Tags:  %s\n' "$(${jqExe} -r '.tags | join(", ")' <<<"$record")"
      printf 'Topic: %s\n\n' "$(${jqExe} -r '.topic' <<<"$record")"
      ${jqExe} -r '.description' <<<"$record"
      notes="$(${jqExe} -r '(.notes // []) | join("\n")' <<<"$record")"
      if [[ -n $notes ]]; then
        printf '\n%s\n' "$notes"
      fi
      printf '\nCommand:\n'
      cmd="$(${jqExe} -r '.command' <<<"$record")"
      if ! printf '%s\n' "$cmd" | bat --style=plain --language=bash --color=always --paging=never 2>/dev/null; then
        printf '%s\n' "$cmd"
      fi
      vars="$(${jqExe} -r '(.vars // []) | length' <<<"$record")"
      if [[ $vars -gt 0 ]]; then
        printf '\nVariables:\n'
        ${jqExe} -r '.vars[] | "  <" + .name + ">  " + (if .generator then "from: " + .generator else "(free text)" end) + (if .column then " [column " + (.column | tostring) + "]" else "" end)' <<<"$record"
      fi
    '';
  };

  resolveExe = lib.getExe resolve;
  previewExe = lib.getExe preview;

  channel = (pkgs.formats.toml { }).generate "cheats.toml" {
    metadata = {
      name = "cheats";
      description = "Search cheat sheet snippets";
    };
    source = {
      command = "${pkgs.coreutils}/bin/cat ${tsv}";
      display = "[{split:\\t:1}] {split:\\t:2} — {split:\\t:3}";
      output = "{split:\\t:3}";
      frecency = false;
      shell = "bash";
    };
    preview = {
      command = "${previewExe} '{split:\\t:0}'";
      shell = "bash";
    };
    ui = {
      layout = "landscape";
      input_bar = {
        position = "bottom";
        header = "Cheats · Enter = insert";
        prompt = "cheat › ";
        border_type = "rounded";
      };
      preview_panel = {
        size = 45;
        border_type = "rounded";
        header = "Cheat preview";
        word_wrap = true;
      };
      results_panel = {
        border_type = "rounded";
      };
      remote_control = {
        disabled = true;
      };
    };
    keybindings = {
      enter = "actions:resolve";
      ctrl-y = "no_op";
      tab = "no_op";
      backtab = "no_op";
    };
    actions.resolve = {
      description = "Resolve variables and print the command";
      command = "${resolveExe} '{split:\\t:0}'";
      mode = "execute";
      shell = "bash";
    };
  };

  bashWidget = ''
    if [[ :$SHELLOPTS: =~ :(vi|emacs): ]]; then
      _tv_cheats_widget() {
        local input="''${READLINE_LINE}"
        local args=(cheats --inline --no-status-bar --source-output '{split:\t:0}' --keybindings='enter="confirm_selection"')
        if [[ -n $input ]]; then
          args+=(--input "$input")
        fi
        local id output
        id="$(${tvExe} "''${args[@]}" </dev/tty)" || return
        if [[ -z $id ]]; then
          return
        fi
        output="$(${resolveExe} "$id" </dev/tty)" || return
        if [[ -z $output ]]; then
          return
        fi
        READLINE_LINE="$output"
        READLINE_POINT=''${#READLINE_LINE}
      }
      bind -x '"\C-g": _tv_cheats_widget'
    fi
  '';

  zshWidget = ''
    if [[ $options[zle] = on ]]; then
      _tv_cheats_widget() {
        local input="''${BUFFER}"
        local args=(cheats --inline --no-status-bar --source-output '{split:\t:0}' --keybindings='enter="confirm_selection"')
        if [[ -n $input ]]; then
          args+=(--input "$input")
        fi
        local id output
        id="$(${tvExe} "''${args[@]}" </dev/tty)" || return
        if [[ -z $id ]]; then
          return
        fi
        output="$(${resolveExe} "$id" </dev/tty)" || return
        if [[ -z $output ]]; then
          return
        fi
        BUFFER="$output"
        CURSOR=''${#BUFFER}
        zle redisplay
      }
      zle -N _tv_cheats_widget
      bindkey '^g' _tv_cheats_widget
    fi
  '';

  nuWidget = ''
    def tv_cheats_widget [] {
      let current_input = (commandline)
      let base_args = [
        "cheats"
        "--inline"
        "--no-status-bar"
        '--source-output'
        '{split:\t:0}'
        '--keybindings=enter="confirm_selection"'
      ]
      let args = if ($current_input | is-empty) {
        $base_args
      } else {
        $base_args | append ["--input" $current_input]
      }
      let id = (try { ^${tvExe} ...$args | str trim } catch { "" })
      if ($id | is-empty) { return }
      let output = (try { ^${resolveExe} $id | str trim } catch { "" })
      if ($output | is-empty) { return }
      commandline edit --replace $output
      commandline set-cursor --end
    }
    $env.config = (
      $env.config
      | upsert keybindings (
          $env.config.keybindings
          | append [
              {
                  name: tv_cheats,
                  modifier: Control,
                  keycode: char_g,
                  mode: [vi_normal, vi_insert, emacs],
                  event: {
                      send: executehostcommand,
                      cmd: "tv_cheats_widget"
                  }
              }
          ]
      )
    )
  '';
in
{
  xdg.configFile = {
    "television/cable/just-recipes.toml" = mkLiveSymlink justRecipes;
    "television/cable/cheats.toml".source = channel;
  };

  programs = {
    bash.initExtra = lib.mkAfter bashWidget;
    zsh.initContent = lib.mkAfter zshWidget;
    nushell.extraConfig = lib.mkAfter nuWidget;
  };
}
