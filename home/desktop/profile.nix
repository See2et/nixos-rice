{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../common
    ../linux
    ./.
    ../../hosts/desktop/home-generation-retention.nix
    inputs.niri.homeModules.config
  ];

  home.username = "see2et";
  home.homeDirectory = "/home/see2et";
  home.stateVersion = "25.11";
  fonts.fontconfig.enable = true;
  programs.home-manager.enable = true;

  programs.niri.package = pkgs.niri;

  # Standalone profiles no longer install binaries under /etc/profiles/per-user.
  xdg.desktopEntries = {
    swayimg-visible.exec = lib.mkForce "${config.home.profileDirectory}/bin/swayimg %F";
    zen-url.exec = lib.mkForce "${config.home.profileDirectory}/bin/zen-twilight --name zen-twilight %U";
    figma-url.exec = lib.mkForce "${config.home.profileDirectory}/bin/figma-linux %U";
  };
}
