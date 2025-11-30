import 'package:flutter/material.dart';

/// Design system dimensions for Krishna AI
/// Includes padding, margins, spacing, sizes, and layout constants
class AppDimensions {
  AppDimensions._();

  // ========== SPACING SCALE ==========
  // Based on 4px base unit for consistent spacing
  static const double space0 = 0.0;
  static const double space2 = 2.0;
  static const double space4 = 4.0;
  static const double space6 = 6.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space28 = 28.0;
  static const double space32 = 32.0;
  static const double space36 = 36.0;
  static const double space40 = 40.0;
  static const double space48 = 48.0;
  static const double space56 = 56.0;
  static const double space64 = 64.0;
  static const double space72 = 72.0;
  static const double space80 = 80.0;
  static const double space96 = 96.0;

  // ========== PADDING ==========
  // Screen Edge Padding
  static const double paddingScreenHorizontal = 16.0;
  static const double paddingScreenVertical = 16.0;
  static const EdgeInsets paddingScreen = EdgeInsets.all(16.0);
  static const EdgeInsets paddingScreenHorizontalOnly = EdgeInsets.symmetric(horizontal: 16.0);
  static const EdgeInsets paddingScreenVerticalOnly = EdgeInsets.symmetric(vertical: 16.0);

  // Content Padding
  static const EdgeInsets paddingTiny = EdgeInsets.all(4.0);
  static const EdgeInsets paddingSmall = EdgeInsets.all(8.0);
  static const EdgeInsets paddingMedium = EdgeInsets.all(16.0);
  static const EdgeInsets paddingLarge = EdgeInsets.all(24.0);
  static const EdgeInsets paddingXLarge = EdgeInsets.all(32.0);

  // Horizontal Padding
  static const EdgeInsets paddingHorizontalTiny = EdgeInsets.symmetric(horizontal: 4.0);
  static const EdgeInsets paddingHorizontalSmall = EdgeInsets.symmetric(horizontal: 8.0);
  static const EdgeInsets paddingHorizontalMedium = EdgeInsets.symmetric(horizontal: 16.0);
  static const EdgeInsets paddingHorizontalLarge = EdgeInsets.symmetric(horizontal: 24.0);
  static const EdgeInsets paddingHorizontalXLarge = EdgeInsets.symmetric(horizontal: 32.0);

  // Vertical Padding
  static const EdgeInsets paddingVerticalTiny = EdgeInsets.symmetric(vertical: 4.0);
  static const EdgeInsets paddingVerticalSmall = EdgeInsets.symmetric(vertical: 8.0);
  static const EdgeInsets paddingVerticalMedium = EdgeInsets.symmetric(vertical: 16.0);
  static const EdgeInsets paddingVerticalLarge = EdgeInsets.symmetric(vertical: 24.0);
  static const EdgeInsets paddingVerticalXLarge = EdgeInsets.symmetric(vertical: 32.0);

  // Button Padding
  static const EdgeInsets paddingButtonSmall = EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0);
  static const EdgeInsets paddingButtonMedium = EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0);
  static const EdgeInsets paddingButtonLarge = EdgeInsets.symmetric(horizontal: 24.0, vertical: 14.0);

  // Card Padding
  static const EdgeInsets paddingCard = EdgeInsets.all(16.0);
  static const EdgeInsets paddingCardSmall = EdgeInsets.all(12.0);
  static const EdgeInsets paddingCardLarge = EdgeInsets.all(20.0);

  // Chat Specific Padding
  static const EdgeInsets paddingChatMessage = EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);
  static const EdgeInsets paddingChatBubble = EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0);
  static const EdgeInsets paddingChatInput = EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);

  // ========== MARGINS ==========
  static const EdgeInsets marginTiny = EdgeInsets.all(4.0);
  static const EdgeInsets marginSmall = EdgeInsets.all(8.0);
  static const EdgeInsets marginMedium = EdgeInsets.all(16.0);
  static const EdgeInsets marginLarge = EdgeInsets.all(24.0);
  static const EdgeInsets marginXLarge = EdgeInsets.all(32.0);

  // Horizontal Margins
  static const EdgeInsets marginHorizontalTiny = EdgeInsets.symmetric(horizontal: 4.0);
  static const EdgeInsets marginHorizontalSmall = EdgeInsets.symmetric(horizontal: 8.0);
  static const EdgeInsets marginHorizontalMedium = EdgeInsets.symmetric(horizontal: 16.0);
  static const EdgeInsets marginHorizontalLarge = EdgeInsets.symmetric(horizontal: 24.0);

  // Vertical Margins
  static const EdgeInsets marginVerticalTiny = EdgeInsets.symmetric(vertical: 4.0);
  static const EdgeInsets marginVerticalSmall = EdgeInsets.symmetric(vertical: 8.0);
  static const EdgeInsets marginVerticalMedium = EdgeInsets.symmetric(vertical: 16.0);
  static const EdgeInsets marginVerticalLarge = EdgeInsets.symmetric(vertical: 24.0);

  // ========== BORDER RADIUS ==========
  static const double radiusNone = 0.0;
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;
  static const double radiusXLarge = 16.0;
  static const double radiusXXLarge = 24.0;
  static const double radiusCircular = 999.0;

  // BorderRadius Objects
  static const BorderRadius borderRadiusNone = BorderRadius.zero;
  static const BorderRadius borderRadiusSmall = BorderRadius.all(Radius.circular(4.0));
  static const BorderRadius borderRadiusMedium = BorderRadius.all(Radius.circular(8.0));
  static const BorderRadius borderRadiusLarge = BorderRadius.all(Radius.circular(12.0));
  static const BorderRadius borderRadiusXLarge = BorderRadius.all(Radius.circular(16.0));
  static const BorderRadius borderRadiusXXLarge = BorderRadius.all(Radius.circular(24.0));
  static const BorderRadius borderRadiusCircular = BorderRadius.all(Radius.circular(999.0));

  // Chat Specific Border Radius
  static const BorderRadius borderRadiusChatUser = BorderRadius.only(
    topLeft: Radius.circular(16.0),
    topRight: Radius.circular(16.0),
    bottomLeft: Radius.circular(16.0),
    bottomRight: Radius.circular(4.0),
  );

  static const BorderRadius borderRadiusChatAi = BorderRadius.only(
    topLeft: Radius.circular(16.0),
    topRight: Radius.circular(16.0),
    bottomLeft: Radius.circular(4.0),
    bottomRight: Radius.circular(16.0),
  );

  // ========== ICON SIZES ==========
  static const double iconSizeTiny = 12.0;
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeXLarge = 48.0;
  static const double iconSizeXXLarge = 64.0;

  // ========== BUTTON SIZES ==========
  static const double buttonHeightSmall = 36.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;

  static const double buttonMinWidth = 88.0;
  static const double buttonIconSize = 18.0;

  // ========== INPUT FIELD SIZES ==========
  static const double inputHeightSmall = 40.0;
  static const double inputHeightMedium = 48.0;
  static const double inputHeightLarge = 56.0;

  // ========== AVATAR SIZES ==========
  static const double avatarSizeSmall = 32.0;
  static const double avatarSizeMedium = 48.0;
  static const double avatarSizeLarge = 64.0;
  static const double avatarSizeXLarge = 96.0;

  // ========== CARD SIZES ==========
  static const double cardElevation = 2.0;
  static const double cardElevationHover = 4.0;
  static const double cardMinHeight = 100.0;

  // ========== APP BAR ==========
  static const double appBarHeight = 56.0;
  static const double appBarElevation = 0.0;

  // ========== BOTTOM NAV BAR ==========
  static const double bottomNavBarHeight = 64.0;
  static const double bottomNavBarElevation = 8.0;

  // ========== DIVIDER ==========
  static const double dividerThickness = 1.0;
  static const double dividerIndent = 16.0;

  // ========== BORDER WIDTH ==========
  static const double borderWidthThin = 1.0;
  static const double borderWidthMedium = 2.0;
  static const double borderWidthThick = 3.0;

  // ========== ELEVATION/SHADOW ==========
  static const double elevationNone = 0.0;
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
  static const double elevationXHigh = 16.0;

  // ========== LIST ITEMS ==========
  static const double listItemHeight = 72.0;
  static const double listItemHeightSmall = 56.0;
  static const double listItemHeightLarge = 88.0;

  // ========== CHAT SPECIFIC DIMENSIONS ==========
  static const double chatMessageMaxWidth = 280.0;
  static const double chatInputMaxHeight = 120.0;
  static const double chatInputMinHeight = 48.0;
  static const double chatAvatarSize = 36.0;
  static const double chatTimestampSpace = 4.0;

  // ========== WISDOM CARD ==========
  static const double wisdomCardHeight = 200.0;
  static const double wisdomCardPadding = 20.0;

  // ========== CATEGORY CARD ==========
  static const double categoryCardHeight = 120.0;
  static const double categoryIconSize = 40.0;

  // ========== LOADING INDICATOR ==========
  static const double loadingIndicatorSize = 24.0;
  static const double loadingIndicatorSizeLarge = 48.0;

  // ========== SPLASH/LOGO ==========
  static const double logoSize = 120.0;
  static const double logoSizeLarge = 200.0;

  // ========== GRID SPACING ==========
  static const double gridSpacingSmall = 8.0;
  static const double gridSpacingMedium = 16.0;
  static const double gridSpacingLarge = 24.0;

  // ========== SCREEN BREAKPOINTS ==========
  static const double breakpointMobile = 600.0;
  static const double breakpointTablet = 900.0;
  static const double breakpointDesktop = 1200.0;

  // ========== MAX WIDTHS ==========
  static const double maxWidthMobile = 600.0;
  static const double maxWidthTablet = 900.0;
  static const double maxWidthDesktop = 1200.0;
  static const double maxWidthContent = 800.0;

  // ========== ANIMATION DURATIONS (milliseconds) ==========
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // ========== HELPER METHODS ==========
  static EdgeInsets paddingAll(double value) => EdgeInsets.all(value);
  static EdgeInsets paddingSymmetric({double horizontal = 0, double vertical = 0}) {
    return EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);
  }

  static EdgeInsets paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) {
    return EdgeInsets.only(left: left, top: top, right: right, bottom: bottom);
  }

  static SizedBox verticalSpace(double height) => SizedBox(height: height);
  static SizedBox horizontalSpace(double width) => SizedBox(width: width);

  // Common vertical spacers
  static const SizedBox verticalSpaceTiny = SizedBox(height: space4);
  static const SizedBox verticalSpaceSmall = SizedBox(height: space8);
  static const SizedBox verticalSpaceMedium = SizedBox(height: space16);
  static const SizedBox verticalSpaceLarge = SizedBox(height: space24);
  static const SizedBox verticalSpaceXLarge = SizedBox(height: space32);

  // Common horizontal spacers
  static const SizedBox horizontalSpaceTiny = SizedBox(width: space4);
  static const SizedBox horizontalSpaceSmall = SizedBox(width: space8);
  static const SizedBox horizontalSpaceMedium = SizedBox(width: space16);
  static const SizedBox horizontalSpaceLarge = SizedBox(width: space24);
  static const SizedBox horizontalSpaceXLarge = SizedBox(width: space32);
}
