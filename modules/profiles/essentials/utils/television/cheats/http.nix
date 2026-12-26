[
  {
    tags = [
      "http"
      "xh"
    ];
    notes = [
      "Preferred HTTP client. Use xh over curl unless a curl-specific flag is needed."
    ];
    snippets = [
      {
        description = "GET a URL (pretty)";
        command = "xh GET <url>";
        vars = [
          { name = "url"; }
        ];
      }
      {
        description = "GET with JSON body shortcut";
        command = "xh GET <url> <key>==<val>";
        vars = [
          { name = "url"; }
          { name = "key"; }
          { name = "val"; }
        ];
      }
      {
        description = "POST JSON body (xh JSON shorthand)";
        command = "xh POST <url> <field>=<value>";
        vars = [
          { name = "url"; }
          { name = "field"; }
          { name = "value"; }
        ];
      }
      {
        description = "POST with an Authorization header";
        command = "xh POST <url> Authorization:'Bearer <token>' <field>=<value>";
        vars = [
          { name = "url"; }
          { name = "token"; }
          { name = "field"; }
          { name = "value"; }
        ];
      }
      {
        description = "Follow redirects, verbose";
        command = "xh -Fv GET <url>";
        vars = [
          { name = "url"; }
        ];
      }
      {
        description = "Download a file";
        command = "xh --download GET <url>";
        vars = [
          { name = "url"; }
        ];
      }
      {
        description = "Show only response headers";
        command = "xh --headers GET <url>";
        vars = [
          { name = "url"; }
        ];
      }
      {
        description = "Ignore TLS errors (debug)";
        command = "xh --verify=no GET <url>";
        vars = [
          { name = "url"; }
        ];
      }
    ];
  }
  {
    tags = [ "curl" ];
    notes = [
      "Kept for things xh can't do (--resume, -C, specific TLS debug flags)."
      "For everyday GET/POST, prefer xh (above)."
    ];
    snippets = [
      {
        description = "GET with headers dumped";
        command = "curl -i <url>";
        vars = [
          { name = "url"; }
        ];
      }
      {
        description = "POST JSON";
        command = "curl -X POST -H 'Content-Type: application/json' -d '<json>' <url>";
        vars = [
          {
            name = "json";
            generator = "echo \"{}\"";
          }
          { name = "url"; }
        ];
      }
      {
        description = "Download with original filename";
        command = "curl -OL <url>";
        vars = [
          { name = "url"; }
        ];
      }
      {
        description = "Resume a partial download";
        command = "curl -C - -O <url>";
        vars = [
          { name = "url"; }
        ];
      }
    ];
  }
  {
    tags = [ "gping" ];
    snippets = [
      {
        description = "Visual ping with a graph";
        command = "gping <host>";
        vars = [
          {
            name = "host";
            generator = "echo \"1.1.1.1;8.8.8.8;google.com;github.com\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Ping multiple hosts in parallel";
        command = "gping <a> <b>";
        vars = [
          {
            name = "a";
            generator = "echo \"1.1.1.1\"";
          }
          {
            name = "b";
            generator = "echo \"8.8.8.8\"";
          }
        ];
      }
    ];
  }
  {
    tags = [ "dig" ];
    snippets = [
      {
        description = "Quick DNS query (A record)";
        command = "dig +short <host>";
        vars = [
          { name = "host"; }
        ];
      }
      {
        description = "Specific record type";
        command = "dig +short <host> <type>";
        vars = [
          { name = "host"; }
          {
            name = "type";
            generator = "echo \"A AAAA CNAME MX TXT NS SOA SRV\" | tr ' ' '\\n'";
          }
        ];
      }
      {
        description = "Trace DNS resolution path";
        command = "dig +trace <host>";
        vars = [
          { name = "host"; }
        ];
      }
      {
        description = "Reverse DNS lookup";
        command = "dig -x <ip>";
        vars = [
          { name = "ip"; }
        ];
      }
      {
        description = "Query a specific resolver";
        command = "dig @<resolver> <host>";
        vars = [
          {
            name = "resolver";
            generator = "echo \"1.1.1.1;8.8.8.8;9.9.9.9\" | tr ';' '\\n'";
          }
          { name = "host"; }
        ];
      }
    ];
  }
]
