import 'dart:typed_data';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:dummy/model/song_model.dart';

import '../main.dart';

class AppwriteService {
  final Client _client = Client()
    ..setEndpoint(endpoint)
    ..setProject(projectId);

  final Databases _databases = Databases(Client()
    ..setEndpoint(endpoint)
    ..setProject(projectId));

  final Storage _storage = Storage(Client()
    ..setEndpoint(endpoint)
    ..setProject(projectId));

  Future<void> uploadSong(String name, Uint8List bytes) async {
    // Upload file to Appwrite Storage
    final file = await _storage.createFile(
      bucketId: bucketId,
      fileId: ID.unique(),
      file: InputFile.fromBytes(
        bytes: bytes,
        filename: name,
      ),
    );

    // Create document in database with fileId and name
    await _databases.createDocument(
      databaseId: databaseId,
      collectionId: collectionId,
      documentId: ID.unique(),
      data: {
        'fileId': file.$id,  // File ID from storage
        'name': name,        // Song name/title
      },
    );
  }



    Future<List<SongModel>> getSongs() async {
    final docs = await _databases.listDocuments(
      databaseId: databaseId,
      collectionId: collectionId,
    );
    return docs.documents.map((doc) => SongModel.fromMap(doc.data)).toList();
  }

  String getFileUrl(String fileId) {
    return '${_client.endPoint}/storage/buckets/$bucketId/files/$fileId/view?project=$projectId';
  }
}
