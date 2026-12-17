pkgs:
let
  wrap =
    path: name: deps:
    pkgs.runCommand name
      {
        nativeBuildInputs = with pkgs; [ makeWrapper ];
      }
      ''
        mkdir -p $out/bin
        install -m +x ${path} $out/bin/${name}
        wrapProgram $out/bin/${name} \
          --prefix PATH : ${pkgs.lib.makeBinPath deps}
      '';
in
{
  crop-pdf = wrap ../scripts/crop-pdf.sh "crop-pdf" (
    with pkgs;
    [
      ghostscript
      texlivePackages.pdfjam
    ]
  );
  init-semester = wrap ../scripts/init-semester.sh "init-semester" [ ];
  todos = wrap ../scripts/todos.sh "todos" [ pkgs.ripgrep ];
  studentenportal = wrap ../scripts/studentenportal.sh "studentenportal" (
    with pkgs;
    [
      curl
      yq-go
    ]
  );
  typ = wrap ../scripts/typ.sh "typ" (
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
  pmqm-merge = wrap ../../PmQm/script.sh "crop-pdf" (
    with pkgs;
    [
      ocrmypdf
      pdftk
      ghostscript
      ocamlPackages.cpdf
    ]
  );
}
