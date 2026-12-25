{
  config,
  hostId,
  pkgs,
  ...
}:
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "re";
      runtimeInputs = [ pkgs.git ];
      text = ''
        cd /etc/nixos
        exec ${pkgs.python3}/bin/python3 -I ${./rebuild.py} ${hostId} \
          ${config.programs.home-manager.package}/bin/home-manager "$@"
      '';
    })
  ];
}
