/// Change these before building a release.
class AppConfig {
  static const appName = 'Aura Crystal';
  static const version = '0.1.0';

  /// Website that serves /catalog.json. Must be https.
  static const siteUrl = 'https://aura-crystal.web.app';
  static const discordUrl = 'https://discord.gg/WUcygYAk9';

  static Uri get catalogUri => Uri.parse('$siteUrl/catalog.json');
}
