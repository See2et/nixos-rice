# WSL-specific session variables and PATH
# Adds Windows VS Code bin directory to PATH and Windows font discovery
# CRITICAL: Only for WSL, must NOT appear in desktop or darwin
{
  config,
  lib,
  pkgs,
  ...
}:
let
  socket = "${config.home.homeDirectory}/.ssh/wsl2-ssh-agent.sock";
in
{
  systemd.user.services.wsl2-ssh-agent = {
    Unit.Description = "Bridge SSH to the Windows 1Password agent";
    Service = {
      ExecStart = "${lib.getExe pkgs.wsl2-ssh-agent} --foreground --socket=${socket}";
      UMask = "0077";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };

  home.sessionVariables = {
    SSH_AUTH_SOCK = socket;
    TYPST_FONT_PATHS = import ../../shared/typst-font-paths.nix {
      inherit lib config;
      extraPaths = [
        "/run/current-system/sw/share/X11/fonts"
        "/usr/share/fonts"
        "/mnt/c/Windows/Fonts"
      ];
    };
  };

  home.sessionPath = [
    "/mnt/c/Users/See2et/AppData/Local/Programs/Microsoft VS Code/bin"
  ];
}
