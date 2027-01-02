{
  description = "typst development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    tanki = {
      url = "github:omega-800/tanki";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cntopo = {
      url = "github:omega-800/cntopo-typ";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mltyp = {
      url = "github:omega-800/mltyp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pt3d = {
      url = "github:omega-800/pt3d/dev";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pre-commit-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      tanki,
      pre-commit-hooks,
      treefmt-nix,
      self,
      ...
    }:
    let
      systems = nixpkgs.lib.platforms.unix;
      eachSystem =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              config = { };
              overlays = [
                # tanki.overlays.typst-mathml
                tanki.overlays.tanki
                self.overlays.shiroa
              ];
            }
          )
        );
      getSystem = pkgs: pkgs.stdenv.hostPlatform.system;
      treefmt = eachSystem (
        pkgs:
        treefmt-nix.lib.evalModule pkgs (_: {
          projectRootFile = "flake.nix";
          programs = {
            typstyle.enable = true;
            # markdown
            mdformat.enable = true;
            # nix
            nixfmt.enable = true;
            statix.enable = true;
            # TODO: plantuml
          };
          settings.formatter.typstyle = {
            wrapText = true;
            lineWidth = 80;
          };
        })
      );
    in
    {
      devShells = eachSystem (
        pkgs:
        let
          inherit (self.checks.${getSystem pkgs}) pre-commit-check;
          ds =
            full:
            pkgs.mkShellNoCC {
              buildInputs = pre-commit-check.enabledPackages;
              shellHook = pre-commit-check.shellHook + ''
                unset SOURCE_DATE_EPOCH

                # AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA

                # export TYP_PKG=${self.packages.${getSystem pkgs}.typ}

                # export FPATH="''${TYP_PKG}/share/zsh/site-functions''${FPATH:+:$FPATH}"

                # fpath=("$TYP_PKG/share/zsh/site-functions" $fpath)
                # autoload -Uz compinit
                # compinit -i

                # source "''${TYP_PKG}/share/bash-completion/completions/typ.bash"

                # autoload -Uz bashcompinit
                # bashcompinit
                # source "$TYP_PKG/share/bash-completion/completions/typ.bash"
              '';
              packages = [
                # merged: https://github.com/typst/typst/pull/7436
                # pkgs.typst-mathml
                pkgs.typst
                pkgs.tanki-rs
                pkgs.typstyle
              ]
              ++ (pkgs.lib.optionals full (builtins.attrValues self.packages.${getSystem pkgs}));
            }
            // (import ./lib/nix/env.nix self pkgs);
        in
        {
          full = ds false;
          default = ds true;
        }
      );

      overlays =
        let
          shiroa = _: prev: {
            # TODO: should only be for x86 as long as not compiled per arch
            inherit (self.packages.${getSystem prev}) shiroa;
          };
        in
        {
          inherit shiroa;
          default = shiroa;
        };

      packages = nixpkgs.lib.foldr nixpkgs.lib.recursiveUpdate { } [
        (eachSystem (import ./lib/nix/packages.nix self))

        {
          x86_64-linux =
            let
              pkgs = import nixpkgs {
                system = "x86_64-linux";
                config = { };
                overlays = [ ];
              };
              shiroa-pkg = pkgs.callPackage ./lib/nix/shiroa.nix { };
              shiroa = pkgs.buildFHSEnv {
                name = "shiroa";
                runScript = "${shiroa-pkg}/bin/shiroa";
              };
            in
            {
              inherit shiroa;
              default = shiroa;
              # a wrapper over a wrapper of a wrapper -- nice
              shiroa-wrapped = pkgs.writeShellApplication {
                name = "shiroa";
                text = ''
                  ${
                    pkgs.lib.concatMapAttrsStringSep "\n" (n: v: "export ${n}=\"${v}\"") (
                      import ./lib/nix/env.nix self pkgs
                    )
                  } 
                  ${shiroa}/bin/shiroa "$@"
                '';
              };
            };
        }
      ];

      apps = eachSystem (
        pkgs:
        pkgs.lib.mapAttrs (_: drv: {
          type = "app";
          program = "${drv}${drv.passthru.exePath or "/bin/${drv.pname or drv.name}"}";
        }) self.packages.${getSystem pkgs}
      );

      formatter = eachSystem (pkgs: treefmt.${getSystem pkgs}.config.build.wrapper);

      checks = eachSystem (pkgs: {
        pre-commit-check = pre-commit-hooks.lib.${getSystem pkgs}.run {
          # TODO: filter src
          src = ./.;
          hooks = {
            treefmt = {
              enable = true;
              packageOverrides.treefmt = self.formatter.${getSystem pkgs};
            };
          };
        };
      });
    };
}
