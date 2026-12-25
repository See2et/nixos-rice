{
  imports = [
    ../common
    ../linux
    ./.
  ];

  home.username = "nixos";
  home.homeDirectory = "/home/nixos";
  home.stateVersion = "25.11";
  fonts.fontconfig.enable = true;
  programs.home-manager.enable = true;
}
