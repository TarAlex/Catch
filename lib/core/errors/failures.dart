import 'package:drop_to_knowledge/core/errors/exceptions.dart';

/// Domain-level error representation returned from repositories.
///
/// Controllers catch [Failure]s and translate them into UI state —
/// no raw exceptions should leak past the repository boundary.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';

  /// Converts an [AppException] into the corresponding [Failure] subtype.
  factory Failure.fromException(AppException e) => switch (e) {
        DatabaseException() || RecordNotFoundException() => DatabaseFailure(e.message),
        VaultNotConfiguredException() => VaultNotConfiguredFailure(),
        VaultPermissionException() => VaultPermissionFailure(),
        StorageException() || FileWriteException() => StorageFailure(e.message),
        ShareIntentException() => ShareHandlingFailure(e.message),
        UnknownException() => UnknownFailure(e.message),
      };
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class VaultNotConfiguredFailure extends Failure {
  const VaultNotConfiguredFailure()
      : super('No vault folder selected. Go to Settings to choose one.');
}

final class VaultPermissionFailure extends Failure {
  const VaultPermissionFailure()
      : super('Permission to the vault folder was denied. Please re-select it in Settings.');
}

final class ShareHandlingFailure extends Failure {
  const ShareHandlingFailure(super.message);
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
