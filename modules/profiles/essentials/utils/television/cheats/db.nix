[
  {
    tags = [
      "db"
      "rainfrog"
    ];
    notes = [
      "Multi-DB TUI (sqlite, postgres, mysql). Prefer this for interactive browsing."
    ];
    snippets = [
      {
        description = "Launch rainfrog (connection picker)";
        command = "rainfrog";
      }
      {
        description = "Connect to a sqlite file directly";
        command = "rainfrog --driver sqlite --connection sqlite:///<file>";
        vars = [
          {
            name = "file";
            generator = "fd -e db -e sqlite -e sqlite3 --type f";
          }
        ];
      }
      {
        description = "Connect to a postgres URL";
        command = "rainfrog --driver postgres --connection '<url>'";
        vars = [
          {
            name = "url";
            generator = "echo \"postgres://user:pass@localhost:5432/dbname\"";
          }
        ];
      }
      {
        description = "Connect to a mysql URL";
        command = "rainfrog --driver mysql --connection '<url>'";
        vars = [
          {
            name = "url";
            generator = "echo \"mysql://user:pass@localhost:3306/dbname\"";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "db"
      "sqlite"
    ];
    snippets = [
      {
        description = "Open a sqlite db in the REPL";
        command = "sqlite3 <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e db -e sqlite -e sqlite3 --type f";
          }
        ];
      }
      {
        description = "List tables";
        command = "sqlite3 <file> '.tables'";
        vars = [
          {
            name = "file";
            generator = "fd -e db -e sqlite -e sqlite3 --type f";
          }
        ];
      }
      {
        description = "Schema for a table";
        command = "sqlite3 <file> '.schema <table>'";
        vars = [
          {
            name = "file";
            generator = "fd -e db -e sqlite -e sqlite3 --type f";
          }
          { name = "table"; }
        ];
      }
      {
        description = "Run a query, CSV output";
        command = "sqlite3 -header -csv <file> '<query>'";
        vars = [
          {
            name = "file";
            generator = "fd -e db -e sqlite -e sqlite3 --type f";
          }
          {
            name = "query";
            generator = "echo \"SELECT * FROM mytable LIMIT 10\"";
          }
        ];
      }
      {
        description = "Dump db as SQL (backup)";
        command = "sqlite3 <file> .dump > <out>";
        vars = [
          {
            name = "file";
            generator = "fd -e db -e sqlite -e sqlite3 --type f";
          }
          {
            name = "out";
            generator = "echo \"dump.sql\"";
          }
        ];
      }
      {
        description = "Import CSV into a table";
        command = "sqlite3 <file> -cmd '.mode csv' '.import <csv> <table>'";
        vars = [
          {
            name = "file";
            generator = "fd -e db -e sqlite -e sqlite3 --type f";
          }
          {
            name = "csv";
            generator = "fd -e csv --type f";
          }
          { name = "table"; }
        ];
      }
      {
        description = "VACUUM (reclaim space)";
        command = "sqlite3 <file> 'VACUUM;'";
        vars = [
          {
            name = "file";
            generator = "fd -e db -e sqlite -e sqlite3 --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "db"
      "postgres"
      "psql"
    ];
    snippets = [
      {
        description = "Connect via URL";
        command = "psql '<url>'";
        vars = [
          {
            name = "url";
            generator = "echo \"postgres://user:pass@localhost:5432/dbname\"";
          }
        ];
      }
      {
        description = "Connect to local db as current user";
        command = "psql -d <db>";
        vars = [
          {
            name = "db";
            generator = "psql -lqt 2>/dev/null | cut -d'|' -f1 | awk 'NF'";
          }
        ];
      }
      {
        description = "Run a single SQL statement";
        command = "psql -d <db> -c '<sql>'";
        vars = [
          {
            name = "db";
            generator = "psql -lqt 2>/dev/null | cut -d'|' -f1 | awk 'NF'";
          }
          {
            name = "sql";
            generator = "echo \"SELECT version();\"";
          }
        ];
      }
      {
        description = "Execute a file";
        command = "psql -d <db> -f <file>";
        vars = [
          {
            name = "db";
            generator = "psql -lqt 2>/dev/null | cut -d'|' -f1 | awk 'NF'";
          }
          {
            name = "file";
            generator = "fd -e sql --type f";
          }
        ];
      }
      {
        description = "List databases (\\l)";
        command = "psql -l";
      }
      {
        description = "List tables (\\dt)";
        command = "psql -d <db> -c '\\dt'";
        vars = [
          {
            name = "db";
            generator = "psql -lqt 2>/dev/null | cut -d'|' -f1 | awk 'NF'";
          }
        ];
      }
      {
        description = "Describe a table (\\d)";
        command = "psql -d <db> -c '\\d <table>'";
        vars = [
          {
            name = "db";
            generator = "psql -lqt 2>/dev/null | cut -d'|' -f1 | awk 'NF'";
          }
          { name = "table"; }
        ];
      }
      {
        description = "Dump a database to a file (custom format; use pg_restore to restore)";
        command = "pg_dump -Fc -f <out> <db>";
        vars = [
          {
            name = "out";
            generator = "echo \"backup.dump\"";
          }
          {
            name = "db";
            generator = "psql -lqt 2>/dev/null | cut -d'|' -f1 | awk 'NF'";
          }
        ];
      }
      {
        description = "Restore from a custom-format dump";
        command = "pg_restore -d <db> <in>";
        vars = [
          { name = "db"; }
          {
            name = "in";
            generator = "fd -e dump --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "db"
      "redis"
    ];
    snippets = [
      {
        description = "Interactive redis shell";
        command = "redis-cli";
      }
      {
        description = "Run a single command";
        command = "redis-cli <cmd>";
        vars = [
          {
            name = "cmd";
            generator = "echo \"PING;INFO;DBSIZE;CONFIG GET *;KEYS *\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Monitor all commands in real time";
        command = "redis-cli MONITOR";
      }
      {
        description = "Subscribe to a channel";
        command = "redis-cli SUBSCRIBE <channel>";
        vars = [
          { name = "channel"; }
        ];
      }
      {
        description = "Connect to a remote redis";
        command = "redis-cli -h <host> -p <port>";
        vars = [
          {
            name = "host";
            generator = "echo \"127.0.0.1\"";
          }
          {
            name = "port";
            generator = "echo \"6379\"";
          }
        ];
      }
      {
        description = "Connect with AUTH";
        command = "redis-cli -h <host> -p <port> -a <pass>";
        vars = [
          {
            name = "host";
            generator = "echo \"127.0.0.1\"";
          }
          {
            name = "port";
            generator = "echo \"6379\"";
          }
          { name = "pass"; }
        ];
      }
      {
        description = "Flush current db (DESTRUCTIVE)";
        command = "redis-cli FLUSHDB";
      }
      {
        description = "Flush all dbs (DESTRUCTIVE)";
        command = "redis-cli FLUSHALL";
      }
      {
        description = "Scan keys matching a pattern (safer than KEYS)";
        command = "redis-cli --scan --pattern '<pat>'";
        vars = [
          {
            name = "pat";
            generator = "echo \"*\"";
          }
        ];
      }
    ];
  }
]
