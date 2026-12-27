{ lib, pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.sbctl
    pkgs.efibootmgr
  ];

  boot.loader = {
    grub.enable = false;
    systemd-boot.enable = lib.mkForce true;
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };

  boot.lanzaboote = {
    enable = false;
    pkiBundle = "/var/lib/sbctl";
  };
}
