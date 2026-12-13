/// Layout breakpoints and sizes shared by every screen.
abstract final class ResponsiveHelper {
  /// From this width the shell uses a navigation rail instead of a bottom bar.
  static const wideBreakpoint = 840.0;

  /// Content never grows wider than this, so lists stay readable on tablets,
  /// desktop and web.
  static const contentMaxWidth = 1100.0;

  /// Target width of one recipe card; the grid fits as many as the width allows.
  static const recipeCardMaxExtent = 230.0;

  static bool isWide(double width) => width >= wideBreakpoint;

  static double horizontalPaddingForWidth(double width) {
    if (width >= 900) return 28;
    if (width >= 600) return 20;
    return 16;
  }
}
