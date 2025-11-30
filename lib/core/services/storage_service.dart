import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../exceptions/app_exception.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  // Upload un fichier et retourne l'URL de téléchargement
  Future<String> uploadFile({
    required File file,
    required String path,
    String? fileName,
    Function(double)? onProgress,
  }) async {
    try {
      final String finalFileName = fileName ?? '${_uuid.v4()}_${file.path.split('/').last}';
      final String fullPath = '$path/$finalFileName';
      
      final Reference ref = _storage.ref().child(fullPath);
      final UploadTask uploadTask = ref.putFile(file);

      // Écouter la progression
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          final double progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        });
      }

      // Attendre la fin de l'upload
      final TaskSnapshot snapshot = await uploadTask;
      
      // Obtenir l'URL de téléchargement
      return await snapshot.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException('Erreur lors de l\'upload du fichier.');
    }
  }

  // Upload plusieurs fichiers
  Future<List<String>> uploadMultipleFiles({
    required List<File> files,
    required String path,
    Function(int, double)? onProgress,
  }) async {
    final List<String> urls = [];

    for (int i = 0; i < files.length; i++) {
      final url = await uploadFile(
        file: files[i],
        path: path,
        onProgress: (progress) {
          onProgress?.call(i, progress);
        },
      );
      urls.add(url);
    }

    return urls;
  }

  // Supprimer un fichier
  Future<void> deleteFile(String fileUrl) async {
    try {
      final Reference ref = _storage.refFromURL(fileUrl);
      await ref.delete();
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException('Erreur lors de la suppression du fichier.');
    }
  }

  // Supprimer plusieurs fichiers
  Future<void> deleteMultipleFiles(List<String> fileUrls) async {
    for (final url in fileUrls) {
      try {
        await deleteFile(url);
      } catch (e) {
        // Continue même si un fichier échoue
        continue;
      }
    }
  }

  // Obtenir l'URL de téléchargement d'un fichier
  Future<String> getDownloadUrl(String path) async {
    try {
      final Reference ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException('Erreur lors de la récupération de l\'URL.');
    }
  }

  // Obtenir les métadonnées d'un fichier
  Future<FullMetadata> getMetadata(String path) async {
    try {
      final Reference ref = _storage.ref().child(path);
      return await ref.getMetadata();
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException('Erreur lors de la récupération des métadonnées.');
    }
  }

  // Lister les fichiers dans un dossier
  Future<ListResult> listFiles(String path) async {
    try {
      final Reference ref = _storage.ref().child(path);
      return await ref.listAll();
    } on FirebaseException catch (e) {
      throw StorageException.fromCode(e.code);
    } catch (e) {
      throw StorageException('Erreur lors de la liste des fichiers.');
    }
  }

  // Obtenir une référence à un fichier
  Reference fileRef(String path) {
    return _storage.ref().child(path);
  }
}