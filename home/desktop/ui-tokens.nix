{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.desktop.ui.tokens = {
    colors = mkOption {
      type = types.attrsOf types.str;
      description = "Shared desktop color tokens.";
    };

    typography = mkOption {
      type = types.attrsOf (
        types.oneOf [
          types.str
          types.int
          (types.attrsOf types.int)
        ]
      );
      description = "Shared desktop typography tokens.";
    };

    radii = mkOption {
      type = types.attrsOf types.int;
      description = "Shared desktop corner radius tokens.";
    };

    spacing = mkOption {
      type = types.attrsOf types.int;
      description = "Shared desktop spacing tokens.";
    };

    opacity = mkOption {
      type = types.attrsOf types.float;
      description = "Shared desktop opacity tokens.";
    };

    blur = mkOption {
      type = types.attrsOf types.int;
      description = "Shared desktop blur tokens.";
    };

    sizes = mkOption {
      type = types.attrsOf types.int;
      description = "Shared desktop component size tokens.";
    };
  };

  config.desktop.ui.tokens = {
    colors = {
      background = "#141312";
      surface = "#1d1b1a";
      surfaceElevated = "#262321";
      foreground = "#f2ece4";
      muted = "#736b65";
      border = "#3a3532";
      accent = "#7aa2f7";
      danger = "#f36d78";
      success = "#73daca";
      warning = "#e8b86d";
      info = "#89ddff";
      lavender = "#f08c9e";
      overlay = "#0e0d0c";
      transparent = "#00000000";
    };

    typography = {
      uiFont = "Inter";
      monoFont = "FiraCode Nerd Font";
      family = ''"Inter", "Harano Aji Gothic", "Noto Sans CJK JP", "Noto Sans CJK SC", "Noto Color Emoji", sans-serif'';
      iconFamily = ''"Inter", "Symbols Nerd Font Mono", "Noto Color Emoji", sans-serif'';
      monoFamily = ''"FiraCode Nerd Font", "Noto Sans CJK JP", "Noto Sans CJK SC", monospace'';
      size = {
        sm = 12;
        md = 13;
        lg = 15;
      };
    };

    radii = {
      sm = 4;
      md = 8;
      lg = 14;
      pill = 999;
    };

    spacing = {
      xs = 2;
      sm = 4;
      md = 6;
      lg = 8;
      xl = 10;
      xxl = 12;
      xxxl = 16;
    };

    opacity = {
      panel = 0.90;
      overlay = 0.92;
      dim = 0.35;
    };

    blur = {
      panel = 10;
      overlay = 18;
    };

    sizes = {
      barHeight = 34;
      barLogo = 20;
      trayIcon = 16;
      privacyIcon = 12;
      lockIndicatorRadius = 100;
      lockIndicatorThickness = 4;
    };
  };
}
