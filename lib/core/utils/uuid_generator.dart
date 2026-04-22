import 'package:uuid/uuid.dart';

/// Thin wrapper around the [Uuid] package.
///
/// Centralises UUID generation so swapping implementations only
/// requires changing this one file.
abstract final class UuidGenerator {
  UuidGenerator._();

  static final _uuid = const Uuid();

  /// Returns a new random UUID v4 string.
  static String v4() => _uuid.v4();
}
