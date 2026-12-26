self: pkgs:
let
  unpublished-typst-deps = import ./typst-deps-unpublished.nix self pkgs;
  typst-deps = import ./typst-deps.nix pkgs;
in
{
  TYPST_FONT_PATHS = "${pkgs.lib.concatStringsSep ":" (import ./typst-fonts.nix pkgs)}";
  TYPST_PACKAGE_PATH = unpublished-typst-deps;
  TYPST_PACKAGE_CACHE_PATH = typst-deps;
}
