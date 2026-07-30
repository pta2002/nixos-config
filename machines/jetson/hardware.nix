{ pkgs, ... }:
{
  # hardware.nvidia-container-toolkit.enable = true;

  hardware.nvidia-jetpack = {
    enable = false;
    som = "orin-nano";
    carrierBoard = "devkit";
    super = true;
    configureCuda = false;
    majorVersion = "7";
  };

  boot.supportedFilesystems = [
    "btrfs"
    "vfat"
  ];
  boot.loader.systemd-boot.enable = true;

  swapDevices = [
    {
      device = "/swap/swapfile";
      options = [ "discard" ];
    }
  ];

  nixpkgs.hostPlatform = "aarch64-linux";

  networking.hostName = "jetson";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Lisbon";
  i18n.defaultLocale = "en_US.UTF-8";

  environment.systemPackages = with pkgs; [
    git
    htop
  ];
  system.stateVersion = "25.05";
}
