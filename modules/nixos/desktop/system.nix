{ lib, pkgs, ... }:

{
  # Prefer IPv4 over IPv6 so YouTube/yt-dlp (including VRChat video players) avoids IPv6 bot blocks.
  environment.etc."gai.conf".text = lib.mkAfter ''
    precedence ::ffff:0:0/96  100
  '';

  networking.networkmanager = {
    enable = true;
    dispatcherScripts = [
      {
        type = "pre-up";
        source = pkgs.writeShellScript "desktop-disable-eee" ''
          # Avoid intermittent RTL8125B link drops; leave other interfaces untouched.
          if [ "$1" = "enp12s0" ] && [ "$2" = "pre-up" ]; then
            exec ${pkgs.ethtool}/bin/ethtool --set-eee "$1" eee off
          fi
        '';
      }
    ];
  };

  time.timeZone = "Asia/Tokyo";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      fcitx5-skk
      fcitx5-hangul
    ];
    fcitx5.settings.addons.skk = {
      globalSection = {
        InitialInputMode = "Latin";
      };
    };
  };

  console.useXkbConfig = true;
  services.xserver.xkb.layout = "jp";

  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main = {
        capslock = "layer(control)";
        "C-h" = "backspace";
      };
      settings.control = {
        h = "backspace";
      };
    };
  };

  users.users.see2et = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "kvm"
      "realtime"
      "video"
      "input"
    ];
  };

  programs.firefox.enable = true;

  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "see2et" ];
  };

  security.polkit.enable = true;

  programs.xfconf.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.tumbler.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    neovim
    git
    wget
    alacritty
    wl-clipboard
    wl-clipboard-x11
    xdg-desktop-portal-gnome
    xdg-desktop-portal-gtk
    xwayland-satellite
    skkDictionaries.l
    skkDictionaries.jinmei
    skkDictionaries.geo
    (ffmpeg-full.override { withUnfree = true; })
    vulkan-tools
    libva-utils
    usbutils
  ];

  services.pcscd.enable = true;
  services.udev.enable = true;
  services.udev.packages = [ pkgs.yubikey-personalization ];

  system.stateVersion = "25.11";
}
