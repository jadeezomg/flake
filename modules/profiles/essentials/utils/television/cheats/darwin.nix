[
  {
    tags = [
      "darwin"
      "macos"
      "1password"
      "op"
    ];
    notes = [
      "1Password CLI. Requires `op signin` or the desktop app integration."
    ];
    snippets = [
      {
        description = "Sign in (interactive)";
        command = "op signin";
      }
      {
        description = "Read a credential field from an item";
        command = "op read 'op://<vault>/<item>/<field>'";
        vars = [
          {
            name = "vault";
            generator = "op vault list --format=json 2>/dev/null | jq -r '.[].name'";
          }
          { name = "item"; }
          {
            name = "field";
            generator = "echo \"password;username;otp;url\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Get a full item (JSON)";
        command = "op item get '<name>' --format=json";
        vars = [
          {
            name = "name";
            generator = "op item list --format=json 2>/dev/null | jq -r '.[].title'";
          }
        ];
      }
      {
        description = "List items in a vault";
        command = "op item list --vault '<vault>'";
        vars = [
          {
            name = "vault";
            generator = "op vault list --format=json 2>/dev/null | jq -r '.[].name'";
          }
        ];
      }
      {
        description = "Run a command with secrets injected into env";
        command = "op run -- <cmd>";
        vars = [
          { name = "cmd"; }
        ];
      }
      {
        description = "Inject secrets into a template (op:// placeholders)";
        command = "op inject -i <template> -o <out>";
        vars = [
          {
            name = "template";
            generator = "fd -e tpl -e env --type f";
          }
          { name = "out"; }
        ];
      }
      {
        description = "Get one-time password (TOTP)";
        command = "op item get '<name>' --otp";
        vars = [
          {
            name = "name";
            generator = "op item list --format=json 2>/dev/null | jq -r '.[].title'";
          }
        ];
      }
      {
        description = "Create a new login item";
        command = "op item create --category=login --title='<title>' --url=<url> username=<user> password=<pass>";
        vars = [
          { name = "title"; }
          { name = "url"; }
          { name = "user"; }
          { name = "pass"; }
        ];
      }
    ];
  }
  {
    tags = [
      "darwin"
      "clipboard"
    ];
    snippets = [
      {
        description = "Copy stdin to clipboard";
        command = "<cmd> | pbcopy";
        vars = [
          { name = "cmd"; }
        ];
      }
      {
        description = "Paste clipboard to stdout";
        command = "pbpaste";
      }
      {
        description = "Copy a file's contents to clipboard";
        command = "pbcopy < <file>";
        vars = [
          {
            name = "file";
            generator = "fd --type f --max-depth 3";
          }
        ];
      }
      {
        description = "Copy last shell command's output";
        command = "!! | pbcopy";
      }
    ];
  }
  {
    tags = [
      "darwin"
      "finder"
      "open"
    ];
    snippets = [
      {
        description = "Open a file/dir with its default app";
        command = "open <path>";
        vars = [
          {
            name = "path";
            generator = "fd --max-depth 3";
          }
        ];
      }
      {
        description = "Open a URL in the default browser";
        command = "open <url>";
        vars = [
          { name = "url"; }
        ];
      }
      {
        description = "Open with a specific app";
        command = "open -a '<app>' <path>";
        vars = [
          {
            name = "app";
            generator = "echo \"Safari;Google Chrome;Zen Browser;Zed\" | tr ';' '\\n'";
          }
          {
            name = "path";
            generator = "fd --max-depth 3";
          }
        ];
      }
      {
        description = "Reveal a file in Finder";
        command = "open -R <path>";
        vars = [
          {
            name = "path";
            generator = "fd --type f --max-depth 3";
          }
        ];
      }
      {
        description = "Open current directory in Finder";
        command = "open .";
      }
      {
        description = "List installed apps (bundle ids)";
        command = "mdfind \"kMDItemContentType == 'com.apple.application-bundle'\" -onlyin /Applications";
      }
    ];
  }
  {
    tags = [
      "darwin"
      "spotlight"
      "mdfind"
    ];
    snippets = [
      {
        description = "Search content + metadata across disk";
        command = "mdfind '<query>'";
        vars = [
          { name = "query"; }
        ];
      }
      {
        description = "Search by filename";
        command = "mdfind -name '<name>'";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Search within a specific directory";
        command = "mdfind -onlyin <dir> '<query>'";
        vars = [
          {
            name = "dir";
            generator = "fd --type d --max-depth 3";
          }
          { name = "query"; }
        ];
      }
      {
        description = "Show metadata for a file (all attributes)";
        command = "mdls <file>";
        vars = [
          {
            name = "file";
            generator = "fd --type f --max-depth 3";
          }
        ];
      }
      {
        description = "Specific metadata attribute";
        command = "mdls -name <attr> <file>";
        vars = [
          {
            name = "attr";
            generator = "echo \"kMDItemContentType;kMDItemKind;kMDItemLastUsedDate;kMDItemTitle\" | tr ';' '\\n'";
          }
          {
            name = "file";
            generator = "fd --type f --max-depth 3";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "darwin"
      "defaults"
    ];
    notes = [
      "macOS preferences via `defaults`. Prefer system.defaults in nix-darwin for permanent settings."
    ];
    snippets = [
      {
        description = "Read a domain's entire preferences (plist)";
        command = "defaults read <domain>";
        vars = [
          {
            name = "domain";
            generator = "defaults domains | tr ',' '\\n' | sed 's/^ //'";
          }
        ];
      }
      {
        description = "Read a specific key";
        command = "defaults read <domain> <key>";
        vars = [
          {
            name = "domain";
            generator = "defaults domains | tr ',' '\\n' | sed 's/^ //'";
          }
          { name = "key"; }
        ];
      }
      {
        description = "Write a bool";
        command = "defaults write <domain> <key> -bool <val>";
        vars = [
          { name = "domain"; }
          { name = "key"; }
          {
            name = "val";
            generator = "echo \"true;false\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Write an int";
        command = "defaults write <domain> <key> -int <val>";
        vars = [
          { name = "domain"; }
          { name = "key"; }
          { name = "val"; }
        ];
      }
      {
        description = "Delete a key";
        command = "defaults delete <domain> <key>";
        vars = [
          { name = "domain"; }
          { name = "key"; }
        ];
      }
      {
        description = "List every preference domain";
        command = "defaults domains | tr ',' '\\n'";
      }
    ];
  }
  {
    tags = [
      "darwin"
      "plist"
    ];
    snippets = [
      {
        description = "Pretty-print a binary plist";
        command = "plutil -p <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e plist --type f";
          }
        ];
      }
      {
        description = "Convert binary plist to xml (edit-friendly)";
        command = "plutil -convert xml1 <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e plist --type f";
          }
        ];
      }
      {
        description = "Convert back to binary";
        command = "plutil -convert binary1 <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e plist --type f";
          }
        ];
      }
      {
        description = "Validate a plist";
        command = "plutil -lint <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e plist --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "darwin"
      "images"
      "sips"
    ];
    notes = [
      "`sips` is built-in image tool (resize, convert, rotate)."
    ];
    snippets = [
      {
        description = "Resize to max dim (preserve aspect)";
        command = "sips -Z <size> <in> --out <out>";
        vars = [
          {
            name = "size";
            generator = "echo \"512;1024;2048\" | tr ';' '\\n'";
          }
          {
            name = "in";
            generator = "fd -e png -e jpg -e jpeg -e heic --type f";
          }
          {
            name = "out";
            generator = "echo \"resized.png\"";
          }
        ];
      }
      {
        description = "Convert format";
        command = "sips -s format <fmt> <in> --out <out>";
        vars = [
          {
            name = "fmt";
            generator = "echo \"png;jpeg;webp;tiff;heic\" | tr ';' '\\n'";
          }
          {
            name = "in";
            generator = "fd -e png -e jpg -e heic --type f";
          }
          {
            name = "out";
            generator = "echo \"out.png\"";
          }
        ];
      }
      {
        description = "Rotate 90° clockwise";
        command = "sips -r 90 <in> --out <out>";
        vars = [
          {
            name = "in";
            generator = "fd -e png -e jpg --type f";
          }
          {
            name = "out";
            generator = "echo \"rotated.png\"";
          }
        ];
      }
      {
        description = "Strip all metadata (EXIF, etc.)";
        command = "sips -d all <in>";
        vars = [
          {
            name = "in";
            generator = "fd -e png -e jpg --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "darwin"
      "launchctl"
    ];
    snippets = [
      {
        description = "List user launch agents";
        command = "launchctl list | head -30";
      }
      {
        description = "Status of a specific agent";
        command = "launchctl list <label>";
        vars = [
          {
            name = "label";
            generator = "launchctl list 2>/dev/null | awk 'NR>1 {print $3}'";
          }
        ];
      }
      {
        description = "Bootstrap a launch agent (start it)";
        command = "launchctl bootstrap gui/$(id -u) <plist>";
        vars = [
          {
            name = "plist";
            generator = "fd -e plist --type f";
          }
        ];
      }
      {
        description = "Bootout (stop + deregister)";
        command = "launchctl bootout gui/$(id -u) <plist>";
        vars = [
          {
            name = "plist";
            generator = "fd -e plist --type f";
          }
        ];
      }
      {
        description = "Enable/disable";
        command = "launchctl enable gui/$(id -u)/<label>";
        vars = [
          {
            name = "label";
            generator = "launchctl list 2>/dev/null | awk 'NR>1 {print $3}'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "darwin"
      "system"
      "misc"
    ];
    snippets = [
      {
        description = "Speak text";
        command = "say '<text>'";
        vars = [
          { name = "text"; }
        ];
      }
      {
        description = "Show available voices";
        command = "say -v '?'";
      }
      {
        description = "Text-to-audio-file";
        command = "say -o <out> '<text>'";
        vars = [
          {
            name = "out";
            generator = "echo \"speech.aiff\"";
          }
          { name = "text"; }
        ];
      }
      {
        description = "Keychain: find a generic password";
        command = "security find-generic-password -s '<service>' -w";
        vars = [
          { name = "service"; }
        ];
      }
      {
        description = "Keychain: add a generic password";
        command = "security add-generic-password -s '<service>' -a '<account>' -w '<pass>'";
        vars = [
          { name = "service"; }
          { name = "account"; }
          { name = "pass"; }
        ];
      }
      {
        description = "Xcode CLT: show path";
        command = "xcode-select -p";
      }
      {
        description = "Install Xcode CLT";
        command = "xcode-select --install";
      }
    ];
  }
  {
    tags = [
      "darwin"
      "nix"
      "daemon"
      "troubleshoot"
    ];
    notes = [
      "This host runs Determinate Nix; the daemon is launchd service"
      "`systems.determinate.nix-daemon` (not the nixpkgs nix-daemon)."
    ];
    snippets = [
      {
        description = "Determinate Nix daemon + login status";
        command = "determinate-nixd status";
      }
      {
        description = "Determinate Nix version";
        command = "determinate-nixd version";
      }
      {
        description = "Inspect the daemon's launchd state (pid, exit status, stdout/stderr paths)";
        command = "sudo launchctl print system/systems.determinate.nix-daemon";
      }
      {
        description = "Restart the Nix daemon (fixes hung builds / stale socket)";
        command = "sudo launchctl kickstart -k system/systems.determinate.nix-daemon";
      }
      {
        description = "Recent daemon log lines from unified logging";
        command = "log show --last 10m --predicate 'process CONTAINS \"determinate-nixd\"' --style compact";
      }
      {
        description = "Upgrade Determinate Nix itself";
        command = "sudo determinate-nixd upgrade";
      }
    ];
  }
]
