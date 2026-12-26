pkgs:
# TODO: check out "@preview/symbolica:0.1.0"
let
  deps = [
    {
      name = "suiji";
      version = "0.5.1";
      hash = "sha256-aEur7Xo8GBmGjfgKQynKuiI1nusJKXzboLdo8vTNUjI=";
    }
    # fletcher
    {
      name = "fletcher";
      version = "0.5.8";
      hash = "sha256-kKVp5WN/EbHEz2GCTkr8i8DRiAdqlr4R7EW6drElgWk=";
    }
    {
      name = "oxifmt";
      version = "0.2.1";
      hash = "sha256-8PNPa9TGFybMZ1uuJwb5ET0WGIInmIgg8h24BmdfxlU=";
    }
    # muchpdf
    {
      name = "muchpdf";
      version = "0.1.2";
      hash = "sha256-dZTw44SVRqAM7QsncwBFSV/W8QY15cnl211ZXV35RPU=";
    }
    # chronos
    {
      name = "chronos";
      version = "0.2.1";
      hash = "sha256-r/YGfWHJuVwI5PkqNLkCFAxjaQx0rHaIoaJeU7B+ffs=";
    }
    {
      name = "cetz";
      version = "0.3.4";
      hash = "sha256-5w3UYRUSdi4hCvAjrp9HslzrUw7BhgDdeCiDRHGvqd4=";
    }
    # lilaq
    {
      name = "lilaq";
      version = "0.6.0";
      hash = "sha256-WMjjfuAOmhZ9A0S3q9qHHl8yQIvZUtrwec+ldOoXGBA=";
    }
    {
      # bruh why does rendering an arrow require 3 dependencies smh
      name = "tiptoe";
      version = "0.4.0";
      hash = "sha256-awwCPfRXnAaUZ5w3NKt4K22JXzM4QRhTNGoNqrCoB8Q=";
    }
    {
      name = "elembic";
      version = "1.1.1";
      hash = "sha256-BTcQrydTohV0WCi7ep4EEON8QABOzv2RxL8GeoTrzFk=";
    }
    {
      name = "zero";
      version = "0.6.1";
      hash = "sha256-aBYoozFFknJcZvT3ZC3YQXmZchEPNiMeEp/YrS51+Qo=";
    }
    # {
    #   name = "tiptoe";
    #   version = "0.3.1";
    #   hash = "sha256-uYR9IS2DbfKDJQ36+yPSdRiQtwIAcUedMZfnDA8aCmU=";
    # }
    # wtf lilaq which version are you using now
    {
      name = "komet";
      version = "0.2.0";
      hash = "sha256-zHcq9stJuhjjESDciuD11bSbv/ka4REjeFPJIOnQdyQ=";
    }
    {
      name = "komet";
      version = "0.1.0";
      hash = "sha256-z4n4iUGNg1VZ4bfGvKCmyME/diaDddz87uCxF8preOI=";
    }
    # plotsy-3d
    {
      name = "cetz";
      version = "0.5.2";
      hash = "sha256-wttZ+L+VPlTLGKPN/exYXozRjMNdXLShhYVTQt4KV/E=";
    }
    {
      name = "oxifmt";
      version = "1.0.0";
      hash = "sha256-edTDK5F2xFYWypGpR0dWxwM7IiBd8hKGQ0KArkbpHvI=";
    }
    # finite
    {
      name = "finite";
      version = "0.5.0";
      hash = "sha256-MccfK+c696n3Wz13uxt70gr4T0CHrDYSrM/5LburgDc=";
    }
    {
      name = "t4t";
      version = "0.4.3";
      hash = "sha256-xQDGfFTLPHeRKIwr1032nYsAl83JA+9IometWpPcN0k=";
    }
    # shiroa
    {
      name = "shiroa";
      version = "0.4.0";
      hash = "sha256-Og0evdHAe9AomN042oIAXc+Rdw8ct4B2X8uHWocnxAc=";
    }
    {
      name = "based";
      version = "0.2.0";
      hash = "sha256-qSiPJL4K7BRypQdgLQagn0Qs5/qenjpeWUSpHOxaJDE=";
    }
    # wrap-it
    {
      name = "wrap-it";
      version = "0.1.1";
      hash = "sha256-XUo7cbJVlgxVuf2nu2ps1WFnejtcr/VEDt1igB6ggsQ=";
    }
    # curryst
    {
      name = "curryst";
      version = "0.6.0";
      hash = "sha256-5t606BzJbL/yj14CwRtvnG8/V+XyFEpWTZ6KGHuJM5I=";
    }
    # quill
    {
      name = "quill";
      version = "0.8.0";
      hash = "sha256-kNsOUCiLJtSoop+RqWSHpgOJsIMykj3a9HUpeUEgYRk=";
    }
    # codly
    {
      name = "codly";
      version = "2.0.0";
      hash = "sha256-CNnmEauC3FtCaRwaOZWjU45b0fuV/8ftmLBb7SQW+fo=";
    }
    # fletcher 6
    {
      name = "fletcher";
      version = "0.6.0";
      hash = "sha256-SfkInBJsTDDvTzymWJUb9YmyIVQwh7i4Q4NEs0ypEfg=";
    }
    # zero
    {
      name = "zero";
      version = "0.7.1";
      hash = "sha256-j70UhNUiFlo/rl5OwRb6Ex5eConZwE3LllZF0kj5WI4=";
    }
  ];
  # https://github.com/loqusion/typix/blob/main/lib/fetchTypstPackages.nix
  fetchTypstPackage =
    {
      name,
      version,
      hash,
    }:
    let
      tarball = pkgs.fetchurl {
        url = "https://packages.typst.org/preview/${name}-${version}.tar.gz";
        inherit hash;
        downloadToTemp = true;
        postFetch = ''
          pushd $(mktemp -d)
          mkdir extracted
          tar -xzf $downloadedFile -C extracted
          tar --owner=0 --group=0 --numeric-owner --format=gnu \
            --sort=name --mtime="@1" -czf extracted.tar.gz -C extracted .
          mv ./extracted.tar.gz $out
          popd
        '';
      };
      packageSubdir = "preview/${name}/${version}";
    in
    pkgs.runCommand "fetch-typst-package-preview-${name}-${version}" { } ''
      mkdir -p $out/${packageSubdir}
      tar -xzf ${tarball} -C $out/${packageSubdir}
    '';
in
pkgs.lib.escapeShellArg "${pkgs.symlinkJoin {
  name = "typst-packages";
  paths = map fetchTypstPackage deps;
}}"
