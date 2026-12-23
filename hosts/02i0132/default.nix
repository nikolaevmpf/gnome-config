_: {
  imports = [
    ./hardware.nix
    ./disks.nix
    ../../modules/roles/happ.nix
  ];

  networking.hostName = "02i0132";
  services.happ.enable = true;
}
