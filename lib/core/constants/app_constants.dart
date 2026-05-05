/// App-wide constants that don't belong to a single layer.
abstract final class AppConstants {
  AppConstants._();

  static const String appName = 'Catch';
  static const String appVersion = '1.0.0';

  // ── SQLite ──────────────────────────────────────────────────────────────
  static const String databaseName = 'catch.db';
  static const int databaseVersion = 1;

  // ── SharedPreferences keys ──────────────────────────────────────────────
  static const String vaultUriKey = 'catch_vault_uri';
  static const String vaultPathKey = 'catch_vault_path';

  // ── Notifications ───────────────────────────────────────────────────────
  static const int shareNotificationId = 1001;
  static const String notificationChannelId = 'catch_share_channel';
  static const String notificationChannelName = 'Shared items';
}
