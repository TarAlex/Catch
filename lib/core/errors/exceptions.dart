/// Base exception. All app exceptions extend this.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message${cause != null ? ' (caused by: $cause)' : ''}';
}

// ── Database ──────────────────────────────────────────────────────────────────

final class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.cause});
}

final class RecordNotFoundException extends DatabaseException {
  const RecordNotFoundException(String id)
      : super('Record not found: $id');
}

// ── Storage / Vault ───────────────────────────────────────────────────────────

final class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}

final class VaultNotConfiguredException extends StorageException {
  const VaultNotConfiguredException()
      : super('Vault folder has not been selected yet.');
}

final class VaultPermissionException extends StorageException {
  const VaultPermissionException()
      : super('Permission to the vault folder was denied or revoked.');
}

final class FileWriteException extends StorageException {
  const FileWriteException(String path, {super.cause})
      : super('Failed to write file: $path');
}

// ── Share intent ──────────────────────────────────────────────────────────────

final class ShareIntentException extends AppException {
  const ShareIntentException(super.message, {super.cause});
}

// ── Generic ───────────────────────────────────────────────────────────────────

final class UnknownException extends AppException {
  const UnknownException(super.message, {super.cause});
}
