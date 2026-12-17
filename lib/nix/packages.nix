self: pkgs:
let
  wrap-e =
    path: name: env: deps:
    pkgs.runCommand name
      {
        nativeBuildInputs = with pkgs; [ makeWrapper ];
      }
      ''
        mkdir -p $out/bin
        install -m +x ${path} $out/bin/${name}
        wrapProgram $out/bin/${name} \
          --prefix PATH : ${pkgs.lib.makeBinPath deps} \
          ${pkgs.lib.concatMapAttrsStringSep "\\ \n" (n: v: "--set ${n} ${v}") env}
      '';
  wrap-n = name: wrap ../scripts/${name}.sh name;
  wrap-ne = name: wrap-e ../scripts/${name}.sh name;
  wrap =
    path: name: deps:
    wrap-e path name { } deps;
in
{
  crop-pdf = wrap-n "crop-pdf" (
    with pkgs;
    [
      ghostscript
      texlivePackages.pdfjam
    ]
  );
  init-semester = wrap-n "init-semester" [ ];
  todos = wrap-n "todos" [ pkgs.ripgrep ];
  studentenportal = wrap-n "studentenportal" (
    with pkgs;
    [
      curl
      yq-go
    ]
  );
  typ =
    let

      unpublished-typst-deps = import ./typst-deps-unpublished.nix self pkgs;

      # TODO:
      unstable_typstPackages = import ./typst-deps.nix;

    in
    wrap-ne "typ"
      {
        TYPST_FONT_PATHS = "${pkgs.lib.concatStringsSep ":" (import ./typst-fonts.nix pkgs)}";
        TYPST_PACKAGE_PATH = unpublished-typst-deps;
      }
      (
        with pkgs;
        [
          # TODO: wrap with env
          shiroa
          typst
          tanki-rs

          zathura
          fd
          feh
          xdg-open
        ]
      );
  pmqm-merge = wrap ../../PmQm/script.sh "pmqm" (
    with pkgs;
    [
      ocrmypdf
      pdftk
      ghostscript
      ocamlPackages.cpdf
    ]
  );
}
