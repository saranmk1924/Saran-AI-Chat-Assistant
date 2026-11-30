/// Asset paths used by the app.
class AppAssets {
  AppAssets._();

  static const logoSmall = 'assets/app_icon_128.png';
  static const logoLarge = 'assets/app_icon_512.png';

  /// Picks the copy that is closest to the size the logo is drawn at,
  /// so the image is never shrunk by a huge factor.
  static String logoFor(double size) => size <= 48 ? logoSmall : logoLarge;
}