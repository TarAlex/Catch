import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:drop_to_knowledge/application/providers/core_providers.dart';
import 'package:drop_to_knowledge/core/constants/app_constants.dart';
import 'package:drop_to_knowledge/core/utils/file_utils.dart';
import 'package:drop_to_knowledge/core/utils/uuid_generator.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';
import 'package:drop_to_knowledge/domain/repositories/inbox_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────

/// Represents the result of the most recent share-handling attempt.
sealed class ShareHandlerState {
  const ShareHandlerState();
}

final class ShareHandlerIdle extends ShareHandlerState {
  const ShareHandlerIdle();
}

final class ShareHandlerProcessing extends ShareHandlerState {
  const ShareHandlerProcessing();
}

final class ShareHandlerSuccess extends ShareHandlerState {
  const ShareHandlerSuccess(this.item);
  final InboxItem item;
}

final class ShareHandlerError extends ShareHandlerState {
  const ShareHandlerError(this.message);
  final String message;
}

// ── Controller ────────────────────────────────────────────────────────────────

/// Bridges the OS share sheet to the inbox.
///
/// Lifecycle:
/// 1. [startListening] is called once from [app.dart] after the first frame.
/// 2. On Android, [receive_sharing_intent] delivers [SharedMediaFile] objects
///    via its stream (for cold-start) and initial-media (for warm-start).
/// 3. Each received file/URL is converted to an [InboxItem], saved to SQLite,
///    and acknowledged with a local notification.
class ShareHandlerController extends Notifier<ShareHandlerState> {
  late InboxRepository _repo;
  final _notifications = FlutterLocalNotificationsPlugin();
  bool _listening = false;

  @override
  ShareHandlerState build() {
    _repo = ref.watch(inboxRepositoryProvider);
    return const ShareHandlerIdle();
  }

  // ── Public API ────────────────────────────────────────────────────────────

  Future<void> startListening() async {
    if (_listening) return;
    _listening = true;

    await _initNotifications();

    // Handle shares that arrive while the app is already open.
    ReceiveSharingIntent.instance.getMediaStream().listen(
      _handleSharedFiles,
      onError: (Object e) => _setError('Share stream error: $e'),
    );

    // Handle the share that launched (or cold-started) the app.
    final initialMedia =
        await ReceiveSharingIntent.instance.getInitialMedia();
    if (initialMedia.isNotEmpty) {
      await _handleSharedFiles(initialMedia);
      ReceiveSharingIntent.instance.reset();
    }
  }

  // ── Core processing ───────────────────────────────────────────────────────

  Future<void> _handleSharedFiles(List<SharedMediaFile> files) async {
    if (files.isEmpty) return;
    state = const ShareHandlerProcessing();

    try {
      final now = DateTime.now();
      final saved = <InboxItem>[];

      for (final file in files) {
        final item = _buildInboxItem(file, now);
        await _repo.addItem(item);
        saved.add(item);
      }

      if (saved.isNotEmpty) {
        state = ShareHandlerSuccess(saved.first);
        await _showNotification(saved.length);
      } else {
        state = const ShareHandlerIdle();
      }
    } catch (e) {
      _setError('Failed to save shared content: $e');
    }
  }

  // ── Item construction ─────────────────────────────────────────────────────

  InboxItem _buildInboxItem(SharedMediaFile file, DateTime now) {
    final id = UuidGenerator.v4();
    final mimeType = _mimeFromSharedFile(file);
    final type = _typeFromSharedFile(file, mimeType);

    return InboxItem(
      id: id,
      type: type,
      title: _titleFromSharedFile(file, type),
      createdAt: now,
      updatedAt: now,
      url: type == ItemType.url ? file.path : null,
      localFilePath: type != ItemType.url ? file.path : null,
      mimeType: mimeType,
      originalFileName:
          type != ItemType.url ? _basenameFromPath(file.path) : null,
      fileSizeBytes: _fileSizeBytes(file.path),
      metadata: {
        if (file.duration != null) 'duration_ms': file.duration,
        if (file.thumbnail != null) 'thumbnail': file.thumbnail,
      },
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  ItemType _typeFromSharedFile(SharedMediaFile file, String? mimeType) {
    switch (file.type) {
      case SharedMediaType.url:
        return ItemType.url;
      case SharedMediaType.text:
        return ItemType.note;
      case SharedMediaType.image:
        return ItemType.image;
      case SharedMediaType.video:
        return ItemType.video;
      case SharedMediaType.file:
        return ItemType.fromMime(mimeType);
    }
  }

  String? _mimeFromSharedFile(SharedMediaFile file) {
    if (file.type == SharedMediaType.url) return null;
    if (file.type == SharedMediaType.text) return 'text/plain';
    if (file.type == SharedMediaType.image) {
      return FileUtils.mimeTypeFromPath(file.path);
    }
    if (file.type == SharedMediaType.video) {
      return FileUtils.mimeTypeFromPath(file.path);
    }
    return FileUtils.mimeTypeFromPath(file.path);
  }

  String _titleFromSharedFile(SharedMediaFile file, ItemType type) {
    if (type == ItemType.url) {
      try {
        return Uri.parse(file.path).host.replaceFirst('www.', '');
      } catch (_) {
        return file.path;
      }
    }
    return _basenameFromPath(file.path);
  }

  String _basenameFromPath(String path) {
    return path.split(Platform.pathSeparator).last;
  }

  int? _fileSizeBytes(String path) {
    try {
      return File(path).lengthSync();
    } catch (_) {
      return null;
    }
  }

  void _setError(String message) {
    state = ShareHandlerError(message);
    debugPrint('[ShareHandler] $message');
  }

  // ── Notifications ─────────────────────────────────────────────────────────

  Future<void> _initNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _notifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
  }

  Future<void> _showNotification(int count) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      showWhen: false,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notifications.show(
      AppConstants.shareNotificationId,
      AppConstants.appName,
      count == 1 ? 'Item saved to inbox.' : '$count items saved to inbox.',
      details,
    );
  }
}

final shareHandlerControllerProvider =
    NotifierProvider<ShareHandlerController, ShareHandlerState>(
  ShareHandlerController.new,
);
