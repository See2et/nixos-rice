{
  config,
  pkgs,
  ...
}:
{
  xdg = {
    # Expose standalone HM D-Bus services where user dbus-broker discovers them.
    dataFile = {
      "dbus-1/services/org.gnome.Loupe.service".source =
        "${pkgs.loupe}/share/dbus-1/services/org.gnome.Loupe.service";
      "dbus-1/services/org.gnome.Showtime.service".source =
        "${pkgs.showtime}/share/dbus-1/services/org.gnome.Showtime.service";
      "dbus-1/services/org.gnome.Nautilus.service".source =
        "${pkgs.nautilus}/share/dbus-1/services/org.gnome.Nautilus.service";
      "dbus-1/services/org.gnome.NautilusPreviewer.service".source =
        "${pkgs.sushi}/share/dbus-1/services/org.gnome.NautilusPreviewer.service";
    };

    mimeApps = {
      enable = true;
      associations.added = {
        "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
        "application/zip" = [ "org.gnome.Nautilus.desktop" ];
        "application/x-zip" = [ "org.gnome.Nautilus.desktop" ];
        "application/x-zip-compressed" = [ "org.gnome.Nautilus.desktop" ];
        "multipart/x-zip" = [ "org.gnome.Nautilus.desktop" ];
        "image/avif" = [ "org.gnome.Loupe.desktop" ];
        "image/gif" = [ "org.gnome.Loupe.desktop" ];
        "image/jpeg" = [ "org.gnome.Loupe.desktop" ];
        "image/png" = [ "org.gnome.Loupe.desktop" ];
        "image/svg+xml" = [ "org.gnome.Loupe.desktop" ];
        "image/webp" = [ "org.gnome.Loupe.desktop" ];
        "video/mp4" = [ "org.gnome.Showtime.desktop" ];
        "video/quicktime" = [ "org.gnome.Showtime.desktop" ];
        "video/webm" = [ "org.gnome.Showtime.desktop" ];
        "video/x-matroska" = [ "org.gnome.Showtime.desktop" ];
        "application/xhtml+xml" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "text/html" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "x-scheme-handler/about" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "x-scheme-handler/figma" = [
          "figma-url.desktop"
        ];
        "x-scheme-handler/http" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "x-scheme-handler/https" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "x-scheme-handler/steam" = [
          "steam.desktop"
        ];
        "x-scheme-handler/steamlink" = [
          "steam.desktop"
        ];
        "x-scheme-handler/unknown" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
      };
      defaultApplications = {
        "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
        "application/zip" = [ "org.gnome.Nautilus.desktop" ];
        "application/x-zip" = [ "org.gnome.Nautilus.desktop" ];
        "application/x-zip-compressed" = [ "org.gnome.Nautilus.desktop" ];
        "multipart/x-zip" = [ "org.gnome.Nautilus.desktop" ];
        "image/avif" = [ "org.gnome.Loupe.desktop" ];
        "image/gif" = [ "org.gnome.Loupe.desktop" ];
        "image/jpeg" = [ "org.gnome.Loupe.desktop" ];
        "image/png" = [ "org.gnome.Loupe.desktop" ];
        "image/svg+xml" = [ "org.gnome.Loupe.desktop" ];
        "image/webp" = [ "org.gnome.Loupe.desktop" ];
        "video/mp4" = [ "org.gnome.Showtime.desktop" ];
        "video/quicktime" = [ "org.gnome.Showtime.desktop" ];
        "video/webm" = [ "org.gnome.Showtime.desktop" ];
        "video/x-matroska" = [ "org.gnome.Showtime.desktop" ];
        "application/xhtml+xml" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "text/html" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "x-scheme-handler/about" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "x-scheme-handler/figma" = [
          "figma-url.desktop"
        ];
        "x-scheme-handler/http" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "x-scheme-handler/https" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
        "x-scheme-handler/steam" = [
          "steam.desktop"
        ];
        "x-scheme-handler/slack" = [
          "slack.desktop"
        ];
        "x-scheme-handler/steamlink" = [
          "steam.desktop"
        ];
        "x-scheme-handler/unknown" = [
          "zen-twilight.desktop"
          "zen-url.desktop"
        ];
      };
    };

    desktopEntries = {
      zen-url = {
        name = "Zen Browser URL Handler";
        genericName = "Web Browser";
        exec = "/etc/profiles/per-user/${config.home.username}/bin/zen-twilight --name zen-twilight %U";
        terminal = false;
        type = "Application";
        icon = "zen-twilight";
        categories = [
          "Network"
          "WebBrowser"
        ];
        mimeType = [
          "application/xhtml+xml"
          "text/html"
          "x-scheme-handler/about"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
          "x-scheme-handler/unknown"
        ];
        startupNotify = true;
      };

      figma-url = {
        name = "Figma URL Handler";
        genericName = "Design Tool";
        exec = "/etc/profiles/per-user/${config.home.username}/bin/figma-linux %U";
        terminal = false;
        type = "Application";
        icon = "figma-linux";
        categories = [
          "Graphics"
        ];
        mimeType = [
          "x-scheme-handler/figma"
        ];
        startupNotify = true;
      };

    };

  };
}
