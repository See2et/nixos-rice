{ ... }:

{
  environment.etc."tmpfiles.d/tmp.conf".text = ''
    q /tmp     1777 root root 3d
    q /var/tmp 1777 root root 30d
  '';

  # Generation retention is owned by hosts/desktop/*generation-retention.nix.
  # GC only removes unreferenced store paths; never delete profile generations here.
  nix.gc = {
    automatic = true;
    dates = "daily";
    persistent = true;
    options = "";
  };

  services.journald.extraConfig = ''
    SystemMaxUse=500M
  '';

  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };
}
