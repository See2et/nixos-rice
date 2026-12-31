{ config, lib, ... }:
{
  imports = [
    ./dank-material-shell.nix
    ./niri.nix
    ./ui-tokens.nix
    ./android.nix
    ./packages.nix
    ./herdr.nix
    ./bb.nix
    ./miloa-management.nix
    ./lazydocker.nix
    ./obs.nix
    ./voxtype.nix
    ./vr
    ./zen-browser.nix
    ./xdg.nix
    ./theme.nix
    ./storage-notification.nix
    ./rust-storage.nix
  ];

  options.programs.niri.enable = lib.mkEnableOption "niri";

  config = {
    home.sessionVariables.SSH_AUTH_SOCK = "${config.home.homeDirectory}/.1password/agent.sock";
    programs.niri.enable = true;

    programs.alacritty = {
      enable = true;
      settings = {
        font = {
          normal.family = "FiraCode Nerd Font Mono";
          bold.family = "FiraCode Nerd Font Mono";
          italic.family = "FiraCode Nerd Font Mono";
          bold_italic.family = "FiraCode Nerd Font Mono";
        };
        window.opacity = 0.9;
        window.padding.x = 2;
        colors.transparent_background_colors = true;
        colors.draw_bold_text_with_bright_colors = false;
        colors.primary.foreground = "#bac2de";
        colors.primary.bright_foreground = "#bac2de";
        colors.normal.white = "#aeb7d6";
        colors.bright.white = "#9aa4c6";
      };
    };

  };
}
