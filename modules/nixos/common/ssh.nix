{ config, lib, ... }:
let
  warnMissingKey =
    user:
    let
      key = lib.escapeShellArg "${user.home}/.ssh/id_ed25519_personal";
    in
    ''
      if [ ! -f ${key} ]; then
        printf 'WARNING: SSH private key is missing: %s\n' ${key} >&2
        printf 'Place the key there manually, outside Git and the Nix Store. SSH authentication using this key will fail until it is present.\n' >&2
        printf 'Hint (run as the affected user): mkdir -p ~/.ssh && chmod 700 ~/.ssh && ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_personal\n' >&2
      fi
    '';
in
{
  system.activationScripts.warnMissingPersonalSshKeys = {
    deps = [ "users" ];
    supportsDryActivation = true;
    text = lib.concatMapStringsSep "\n" warnMissingKey (
      lib.filter (user: user.isNormalUser) (lib.attrValues config.users.users)
    );
  };
}
