# Build environment for the course materials. Self-contained: it pins its own
# nixpkgs below and reads nothing outside course/, so the folder builds the same
# once it is published on its own.
#
# Lectures are Typst slides (touying) on a white page, set in Fira Sans with
# Fira Math for formulas and Fira Mono for code; figures are drawn with CeTZ.
# Typst reads fonts from TYPST_FONT_PATHS and packages from the store, so nothing
# is fetched at compile time.
#
#   nix-shell --run make             # every deck -> a PDF beside its source
let
  # A pinned nixpkgs-unstable snapshot.
  nixpkgs = builtins.fetchTarball {
    url = "https://releases.nixos.org/nixpkgs/nixpkgs-26.11pre1035929.59682e0069f0/nixexprs.tar.xz";
    sha256 = "sha256-keY82hYMWt1hWhFYWVNFYf/meYjxdMjs6AyePFzr+0I=";
  };
  pkgs = import nixpkgs { };

  fonts = [
    pkgs.fira-sans
    pkgs.fira-mono
    pkgs.fira-math
  ];

  typst = pkgs.typst.withPackages (p: [
    p.touying
    p.cetz
  ]);
in
pkgs.mkShell {
  packages = [
    typst
    pkgs.gnumake
    pkgs.python3 # lectures/*/make_data.py: figure data, standard library only
    pkgs.poppler-utils # pdftoppm: slide PNGs for the feedback doc
  ] ++ fonts;

  shellHook = ''
    export TYPST_FONT_PATHS="${pkgs.lib.concatMapStringsSep ":" (f: "${f}/share/fonts") fonts}"
  '';
}
