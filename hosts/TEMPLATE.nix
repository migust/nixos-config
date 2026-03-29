{ ... }:

{
  imports = [
    ../common.nix
    ./REPLACE_WITH_GENERATED_HARDWARE.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
}
