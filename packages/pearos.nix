{ pkgs }:
let
  inherit (pkgs) lib;
  source = name: rev: hash: pkgs.fetchurl {
    inherit hash;
    name = "${name}-${rev}.tar.gz";
    url = "https://codeload.github.com/pearOS-archlinux/${name}/tar.gz/${rev}";
  };
in
{
  font = pkgs.stdenvNoCC.mkDerivation {
    pname = "pearos-inter";
    version = "unstable-2026-08-19";
    src = source "pearos-font" "353b61b9f4430d5f420d56605a6e7993e0941470"
      "sha256-sw6kvb3+WdxoafzQqeX/51cDJ15+Sij3WSnz6iIGIAs=";
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      install -Dm644 docs/font-files/InterVariable.ttf "$out/share/fonts/truetype/InterVariable.ttf"
      install -Dm644 LICENSE.txt "$out/share/licenses/pearos-inter/LICENSE.txt"
      runHook postInstall
    '';
    meta = {
      description = "Inter variable font shipped in the pearOS font repository";
      homepage = "https://github.com/pearOS-archlinux/pearos-font";
      license = lib.licenses.ofl;
      platforms = lib.platforms.all;
    };
  };

  pafari = pkgs.epiphany.overrideAttrs (previous: {
    pname = "pafari";
    version = "26.2.2";
    src = source "pafari" "278b8980e78da9abc3ab0a34ff9c1ccc59e500b0"
      "sha256-gv1LjiycZCgdaotluH/dR1lJEMDuqkPQjiN0kp0GZ+M=";
    buildInputs = previous.buildInputs ++ [ pkgs.gsettings-desktop-schemas ];
    mesonFlags = previous.mesonFlags ++ [ "-Dhelp=false" "-Dman-pages=disabled" ];
    postInstall = (previous.postInstall or "") + ''
      install -Dm644 ../COPYING "$out/share/licenses/pafari/COPYING"
    '';
    passthru = { };
    meta = {
      description = "The pearOS WebKit browser";
      homepage = "https://github.com/pearOS-archlinux/pafari";
      license = lib.licenses.gpl3Plus;
      mainProgram = "pafari";
      platforms = lib.platforms.linux;
    };
  });
}
