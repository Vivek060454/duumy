class SongModel {
  final String? fileId;
  final String? name;

  SongModel({this.fileId, this.name});

  factory SongModel.fromMap(Map<String, dynamic> map) {
    return SongModel(
      fileId: map['fileId'] as String?, // Cast as nullable
      name: map['name'] as String?, // Cast as nullable
    );
  }
}
