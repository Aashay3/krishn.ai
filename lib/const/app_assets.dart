/// Asset paths for Krishna AI
class AppAssets {
  AppAssets._();

  // ========== BASE PATHS ==========
  static const String _imagesPath = 'assets/images/';
  static const String _fontsPath = 'assets/font/';

  // ========== FONTS ==========
  static const String fontSatoshi = 'Satoshi';
  static const String fontSatoshiPath = '${_fontsPath}Satoshi-Regular.ttf';

  // ========== IMAGES ==========
  // Krishna Theme Images
  static const String krishnHand = '${_imagesPath}krishn_hand.png';
  static const String feather = '${_imagesPath}feather-png.png';
  static const String leaf = '${_imagesPath}leaf.png';
  static const String lotusFlower = '${_imagesPath}lotus_flower.png';

  // Backgrounds
  static const String bg = '${_imagesPath}bg.png';
  static const String darkBg = '${_imagesPath}dark_bg.png';
  static const String desktopBg = '${_imagesPath}desktop_bg.png';
  static const String buttonBg = '${_imagesPath}buttonbg.png';

  // Beta/Version
  static const String beta = '${_imagesPath}beta.png';
  static const String betaDark = '${_imagesPath}beta_dark.png';

  // UI Elements
  static const String card = '${_imagesPath}card.png';
  static const String contriIcon = '${_imagesPath}contri_icon.png';
  static const String dollar = '${_imagesPath}dollar.png';

  // QR Codes
  static const String btcQr = '${_imagesPath}btc_qr.png';
  static const String ethQr = '${_imagesPath}eth_qr.png';

  // Icons
  static const String sendIcon = '${_imagesPath}Send.png';
  static const String downloadIcon = '${_imagesPath}Download.png';

  // Social Media Icons
  static const String facebook = '${_imagesPath}Facebook.png';
  static const String twitter = '${_imagesPath}Twitter.png';
  static const String whatsapp = '${_imagesPath}Whatsapp.png';
  static const String instagram = '${_imagesPath}instagram.png';

  // Profile/Avatar Placeholders
  static const String krishnaAvatar = '${_imagesPath}krishn_hand.png'; // Using krishn_hand as avatar

  // ========== HELPER METHODS ==========
  static String getImagePath(String fileName) {
    return '$_imagesPath$fileName';
  }

  static String getFontPath(String fileName) {
    return '$_fontsPath$fileName';
  }
}
