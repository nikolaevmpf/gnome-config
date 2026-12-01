{ pkgs, ... }:
{
  imports = [
    ./nix.nix
    ./maintenance.nix
    ./network.nix
    ./audio.nix
    ./cleanup.nix
    ./ssh.nix
    ./user.nix
  ];

  time.timeZone = "Europe/Moscow";
  i18n.defaultLocale = "ru_RU.UTF-8";
  console.keyMap = "us";

  zramSwap.enable = true;
  services.fwupd.enable = true;

  # /tmp в RAM: ускоряет сборки и временные файлы, меньше записи на SSD.
  boot.tmp.useTmpfs = true;

  # Убивает самый жирный процесс до того, как система уйдёт в swap-thrashing.
  services.earlyoom.enable = true;

  environment.systemPackages = with pkgs; [
    git
    gh
    vim
    wget
    curl
    pciutils
    usbutils
    nmap
    mc
    gdu
    btop
    duf
  ];

  system.stateVersion = "26.05";
}
