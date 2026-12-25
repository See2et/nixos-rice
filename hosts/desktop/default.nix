# Desktop Host Configuration
# This module is desktop-specific and should only be imported in the desktop host configuration.
#
# GUARDRAILS:
# - MUST NOT import modules/nixos/wsl, home/wsl, or nixos-wsl
# - MUST NOT set wsl.* options
# - MUST NOT reintroduce a root-level home.nix monolith

{
  inputs,
  dmsPackage,
  ...
}:

{
  extraSpecialArgs = { inherit dmsPackage; };
  nixosModule.imports = [
    # Shared baseline (nix.settings, shell, gpg)
    ../../modules/nixos/common
    # Keep generation retention local to this storage-constrained host.
    ./generation-retention.nix
    # Desktop-only system domains (boot/display/gpu/audio/vr/firewall)
    ../../modules/nixos/desktop
    # Include the results of the hardware scan.
    ../../hardware-configuration.nix
    inputs.niri.nixosModules.niri
    inputs.nixpkgs-xr.nixosModules.nixpkgs-xr
    inputs.lanzaboote.nixosModules.lanzaboote
  ];
}
