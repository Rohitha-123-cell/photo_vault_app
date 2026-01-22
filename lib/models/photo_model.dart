class PhotoModel {
  final String id;
  final String filename;
  final String storagePath;
  final DateTime createdAt;

  PhotoModel({
    required this.id,
    required this.filename,
    required this.storagePath,
    required this.createdAt,
  });

  factory PhotoModel.fromMap(Map<String, dynamic> map) {
    return PhotoModel(
      id: map['id'],
      filename: map['filename'],
      storagePath: map['storage_path'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
