{ config, lib, ... }:
let
  t = config.desktop.ui.tokens;
in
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
    programs.niri.enable = true;

    home.sessionVariables.SSH_AUTH_SOCK = "${config.home.homeDirectory}/.1password/agent.sock";

    programs.ssh.settings."*" = lib.mkForce {
      IdentityAgent = "~/.1password/agent.sock";
    };

    programs.alacritty = {
      enable = true;
      settings = {
        font = {
          normal.family = "FiraCode Nerd Font Mono";
          bold.family = "FiraCode Nerd Font Mono";
          italic.family = "FiraCode Nerd Font Mono";
          bold_italic.family = "FiraCode Nerd Font Mono";
        };
        window = {
          opacity = 0.9;
          padding = {
            x = 10;
            y = 8;
          };
        };
        colors = {
          transparent_background_colors = true;
          draw_bold_text_with_bright_colors = false;
          primary = {
            background = t.colors.background;
            foreground = t.colors.foreground;
            bright_foreground = "#fbf8f4";
          };
          cursor = {
            text = t.colors.background;
            cursor = t.colors.accent;
          };
          selection = {
            text = t.colors.foreground;
            background = "#24345c";
          };
          normal = {
            black = t.colors.surface;
            red = t.colors.danger;
            green = t.colors.success;
            yellow = t.colors.warning;
            blue = t.colors.accent;
            magenta = t.colors.lavender;
            cyan = t.colors.info;
            white = "#d9d1c7";
          };
          bright = {
            black = t.colors.muted;
            red = "#ff8a93";
            green = "#9ae8da";
            yellow = "#f5cf8f";
            blue = "#a9c3ff";
            magenta = "#f7b0be";
            cyan = "#b4ecff";
            white = "#fbf8f4";
          };
        };
      };
    };

  };
}
