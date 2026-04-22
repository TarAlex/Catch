import 'package:freezed_annotation/freezed_annotation.dart';

part 'vault_config.freezed.dart';

/// Holds the persisted configuration for the vault folder.
///
/// On Android the [vaultUri] is a SAF (Storage Access Framework) URI
/// granted via `openDocumentTree`. On iOS it is a security-scoped bookmark.
///
/// Run `dart run build_runner build` to regenerate `vault_config.freezed.dart`.
@freezed
class VaultConfig with _$VaultConfig {
  const factory VaultConfig({
    /// SAF URI (Android) or security-scoped bookmark URL (iOS).
    /// Null when the user has not selected a vault yet.
    String? vaultUri,

    /// Human-readable display path for the Settings UI.
    String? vaultDisplayPath,

    /// Whether the user has chosen a vault folder.
    @Default(false) bool isConfigured,

    /// Whether the app currently holds a valid permission for [vaultUri].
    @Default(false) bool hasPermission,
  }) = _VaultConfig;

  const VaultConfig._();

  // ── Derived ──────────────────────────────────────────────────────────────

  /// The vault is operational when both configured and permissioned.
  bool get isReady => isConfigured && hasPermission;

  /// A fallback config representing "nothing chosen yet."
  static const empty = VaultConfig();
}
