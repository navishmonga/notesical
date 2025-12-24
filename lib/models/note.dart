import 'dart:convert';

class Note {
  final int? id;
  final String type;
  final String title;
  final String content;
  final String? contentDelta;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    this.id,
    required this.type,
    required this.title,
    required this.content,
    this.contentDelta,
    required this.createdAt,
    required this.updatedAt,
  });

  Note copyWith({
    int? id,
    String? type,
    String? title,
    String? content,
    String? contentDelta,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      contentDelta: contentDelta ?? this.contentDelta,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'content': content,
      'content_delta': contentDelta,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      type: map['type'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      contentDelta: map['content_delta'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  bool get hasRichFormatting =>
      contentDelta != null && contentDelta!.isNotEmpty;

  List<dynamic>? get deltaOperations {
    if (contentDelta == null || contentDelta!.isEmpty) return null;
    try {
      final decoded = jsonDecode(contentDelta!);
      if (decoded is List) return decoded;
      if (decoded is Map && decoded.containsKey('ops')) {
        return decoded['ops'] as List;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
