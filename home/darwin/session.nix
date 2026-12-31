# Darwin-specific session variables
{ config, lib, ... }:
{
  home.sessionVariables = {
    SSH_AUTH_SOCK = "${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock";
    TYPST_FONT_PATHS = import ../../shared/typst-font-paths.nix {
      inherit lib config;
      extraPaths = [
        "/System/Library/Fonts"
        "/Library/Fonts"
        "${config.home.homeDirectory}/Library/Fonts"
      ];
    };
  };
}
