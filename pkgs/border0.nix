{ stdenvNoCC, fetchurl }:

stdenvNoCC.mkDerivation {
  pname = "border0";
  version = "latest";

  src = fetchurl {
    url = "https://download.border0.com/linux_amd64/border0";
    hash = "sha256-crjTrzH16LiYKYfOfbHApkq3xZ48SwkdG3+hCGPpcX8=";
  };

  dontUnpack = true;

  installPhase = ''
    install -Dm755 "$src" "$out/bin/border0"
  '';
}
