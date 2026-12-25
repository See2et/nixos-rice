# Darwin host wiring
# GUARDRAILS:
# - Host file should only wire modules and identity
# - Darwin-specific logic belongs in modules/darwin/

{
  inputs,
  darwinUser,
  ...
}:

{
  imports = [
    ../../modules/darwin
    inputs.nix-homebrew.darwinModules.nix-homebrew
  ];

  users.users.${darwinUser.name}.home = darwinUser.home;
  system.primaryUser = darwinUser.name;

  system.stateVersion = 6;
}
