{ config, inputs, ... }:
let
  t = config.desktop.ui.tokens;
  mkForceAddon = slug: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "force_installed";
  };
in
{
  imports = [
    inputs.zen-browser.homeModules.twilight
  ];

  programs.zen-browser = {
    enable = true;

    # Force-install detox addons via browser policy so impulse-disabling takes a rebuild.
    policies.ExtensionSettings = {
      "uBlock0@raymondhill.net" = mkForceAddon "ublock-origin";
      "myallychou@gmail.com" = mkForceAddon "youtube-recommended-videos"; # Unhook
      "deArrow@ajay.app" = mkForceAddon "dearrow";
      "{5cce4ab5-3d47-41b9-af5e-8203eea05245}" = mkForceAddon "control-panel-for-twitter";
      "leechblockng@proginosko.com" = mkForceAddon "leechblock-ng";
    };

    profiles.default = {
      id = 0;
      path = "default";
      isDefault = true;

      settings = {
        "app.normandy.first_run" = false;
        "browser.aboutwelcome.enabled" = false;
        "browser.startup.firstrunSkipsHomepage" = true;
        "browser.startup.homepage_override.mstone" = "ignore";
        "intl.accept_languages" = "ja,en-US,en";
        "trailhead.firstrun.didSeeAboutWelcome" = true;
        "zen.welcome-screen.seen" = true;
        "ui.systemUsesDarkTheme" = 1;
        "layout.css.prefers-color-scheme.content-override" = 0;

        # Enable userChrome.css and userContent.css.
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;

        # Block video/audio autoplay and desktop notification prompts.
        "media.autoplay.default" = 5;
        "media.autoplay.blocking_policy" = 2;
        "permissions.default.desktop-notification" = 2;

        # Strip algorithmic/sponsored hooks from new tab and URL bar.
        "browser.newtabpage.activity-stream.feeds.topsites" = false;
        "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
        "browser.newtabpage.activity-stream.feeds.snippets" = false;
        "browser.urlbar.suggest.topsites" = false;
        "browser.urlbar.suggest.trending" = false;
        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
      };

      # Align Zen chrome palette with desktop Warm Obsidian Blue tokens.
      userChrome = ''
        :root {
          --zen-primary-color: ${t.colors.accent} !important;
          --zen-main-browser-background: ${t.colors.background} !important;
          --zen-main-browser-background-toolbar: ${t.colors.background} !important;
          --zen-themed-toolbar-bg: ${t.colors.background} !important;
          --toolbar-bgcolor: ${t.colors.background} !important;
          --lwt-accent-color: ${t.colors.background} !important;
          --toolbar-color: ${t.colors.foreground} !important;
          --toolbar-field-background-color: ${t.colors.surface} !important;
          --toolbar-field-focus-background-color: ${t.colors.surfaceElevated} !important;
          --toolbar-field-border-color: ${t.colors.border} !important;
          --toolbar-field-focus-border-color: ${t.colors.accent} !important;
          --toolbar-field-color: ${t.colors.foreground} !important;
          --tab-selected-bgcolor: ${t.colors.surfaceElevated} !important;
          --zen-border-radius: 12px !important;
        }
      '';

      # Desaturate YouTube and X via an overlay so position:fixed layouts do not break
      # and fullscreen video (top-layer) keeps color when intentionally watching.
      userContent = ''
        @-moz-document domain("youtube.com"), domain("youtu.be"), domain("x.com"), domain("twitter.com") {
          html::after {
            content: "";
            position: fixed;
            inset: 0;
            pointer-events: none;
            z-index: 2147483647;
            backdrop-filter: grayscale(100%);
          }
        }
      '';
    };
  };
}
