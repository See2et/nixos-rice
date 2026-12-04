{ pkgs, ... }:
{
  systemd.services.bb-tailnet = {
    description = "Private bb HTTPS route through Tailscale Serve";
    wantedBy = [ "multi-user.target" ];
    wants = [
      "tailscaled.service"
      "network-online.target"
    ];
    after = [
      "tailscaled.service"
      "network-online.target"
    ];
    unitConfig = {
      # Keep retrying across prolonged Tailscale NeedsLogin/network outages.
      StartLimitIntervalSec = 0;
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.python3}/bin/python3 ${./scripts/bb-tailnet.py} ${pkgs.tailscale}/bin/tailscale";
      # Serve persists its mapping. Never reset Serve or remove other services' routes.
      Restart = "on-failure";
      RestartSec = 30;
      TimeoutStartSec = 60;
    };
  };
}
