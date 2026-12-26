[
  {
    tags = [
      "secrets"
      "sops"
    ];
    notes = [
      "NixOS hosts use sops-nix with age keys; the store is secrets/secrets.yaml."
      "Caya (macOS) uses 1Password via the op CLI."
    ];
    snippets = [
      {
        description = "Edit flake secrets (decrypts, re-encrypts on save)";
        command = "sops \"$FLAKE/secrets/secrets.yaml\"";
      }
      {
        description = "Edit any sops-encrypted file";
        command = "sops <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e yaml -e yml -e json --type f";
          }
        ];
      }
      {
        description = "View decrypted contents without editing";
        command = "sops -d <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e yaml -e yml -e json --type f";
          }
        ];
      }
      {
        description = "Encrypt a new file in-place (needs .sops.yaml config)";
        command = "sops -e -i <file>";
        vars = [
          {
            name = "file";
            generator = "fd --type f";
          }
        ];
      }
      {
        description = "Rotate data key (re-encrypt for current recipients)";
        command = "sops -r -i <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e yaml -e yml -e json --type f";
          }
        ];
      }
      {
        description = "Update keys after editing .sops.yaml";
        command = "sops updatekeys <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e yaml -e yml -e json --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [ "age" ];
    snippets = [
      {
        description = "Generate a new age keypair (saves private key to file)";
        command = "age-keygen -o <out>";
        vars = [
          {
            name = "out";
            generator = "echo \"$HOME/.config/sops/age/keys.txt\"";
          }
        ];
      }
      {
        description = "Show the public key of a keyfile";
        command = "age-keygen -y <keyfile>";
        vars = [
          {
            name = "keyfile";
            generator = "echo \"$HOME/.config/sops/age/keys.txt\"";
          }
        ];
      }
      {
        description = "Encrypt a file to a recipient";
        command = "age -r <pubkey> -o <out> <in>";
        vars = [
          { name = "pubkey"; }
          {
            name = "out";
            generator = "echo \"secret.age\"";
          }
          {
            name = "in";
            generator = "fd --type f";
          }
        ];
      }
      {
        description = "Encrypt to multiple recipients";
        command = "age -r <a> -r <b> -o <out> <in>";
        vars = [
          { name = "a"; }
          { name = "b"; }
          {
            name = "out";
            generator = "echo \"secret.age\"";
          }
          {
            name = "in";
            generator = "fd --type f";
          }
        ];
      }
      {
        description = "Decrypt with identity file";
        command = "age -d -i <keyfile> -o <out> <in>";
        vars = [
          {
            name = "keyfile";
            generator = "echo \"$HOME/.config/sops/age/keys.txt\"";
          }
          {
            name = "out";
            generator = "echo \"decrypted.out\"";
          }
          {
            name = "in";
            generator = "fd -e age --type f";
          }
        ];
      }
      {
        description = "Encrypt with a passphrase (symmetric)";
        command = "age -p -o <out> <in>";
        vars = [
          {
            name = "out";
            generator = "echo \"secret.age\"";
          }
          {
            name = "in";
            generator = "fd --type f";
          }
        ];
      }
    ];
  }
]
