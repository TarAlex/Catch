import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catch_app/application/controllers/vault_sync_controller.dart';
import 'package:catch_app/application/providers/inbox_providers.dart';
import 'package:catch_app/application/providers/core_providers.dart';
import 'package:catch_app/domain/entities/inbox_item.dart';
import 'package:catch_app/domain/entities/vault_config.dart';
import 'package:catch_app/domain/enums/item_type.dart';
import 'package:catch_app/domain/repositories/inbox_repository.dart';
import 'package:catch_app/domain/repositories/vault_repository.dart';
import '../helpers/test_helpers.dart';

// ── Fakes ─────────────────────────────────────────────────────────────────────

class _FakeVaultRepository implements VaultRepository {
  _FakeVaultRepository({this.shouldFail = false});

  final bool shouldFail;
  final List<InboxItem> written = [];

  @override
  Future<VaultConfig> getVaultConfig() async => const VaultConfig(
        isConfigured: true,
        hasPermission: true,
        vaultUri: 'content://test/vault',
        vaultDisplayPath: '/test/vault',
      );

  @override
  Future<void> saveVaultConfig(VaultConfig config) async {}

  @override
  Future<VaultConfig> ensureDefaultVault() async => getVaultConfig();

  @override
  Future<bool> checkPermission() async => true;

  @override
  Future<String> writeItemToVault(InboxItem item) async {
    if (shouldFail) throw Exception('Simulated vault write failure');
    written.add(item);
    return '${item.type.vaultDirectory}/test.md';
  }

  @override
  Future<bool> vaultExists() async => true;
}

// ── Helpers ───────────────────────────────────────────────────────────────────

ProviderContainer _buildContainer({
  List<InboxItem>? items,
  bool vaultShouldFail = false,
}) {
  final inboxRepo = FakeInboxRepository(items ?? []);
  final vaultRepo = _FakeVaultRepository(shouldFail: vaultShouldFail);

  return ProviderContainer(
    overrides: [
      inboxRepositoryProvider.overrideWithValue(inboxRepo),
      vaultRepositoryProvider.overrideWithValue(vaultRepo),
    ],
  );
}

List<InboxItem> _makeUnsynced(int count) => List.generate(
      count,
      (i) => makeItem(
        id: 'item-$i',
        type: ItemType.url,
        title: 'Item $i',
        isVaultSynced: false,
      ),
    );

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  group('VaultSyncController', () {
    // ── Initial state ───────────────────────────────────────────────────────

    test('starts in idle state', () {
      final container = _buildContainer();
      addTearDown(container.dispose);

      expect(
        container.read(vaultSyncControllerProvider),
        isA<VaultSyncIdle>(),
      );
    });

    // ── All items already synced ────────────────────────────────────────────

    test('syncAll with no pending items → VaultSyncComplete(synced:0, failed:0)',
        () async {
      final synced = [
        makeItem(id: 'a', isVaultSynced: true),
        makeItem(id: 'b', isVaultSynced: true),
      ];
      final container = _buildContainer(items: synced);
      addTearDown(container.dispose);

      await container.read(vaultSyncControllerProvider.notifier).syncAll();

      final state = container.read(vaultSyncControllerProvider);
      expect(state, isA<VaultSyncComplete>());
      final complete = state as VaultSyncComplete;
      expect(complete.synced, 0);
      expect(complete.failed, 0);
    });

    // ── Normal sync ─────────────────────────────────────────────────────────

    test('syncAll syncs all pending items and reports correct count', () async {
      final items = _makeUnsynced(3);
      final container = _buildContainer(items: items);
      addTearDown(container.dispose);

      // Pre-warm inbox provider.
      await container.read(inboxControllerProvider.future);
      await container.read(vaultSyncControllerProvider.notifier).syncAll();

      final state = container.read(vaultSyncControllerProvider);
      expect(state, isA<VaultSyncComplete>());
      final complete = state as VaultSyncComplete;
      expect(complete.synced, 3);
      expect(complete.failed, 0);
    });

    // ── Vault failures ──────────────────────────────────────────────────────

    test('syncAll counts failures without aborting remaining items', () async {
      final items = _makeUnsynced(4);
      final container = _buildContainer(items: items, vaultShouldFail: true);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      await container.read(vaultSyncControllerProvider.notifier).syncAll();

      final state = container.read(vaultSyncControllerProvider);
      expect(state, isA<VaultSyncComplete>());
      final complete = state as VaultSyncComplete;
      // All 4 fail; 0 synced.
      expect(complete.synced, 0);
      expect(complete.failed, 4);
    });

    // ── Progress ────────────────────────────────────────────────────────────

    test('syncAll emits VaultSyncRunning state with correct total', () async {
      final items = _makeUnsynced(5);
      final container = _buildContainer(items: items);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);

      final states = <VaultSyncState>[];
      container.listen(vaultSyncControllerProvider, (_, s) => states.add(s));

      await container.read(vaultSyncControllerProvider.notifier).syncAll();

      final runningStates = states.whereType<VaultSyncRunning>().toList();
      expect(runningStates, isNotEmpty);
      expect(runningStates.first.total, 5);
      // Last running state should have done == total.
      expect(runningStates.last.done, 5);
    });

    // ── Reset ───────────────────────────────────────────────────────────────

    test('reset() returns state to VaultSyncIdle', () async {
      final container = _buildContainer(items: _makeUnsynced(1));
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      await container.read(vaultSyncControllerProvider.notifier).syncAll();
      container.read(vaultSyncControllerProvider.notifier).reset();

      expect(
        container.read(vaultSyncControllerProvider),
        isA<VaultSyncIdle>(),
      );
    });

    // ── unsyncedCountProvider ───────────────────────────────────────────────

    test('unsyncedCountProvider returns correct pending count', () async {
      final items = [
        makeItem(id: '1', isVaultSynced: true),
        makeItem(id: '2', isVaultSynced: false),
        makeItem(id: '3', isVaultSynced: false),
      ];
      final container = _buildContainer(items: items);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);

      final count = container.read(unsyncedCountProvider).value;
      expect(count, 2);
    });
  });
}
