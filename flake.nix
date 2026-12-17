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
    typix = {
      url = "github:loqusion/typix";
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
      devShells = eachSystem (pkgs: (import ./lib/nix/typix-lib.nix self pkgs).devShells);

      overlays =
        let
          shiroa = _: prev: {
            # TODO: should only be for x86 as long as not compiled per arch
            inherit (self.packages.${prev.stdenv.hostPlatform.system}) shiroa;
          };
        in
        {
          inherit shiroa;
          default = shiroa;
        };

      packages = nixpkgs.lib.foldr nixpkgs.lib.recursiveUpdate { } [
        (eachSystem (import ./lib/nix/typst-packages.nix self))
        (eachSystem (import ./lib/nix/packages.nix self))

        {
          x86_64-linux =
            let
              pkgs = import nixpkgs {
                system = "x86_64-linux";
                config = { };
                overlays = [ ];
              };
              shiroa-pkg = import ./lib/nix/shiroa.nix pkgs;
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
                  TYPST_PACKAGE_PATH="${
                    import ./lib/nix/typst-deps-unpublished.nix self pkgs
                  }" ${shiroa}/bin/shiroa "$@"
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
        }) self.packages.${pkgs.stdenv.hostPlatform.system}
      );

      formatter = eachSystem (pkgs: treefmt.${pkgs.stdenv.hostPlatform.system}.config.build.wrapper);

      checks = eachSystem (pkgs: {
        pre-commit-check = pre-commit-hooks.lib.${pkgs.stdenv.hostPlatform.system}.run {
          # TODO: filter src
          src = ./.;
          hooks = {
            treefmt = {
              enable = true;
              packageOverrides.treefmt = self.formatter.${pkgs.stdenv.hostPlatform.system};
            };
          };
        };
      });
    };
}
