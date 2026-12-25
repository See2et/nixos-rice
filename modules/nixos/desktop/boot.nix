{ lib, pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.sbctl
    pkgs.efibootmgr
  ];

  boot.loader = {
    grub.enable = false;
    systemd-boot.enable = lib.mkForce false;
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
}
