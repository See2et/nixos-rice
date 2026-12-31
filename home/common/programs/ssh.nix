{ config, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    # Git clients may launch outside a login shell. Quote the macOS path.
    settings."github.com" = {
      IdentityAgent = ''"${config.home.sessionVariables.SSH_AUTH_SOCK}"'';
      IdentityFile = "none";
    };
    settings."* !github.com".IdentityFile = "~/.ssh/id_ed25519_personal";
  };
}
