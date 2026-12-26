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
          ${pkgs.lib.concatMapAttrsStringSep " " (n: v: "--set ${n} \"${v}\"") env}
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
  typ = wrap-ne "typ" (import ./env.nix self pkgs) (
    with pkgs;
    [
      # TODO: shiroa,tanki-rs
      # PATH="${pkgs.typst}/bin:$PATH";
      shiroa
      typst
      tanki-rs

      zathura
      fd
      feh
      xdg-utils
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
