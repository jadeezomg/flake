{
  pkgs,
  lib,
  ...
}:
let
  # DotMatrix - prebuilt fonts from the tagged GitHub source archive.
  pname = "dotmatrix";
  version = "2.000";
in
pkgs.stdenvNoCC.mkDerivation {
  inherit pname version;

  src = pkgs.fetchzip {
    url = "https://github.com/Gissio/font_DotMatrix/archive/refs/tags/${version}.tar.gz";
    sha256 = "sha256-7h1P0shLpD4Dn6PAGgCUQFv+rrcQGbjI37vu+/1PqTQ=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 fonts/otf/*.otf -t "$out/share/fonts/opentype"
    install -Dm644 OFL.txt -t "$out/share/licenses/${pname}"

    runHook postInstall
  '';

  meta = with lib; {
    description = "Dot matrix programming font inspired by the Epson FX-80";
    homepage = "https://github.com/Gissio/font_DotMatrix";
    license = licenses.ofl;
    maintainers = [ ];
    platforms = platforms.all;
  };
}
