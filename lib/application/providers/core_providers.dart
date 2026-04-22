import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drop_to_knowledge/data/datasources/local/database_helper.dart';
import 'package:drop_to_knowledge/data/datasources/local/inbox_local_datasource.dart';
import 'package:drop_to_knowledge/data/datasources/storage/vault_storage_datasource.dart';
import 'package:drop_to_knowledge/data/repositories/inbox_repository_impl.dart';
import 'package:drop_to_knowledge/data/repositories/vault_repository_impl.dart';
import 'package:drop_to_knowledge/domain/repositories/inbox_repository.dart';
import 'package:drop_to_knowledge/domain/repositories/vault_repository.dart';

// ── Infrastructure ────────────────────────────────────────────────────────────

/// [DatabaseHelper] singleton — initialised once at startup.
///
/// Override in tests with a in-memory SQLite database:
/// ```dart
/// container.override(databaseHelperProvider.overrideWithValue(testHelper));
/// ```
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

/// [SharedPreferences] instance, bootstrapped before [runApp].
///
/// Must be overridden at the [ProviderScope] level in [main.dart]:
/// ```dart
/// ProviderScope(
///   overrides: [
///     sharedPreferencesProvider.overrideWithValue(prefs),
///   ],
/// )
/// ```
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope. '
    'Call SharedPreferences.getInstance() in main() and pass it as an override.',
  );
});

// ── Data sources ──────────────────────────────────────────────────────────────

final inboxLocalDatasourceProvider = Provider<InboxLocalDatasource>((ref) {
  final ds = InboxLocalDatasource(ref.watch(databaseHelperProvider));
  // Dispose the stream controller when the provider is destroyed.
  ref.onDispose(ds.dispose);
  return ds;
});

final vaultStorageDatasourceProvider = Provider<VaultStorageDatasource>((ref) {
  return VaultStorageDatasource(ref.watch(sharedPreferencesProvider));
});

// ── Repositories ──────────────────────────────────────────────────────────────

final inboxRepositoryProvider = Provider<InboxRepository>((ref) {
  return InboxRepositoryImpl(ref.watch(inboxLocalDatasourceProvider));
});

final vaultRepositoryProvider = Provider<VaultRepository>((ref) {
  return VaultRepositoryImpl(ref.watch(vaultStorageDatasourceProvider));
});
