{ t }:
builtins.toJSON {
  dark = {
    name = "see2et Warm Obsidian Blue";
    primary = t.colors.accent;
    primaryText = t.colors.background;
    primaryContainer = "#24345c";
    secondary = t.colors.lavender;
    surface = t.colors.surface;
    surfaceText = t.colors.foreground;
    surfaceVariant = t.colors.surfaceElevated;
    surfaceVariantText = t.colors.foreground;
    surfaceTint = t.colors.accent;
    background = t.colors.background;
    backgroundText = t.colors.foreground;
    outline = t.colors.border;
    surfaceContainerLowest = t.colors.overlay;
    surfaceContainerLow = t.colors.background;
    surfaceContainer = t.colors.surface;
    surfaceContainerHigh = t.colors.surfaceElevated;
    surfaceContainerHighest = t.colors.border;
    error = t.colors.danger;
    warning = t.colors.warning;
    info = t.colors.info;
    matugen_type = "scheme-tonal-spot";
  };
  light = {
    name = "see2et Warm Obsidian Blue Light";
    primary = "#3b6fd8";
    primaryText = "#ffffff";
    primaryContainer = "#d6e2ff";
    secondary = "#b85468";
    surface = "#f7f4f0";
    surfaceText = "#1d1b1a";
    surfaceVariant = "#e6e0d9";
    surfaceVariantText = "#524c47";
    surfaceTint = "#3b6fd8";
    background = "#efeae4";
    backgroundText = "#1d1b1a";
    outline = "#7d746d";
    surfaceContainerLowest = "#ffffff";
    surfaceContainerLow = "#f7f4f0";
    surfaceContainer = "#efeae4";
    surfaceContainerHigh = "#e6e0d9";
    surfaceContainerHighest = "#dbd3ca";
    error = "#ba1a1a";
    warning = "#8a5a00";
    info = "#1f6a8a";
    matugen_type = "scheme-tonal-spot";
  };
}
