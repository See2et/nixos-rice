{
  t,
  customThemePath,
  wallpaper,
}:
{
  configVersion = 12;
  currentThemeName = "custom";
  currentThemeCategory = "generic";
  customThemeFile = customThemePath;
  popupTransparency = t.opacity.overlay;
  cornerRadius = t.radii.lg;

  fontFamily = t.typography.uiFont;
  monoFontFamily = t.typography.monoFont;
  fontScale = 1.0;
  iconThemeDark = "Papirus-Dark";
  iconThemeLight = "Papirus";
  iconThemePerMode = true;
  cursorSettings = {
    theme = "Bibata-Modern-Ice";
    size = 24;
    niri = {
      hideWhenTyping = false;
      hideAfterInactiveMs = 0;
    };
    hyprland = {
      hideOnKeyPress = false;
      hideOnTouch = false;
      inactiveTimeout = 0;
    };
    dwl.cursorHideTimeout = 0;
    mango.cursorHideTimeout = 0;
  };

  blurEnabled = false;
  blurForegroundLayers = true;
  blurBorderEnabled = true;
  blurBorderColor = "custom";
  blurBorderCustomColor = t.colors.border;
  blurBorderOpacity = 0.35;
  barElevationEnabled = false;
  gtkThemingEnabled = false;
  qtThemingEnabled = false;
  terminalsAlwaysDark = true;
  runUserMatugenTemplates = false;
  runDmsMatugenTemplates = false;
  matugenTemplateGtk = false;
  matugenTemplateNiri = false;
  matugenTemplateQt5ct = false;
  matugenTemplateQt6ct = false;
  matugenTemplateAlacritty = false;
  matugenTemplateGhostty = false;
  matugenTemplateKitty = false;
  matugenTemplateFoot = false;
  matugenTemplateWezterm = false;
  matugenTemplateDgop = false;

  barConfigs = [
    {
      id = "default";
      name = "Main Bar";
      enabled = true;
      position = 1;
      screenPreferences = [ "all" ];
      showOnLastDisplay = true;
      leftWidgets = [
        "workspaceSwitcher"
      ];
      centerWidgets = [
        "music"
        "clock"
      ];
      rightWidgets = [
        "systemTray"
        "cpuUsage"
        "memUsage"
        "notificationButton"
        "controlCenterButton"
      ];
      spacing = t.spacing.md;
      innerPadding = t.spacing.sm;
      bottomGap = 0;
      shadowIntensity = 0;
      transparency = 0.0;
      widgetTransparency = 0.92;
      squareCorners = false;
      noBackground = false;
      borderEnabled = false;
      borderColor = "outline";
      borderOpacity = 0.35;
      borderThickness = 1;
      widgetOutlineEnabled = true;
      widgetOutlineColor = "outline";
      widgetOutlineOpacity = 0.45;
      widgetOutlineThickness = 1;
      fontScale = 0.92;
      iconScale = 0.92;
      autoHide = false;
      openOnOverview = false;
      visible = true;
      popupGapsAuto = true;
      popupGapsManual = t.spacing.sm;
      useOverlayLayer = false;
      scrollEnabled = true;
      scrollXBehavior = "column";
      scrollYBehavior = "workspace";
    }
  ];
  showLauncherButton = false;
  showWorkspaceSwitcher = true;
  showFocusedWindow = false;
  showWeather = false;
  weatherEnabled = false;
  showMusic = true;
  showClipboard = false;
  showCpuUsage = true;
  showMemUsage = true;
  showCpuTemp = false;
  showGpuTemp = false;
  showSystemTray = true;
  showClock = true;
  showNotificationButton = true;
  showBattery = false;
  showControlCenterButton = true;
  showPrivacyButton = false;
  privacyShowMicIcon = true;
  privacyShowCameraIcon = true;
  privacyShowScreenShareIcon = true;
  showDock = false;
  dockLauncherEnabled = false;

  launcherStyle = "full";
  launcherUseOverlayLayer = true;
  dankLauncherV2Size = "compact";
  dankLauncherV2ShowFooter = false;
  dankLauncherV2ShowSourceBadges = false;
  dankLauncherV2BorderEnabled = true;
  dankLauncherV2BorderThickness = 1;
  dankLauncherV2BorderColor = "outline";
  dankLauncherV2UnloadOnClose = true;
  dankLauncherV2IncludeFilesInAll = false;
  dankLauncherV2IncludeFoldersInAll = false;
  spotlightBarShowModeChips = false;
  spotlightCloseNiriOverview = true;

  controlCenterTileColorMode = "primary";
  controlCenterWidgets = [
    {
      id = "volumeSlider";
      enabled = true;
      width = 100;
    }
    {
      id = "wifi";
      enabled = true;
      width = 50;
    }
    {
      id = "bluetooth";
      enabled = true;
      width = 50;
    }
    {
      id = "audioOutput";
      enabled = true;
      width = 50;
    }
    {
      id = "audioInput";
      enabled = true;
      width = 50;
    }
    {
      id = "nightMode";
      enabled = true;
      width = 50;
    }
    {
      id = "doNotDisturb";
      enabled = true;
      width = 50;
    }
    {
      id = "diskUsage";
      enabled = true;
      width = 100;
    }
  ];
  controlCenterShowNetworkIcon = true;
  controlCenterShowBluetoothIcon = true;
  controlCenterShowAudioIcon = true;
  controlCenterShowAudioPercent = false;
  controlCenterShowVpnIcon = true;
  controlCenterShowBrightnessIcon = false;
  controlCenterShowMicIcon = true;
  controlCenterShowDoNotDisturbIcon = true;

  notificationCompactMode = true;
  notificationOverlayEnabled = false;
  notificationPopupPosition = 0;
  notificationPopupShadowEnabled = true;
  notificationAnimationSpeed = 2;
  notificationShowTimeoutBar = true;
  notificationDedupeEnabled = true;
  notificationHistoryEnabled = true;
  notificationHistoryMaxCount = 100;
  notificationHistoryMaxAgeDays = 7;
  notificationTimeoutLow = 2000;
  notificationTimeoutNormal = 5000;
  notificationTimeoutCritical = 0;

  clipboardClickToPaste = false;
  clipboardEnterToPaste = true;
  clipboardRememberTypeFilter = true;

  lockPamExternallyManaged = true;
  lockPamPath = "/etc/pam.d/dankshell";
  lockScreenShowPowerActions = false;
  lockScreenShowSystemIcons = false;
  lockScreenShowTime = true;
  lockScreenShowDate = true;
  lockScreenShowProfileImage = false;
  lockScreenShowPasswordField = true;
  lockScreenShowMediaPlayer = false;
  lockScreenPowerOffMonitorsOnLock = false;
  lockScreenInactiveColor = t.colors.background;
  lockScreenNotificationMode = 1;
  lockScreenFontFamily = t.typography.uiFont;
  lockScreenWallpaperPath = wallpaper;
  lockScreenWallpaperFillMode = "Fill";
  loginctlLockIntegration = true;
  lockBeforeSuspend = true;
  fadeToLockEnabled = false;
  fadeToLockGracePeriod = 60;
  fadeToDpmsEnabled = true;
  fadeToDpmsGracePeriod = 5;
  acLockTimeout = 0;
  acMonitorTimeout = 0;
  acPostLockMonitorTimeout = 0;
  acSuspendTimeout = 0;
  batteryLockTimeout = 0;
  batteryMonitorTimeout = 0;
  batteryPostLockMonitorTimeout = 0;
  batterySuspendTimeout = 0;

  wallpaperFillMode = "Fill";
  wallpaperBackgroundColorMode = "black";
  osdAlwaysShowValue = true;
  osdVolumeEnabled = true;
  osdMediaVolumeEnabled = true;
  osdMediaPlaybackEnabled = false;
  osdBrightnessEnabled = true;
  osdMicMuteEnabled = true;
  osdAudioOutputEnabled = true;

  powerActionConfirm = true;
  updaterHideWidget = true;
  updaterCheckOnStart = false;
}
