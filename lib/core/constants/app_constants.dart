/// App-wide constants that don't belong to a single layer.
abstract final class AppConstants {
  AppConstants._();

  static const String appName = 'DropToKnowledge';
  static const String appVersion = '1.0.0';

  // ── SQLite ──────────────────────────────────────────────────────────────
  static const String databaseName = 'drop_to_knowledge.db';
  static const int databaseVersion = 1;

  // ── SharedPreferences keys ──────────────────────────────────────────────
  static const String vaultUriKey = 'dtk_vault_uri';
  static const String vaultPathKey = 'dtk_vault_path';

  // ── Notifications ───────────────────────────────────────────────────────
  static const int shareNotificationId = 1001;
  static const String notificationChannelId = 'dtk_share_channel';
  static const String notificationChannelName = 'Shared items';
}
