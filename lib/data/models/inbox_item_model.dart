import 'dart:convert';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

/// Data-layer representation of an [InboxItem].
///
/// Responsible for serialising to/from SQLite row maps.
/// Keeps the domain entity free of any persistence knowledge.
class InboxItemModel {
  const InboxItemModel({
    required this.id,
    required this.type,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.content,
    this.url,
    this.localFilePath,
    this.mimeType,
    this.originalFileName,
    this.fileSizeBytes,
    this.tags = const [],
    this.comment,
    this.isVaultSynced = false,
    this.metadata = const {},
  });

  final String id;
  final ItemType type;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? content;
  final String? url;
  final String? localFilePath;
  final String? mimeType;
  final String? originalFileName;
  final int? fileSizeBytes;
  final List<String> tags;
  final String? comment;
  final bool isVaultSynced;
  final Map<String, dynamic> metadata;

  // ── From SQLite row ───────────────────────────────────────────────────────

  factory InboxItemModel.fromMap(Map<String, dynamic> map) {
    return InboxItemModel(
      id: map['id'] as String,
      type: ItemType.fromValue(map['type'] as String),
      title: map['title'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      content: map['content'] as String?,
      url: map['url'] as String?,
      localFilePath: map['local_file_path'] as String?,
      mimeType: map['mime_type'] as String?,
      originalFileName: map['original_file_name'] as String?,
      fileSizeBytes: map['file_size_bytes'] as int?,
      tags: List<String>.from(
        (jsonDecode(map['tags'] as String? ?? '[]') as List<dynamic>),
      ),
      comment: map['comment'] as String?,
      isVaultSynced: (map['is_vault_synced'] as int? ?? 0) == 1,
      metadata: Map<String, dynamic>.from(
        jsonDecode(map['metadata'] as String? ?? '{}') as Map<String, dynamic>,
      ),
    );
  }

  // ── To SQLite row ─────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.value,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'content': content,
      'url': url,
      'local_file_path': localFilePath,
      'mime_type': mimeType,
      'original_file_name': originalFileName,
      'file_size_bytes': fileSizeBytes,
      'tags': jsonEncode(tags),
      'comment': comment,
      'is_vault_synced': isVaultSynced ? 1 : 0,
      'metadata': jsonEncode(metadata),
    };
  }

  // ── Domain entity conversion ──────────────────────────────────────────────

  InboxItem toEntity() => InboxItem(
        id: id,
        type: type,
        title: title,
        createdAt: createdAt,
        updatedAt: updatedAt,
        content: content,
        url: url,
        localFilePath: localFilePath,
        mimeType: mimeType,
        originalFileName: originalFileName,
        fileSizeBytes: fileSizeBytes,
        tags: tags,
        comment: comment,
        isVaultSynced: isVaultSynced,
        metadata: metadata,
      );

  factory InboxItemModel.fromEntity(InboxItem entity) => InboxItemModel(
        id: entity.id,
        type: entity.type,
        title: entity.title,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
        content: entity.content,
        url: entity.url,
        localFilePath: entity.localFilePath,
        mimeType: entity.mimeType,
        originalFileName: entity.originalFileName,
        fileSizeBytes: entity.fileSizeBytes,
        tags: entity.tags,
        comment: entity.comment,
        isVaultSynced: entity.isVaultSynced,
        metadata: entity.metadata,
      );
}
