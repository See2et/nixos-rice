{ pkgs, ... }:

let
  sunshinePort = 47989;
in
{
  services.sunshine = {
    enable = true;
    package = pkgs.sunshine.override { cudaSupport = true; };
    autoStart = true;
    capSysAdmin = false;
    openFirewall = false;

    settings = {
      port = sunshinePort;
      capture = "wlr";
      encoder = "nvenc";
      system_tray = "disabled";
      upnp = "disabled";
      origin_web_ui_allowed = "pc";
    };

    applications.apps = [
      {
        name = "Desktop";
        image-path = "desktop.png";
      }
    ];
  };

  systemd.user.services.sunshine.environment.LD_LIBRARY_PATH = "/run/opengl-driver/lib";

  # Keep Linux ephemeral ports from colliding with Sunshine's fixed TCP/UDP ports.
  boot.kernel.sysctl."net.ipv4.ip_local_reserved_ports" =
    "${toString (sunshinePort - 5)}-${toString (sunshinePort + 21)}";

  networking.firewall.interfaces."tailscale0" = {
    allowedTCPPorts = [
      (sunshinePort - 5)
      sunshinePort
      (sunshinePort + 21)
    ];
    allowedUDPPorts = [
      (sunshinePort + 9)
      (sunshinePort + 10)
      (sunshinePort + 11)
      (sunshinePort + 13)
      (sunshinePort + 21)
    ];
  };

  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };
}
