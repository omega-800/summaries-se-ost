self: pkgs:
let
  inherit (self.inputs) typix;
  inherit (builtins) match elemAt;

  typixLib = typix.lib.${pkgs.stdenv.hostPlatform.system};
  fs = pkgs.lib.fileset;
  sources = pkgs.lib.pipe ../.. [
    (fs.fileFilter (f: f.name == "doc.typ" || f.name == "deck.typ" || f.name == "cs.typ"))
    fs.toList
    (map toString)
    (builtins.filter (n: !(pkgs.lib.hasInfix "template" n)))
    (map (match ".*/([^/]+/[^/]+.typ)$"))
    (map (pkgs.lib.flip elemAt 0))
  ];
  figures = pkgs.lib.pipe ../.. [
    (fs.fileFilter (f: pkgs.lib.hasSuffix ".typ" f.name && !(pkgs.lib.hasPrefix "_" f.name)))
    fs.toList
    (map toString)
    (builtins.filter (n: !(pkgs.lib.hasInfix "template" n)))
    (map (match ".*/([^/]+/[^/]+/[^/]+.typ)$"))
    (map (pkgs.lib.flip elemAt 0))
    (builtins.filter (n: pkgs.lib.hasInfix "/img/" n))
  ];
  names = map (s: builtins.split "/" (elemAt (match "([^/]+/.*)\\.typ$" s) 0)) sources;
  fp = pkgs.lib.concatStringsSep ":" commonArgs.fontPaths;

  # TODO: override typst bin with typst-mathml
  commonArgs = {
    typstOpts = {
      root = ".";
      features = "html";
    };
    typstSource = "lib.typ";
    fontPaths = with pkgs; [
      "${nerd-fonts.jetbrains-mono}/share/fonts/truetype"
      "${fira-math}/share/fonts/opentype"
      "${fira-code}/share/fonts/truetype"
      "${nerd-fonts.arimo}/share/fonts/truetype"
      # "${texlivePackages.kpfonts}/share/fonts"
      "${xits-math}/share/fonts/opentype"
      "${noto-fonts}/share/fonts/noto"
    ];
    virtualPaths = [ ];
  };

  unpublished-typst-deps = import ./unpublished-typst-deps.nix self pkgs;
  extraArgs = {
    TYPST_PACKAGE_PATH = unpublished-typst-deps;
    # TODO:
    src = # typixLib.cleanTypstSource
      ../..;
    unstable_typstPackages = import ./typst-deps.nix;
  };
  watchArgs = {
    typstWatchCommand = "TYPST_PACKAGE_PATH=${unpublished-typst-deps} typst watch";
  };
in
{
  inherit
    commonArgs
    names
    extraArgs
    watchArgs
    fp
    typixLib
    sources
    figures
    ;
  devShells =
    let
      inherit (self.checks.${pkgs.stdenv.hostPlatform.system}) pre-commit-check;
      ds =
        full:
        typixLib.devShell {
          inherit (commonArgs) fontPaths virtualPaths;
          buildInputs = pre-commit-check.enabledPackages;
          inherit (pre-commit-check) shellHook;
          packages = [
            # merged: https://github.com/typst/typst/pull/7436
            # pkgs.typst-mathml
            pkgs.typst
            pkgs.tanki-rs
            pkgs.typstyle
            # imagine being in a contest of most hacky codebase and your opponent is me
            (pkgs.writeShellScriptBin "typst-watch" ''
              TYPST_FONT_PATHS="${fp}" TYPST_PACKAGE_PATH=${unpublished-typst-deps} ${pkgs.typst}/bin/typst watch --root . --features html $@
            '')
          ]
          ++ (pkgs.lib.optionals full (builtins.attrValues self.packages.${pkgs.stdenv.hostPlatform.system}));

          TYPST_PACKAGE_PATH = unpublished-typst-deps;
          TYPST_FONT_PATHS = "${fp}";
        };
    in
    {
      full = ds true;
      default = ds false;
    };
}
