{ ... }:
{
  imports = [
    ./hardware.nix
    ./disks.nix
    ../../modules/roles/happ.nix
  ];

  networking.hostName = "dell";
  services.happ.enable = true;
}
