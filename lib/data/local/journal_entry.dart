class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.mode,
    required this.createdAt,
    this.canvasId,
    this.x = 0,
    this.y = 0,
    this.width = 200,
    this.height = 150,
    this.rotation = 0,
    this.zIndex = 0,
  });
  
  final String id;
  final String title;
  final String body;
  final String mode;
  final DateTime createdAt;

  final String? canvasId;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final int zIndex;

  factory JournalEntry.fromMap(Map<String, Object?> map) {
    return JournalEntry(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      mode: map['mode'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      canvasId: map['canvas_id'] as String?,
      x: (map['x'] as num).toDouble(),
      y: (map['y'] as num).toDouble(),
      width: (map['width'] as num).toDouble(),
      height: (map['height'] as num).toDouble(),
      rotation: (map['rotation'] as num).toDouble(),
      zIndex: map['z_index'] as int,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'mode': mode,
    'created_at': createdAt.toIso8601String(),
    'canvas_id': canvasId,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'rotation': rotation,
    'z_index': zIndex,
  };
}

class JournalMedia {
  const JournalMedia({
    required this.id,
    required this.entryId,
    required this.type,
    required this.filePath,
    required this.originalName,
    required this.importedAt,
  });

  final String id;
  final String entryId;
  final String type; // 'photo', 'video', or 'audio'
  final String filePath;
  final String originalName;
  final DateTime importedAt;

  factory JournalMedia.fromMap(Map<String, Object?> map) {
    return JournalMedia(
      id: map['id'] as String,
      entryId: map['entry_id'] as String,
      type: map['type'] as String,
      filePath: map['file_path'] as String,
      originalName: map['original_name'] as String,
      importedAt: DateTime.parse(map['imported_at'] as String),
    );
  }
}

class JournalCanvas {
  const JournalCanvas({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory JournalCanvas.fromMap(Map<String, Object?> map) {
    return JournalCanvas(
      id: map['id'] as String,
      title: map['title'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
