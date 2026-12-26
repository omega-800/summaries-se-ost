{
  fetchurl,
  stdenv,
}:
let
  version = "0.4.0-rc2"; # UwU <3
  pname = "shiroa";
in
stdenv.mkDerivation {
  inherit version pname;
  src = fetchurl {
    url = "https://github.com/Myriad-Dreamin/${pname}/releases/download/v${version}/shiroa-x86_64-unknown-linux-gnu.tar.gz";
    sha256 = "sha256-NjdYpnR+6s22OGNNzO4Xe7nMjS6DAbxuwdSPokF5Lw8=";
  };
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;
  unpackPhase = ''
    tar -xzf "$src"
  '';
  installPhase = ''
    mkdir -p "$out/bin"
    file="$(find . -type f -name ${pname} -exec grep -rIL . "{}" \;)"
    if [ -e "$file" ]; then
      cp "$file" "$out/bin"
    else
      printf "no binary found"
      exit 1
    fi
  '';
}
