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

  typ =
    let
      env = import ./env.nix self pkgs;
      buildInputs = with pkgs; [
        # TODO: shiroa,tanki-rs
        # PATH="${pkgs.typst}/bin:$PATH";
        shiroa
        typst
        tanki-rs

        zathura
        fd
        feh
        xdg-utils
      ];
      pname = "typ";
    in
    pkgs.stdenv.mkDerivation {
      inherit pname buildInputs;
      version = "0.1.0";

      src = ../scripts;

      nativeBuildInputs = with pkgs; [
        installShellFiles
        makeWrapper
      ];

      installPhase = ''
        runHook preInstall

        mkdir -p "$out/bin"

        install -Dm755 "$src/${pname}.sh" "$out/bin/${pname}"
        patchShebangs "$out/bin/${pname}"
        wrapProgram "$out/bin/${pname}" \
          --prefix PATH : ${pkgs.lib.makeBinPath buildInputs} \
          ${pkgs.lib.concatMapAttrsStringSep " " (
            n: v: "--set ${pkgs.lib.escapeShellArg n} \"${pkgs.lib.escapeShellArg v}\""
          ) env}

        "$out/bin/${pname}" completion bash > ${pname}.bash
        "$out/bin/${pname}" completion zsh > _${pname}

        installShellCompletion --bash ${pname}.bash
        installShellCompletion --zsh _${pname}

        runHook postInstall
      '';
    };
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
