[
  {
    tags = [
      "pdf"
      "poppler"
    ];
    notes = [
      "pdftotext, pdfinfo, pdfimages come from poppler-utils."
    ];
    snippets = [
      {
        description = "Extract text (layout-preserving)";
        command = "pdftotext -layout <in> <out>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "out";
            generator = "echo \"out.txt\"";
          }
        ];
      }
      {
        description = "Extract text, default flow";
        command = "pdftotext <in> -";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
        ];
      }
      {
        description = "Show PDF metadata (title, pages, author, size)";
        command = "pdfinfo <in>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
        ];
      }
      {
        description = "Extract all images as PNG";
        command = "pdfimages -png <in> <prefix>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "prefix";
            generator = "echo \"img\"";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "pdf"
      "qpdf"
    ];
    notes = [
      "Inspection + safe editing."
    ];
    snippets = [
      {
        description = "Linearize (web-optimized)";
        command = "qpdf --linearize <in> <out>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "out";
            generator = "echo \"linear.pdf\"";
          }
        ];
      }
      {
        description = "Decrypt a password-protected PDF";
        command = "qpdf --decrypt --password=<pass> <in> <out>";
        vars = [
          { name = "pass"; }
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "out";
            generator = "echo \"decrypted.pdf\"";
          }
        ];
      }
      {
        description = "Encrypt with a user + owner password (AES-256)";
        command = "qpdf --encrypt <user> <owner> 256 -- <in> <out>";
        vars = [
          { name = "user"; }
          { name = "owner"; }
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "out";
            generator = "echo \"encrypted.pdf\"";
          }
        ];
      }
      {
        description = "Split every page into its own file";
        command = "qpdf --split-pages <in> <prefix>-%d.pdf";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "prefix";
            generator = "echo \"page\"";
          }
        ];
      }
      {
        description = "Rotate pages (+90, +180, +270)";
        command = "qpdf --rotate=<angle>:<pages> <in> <out>";
        vars = [
          {
            name = "angle";
            generator = "echo \"+90;+180;+270;-90\" | tr ';' '\\n'";
          }
          {
            name = "pages";
            generator = "echo \"1-z;1;2-5\" | tr ';' '\\n'";
          }
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "out";
            generator = "echo \"rotated.pdf\"";
          }
        ];
      }
      {
        description = "Show PDF structure/objects (debug)";
        command = "qpdf --check <in>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "pdf"
      "pdftk"
    ];
    notes = [
      "Merge/split/reorder. `pdftk` on NixOS uses the pdftk-java rewrite."
    ];
    snippets = [
      {
        description = "Merge multiple PDFs in order";
        command = "pdftk <a> <b> cat output <out>";
        vars = [
          {
            name = "a";
            generator = "fd -e pdf --type f";
          }
          {
            name = "b";
            generator = "fd -e pdf --type f";
          }
          {
            name = "out";
            generator = "echo \"merged.pdf\"";
          }
        ];
      }
      {
        description = "Extract a page range";
        command = "pdftk <in> cat <range> output <out>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "range";
            generator = "echo \"1-5;5-10;1,3,5\" | tr ';' '\\n'";
          }
          {
            name = "out";
            generator = "echo \"extract.pdf\"";
          }
        ];
      }
      {
        description = "Reverse page order";
        command = "pdftk <in> cat end-1 output <out>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "out";
            generator = "echo \"reversed.pdf\"";
          }
        ];
      }
      {
        description = "Burst into one file per page";
        command = "pdftk <in> burst output <prefix>-%04d.pdf";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "prefix";
            generator = "echo \"page\"";
          }
        ];
      }
      {
        description = "Compress output";
        command = "pdftk <in> output <out> compress";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "out";
            generator = "echo \"compressed.pdf\"";
          }
        ];
      }
      {
        description = "Update metadata (dumps current to stdin for editing)";
        command = "pdftk <in> dump_data > <meta>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "meta";
            generator = "echo \"meta.txt\"";
          }
        ];
      }
      {
        description = "Apply updated metadata";
        command = "pdftk <in> update_info <meta> output <out>";
        vars = [
          {
            name = "in";
            generator = "fd -e pdf --type f";
          }
          {
            name = "meta";
            generator = "fd -e txt --type f";
          }
          {
            name = "out";
            generator = "echo \"out.pdf\"";
          }
        ];
      }
    ];
  }
]
