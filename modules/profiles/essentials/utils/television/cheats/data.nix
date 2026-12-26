[
  {
    tags = [
      "yaml"
      "yq"
    ];
    snippets = [
      {
        description = "Pretty-print a YAML/TOML/XML file (auto-detect)";
        command = "yq . <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e yaml -e yml -e toml -e xml --type f";
          }
        ];
      }
      {
        description = "Extract a key (dot path)";
        command = "yq -r '.<key>' <file>";
        vars = [
          { name = "key"; }
          {
            name = "file";
            generator = "fd -e yaml -e yml -e toml --type f";
          }
        ];
      }
      {
        description = "Convert YAML to JSON";
        command = "yq -o json <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e yaml -e yml --type f";
          }
        ];
      }
      {
        description = "Convert JSON to YAML";
        command = "yq -P -o yaml <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e json --type f";
          }
        ];
      }
      {
        description = "Convert TOML to JSON";
        command = "yq -o json <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e toml --type f";
          }
        ];
      }
      {
        description = "In-place edit a YAML key";
        command = "yq -i '.<key> = \"<val>\"' <file>";
        vars = [
          { name = "key"; }
          { name = "val"; }
          {
            name = "file";
            generator = "fd -e yaml -e yml --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "sed"
      "sd"
    ];
    snippets = [
      {
        description = "Replace literal string in a file (in-place)";
        command = "sd '<old>' '<new>' <file>";
        vars = [
          { name = "old"; }
          { name = "new"; }
          {
            name = "file";
            generator = "fd --type f";
          }
        ];
      }
      {
        description = "Replace with a regex (captures with $1, $2)";
        command = "sd '<pattern>' '<replacement>' <file>";
        vars = [
          { name = "pattern"; }
          { name = "replacement"; }
          {
            name = "file";
            generator = "fd --type f";
          }
        ];
      }
      {
        description = "Replace across many files (via fd -x)";
        command = "fd -e <ext> --type f -x sd '<old>' '<new>' '{}'";
        vars = [
          {
            name = "ext";
            generator = "echo \"nix rs py ts md\" | tr ' ' '\\n'";
          }
          { name = "old"; }
          { name = "new"; }
        ];
      }
    ];
  }
]
