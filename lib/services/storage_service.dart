import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../core/error/app_error.dart';

/// Handles all Firebase Storage uploads and deletions.
class StorageService {
  StorageService({required FirebaseStorage storage}) : _storage = storage;

  final FirebaseStorage _storage;
  final _uuid = const Uuid();

  // ─── Upload ───────────────────────────────────────────────

  /// Upload a profile picture for [uid]. Returns the download URL.
  Future<Result<String>> uploadProfilePicture({
    required String uid,
    required File file,
  }) =>
      _uploadFile(
        path: '${AppConstants.storageProfilePics}/$uid.jpg',
        file: file,
        contentType: 'image/jpeg',
      );

  /// Upload a complaint photo. Returns the download URL.
  Future<Result<String>> uploadComplaintPhoto({
    required String complaintId,
    required File file,
  }) =>
      _uploadFile(
        path: '${AppConstants.storageComplaints}/$complaintId.jpg',
        file: file,
        contentType: 'image/jpeg',
      );

  /// Upload a room photo. Returns the download URL.
  Future<Result<String>> uploadRoomPhoto({
    required String roomId,
    required File file,
  }) {
    final name = '${_uuid.v4()}.jpg';
    return _uploadFile(
      path: '${AppConstants.storageRooms}/$roomId/$name',
      file: file,
      contentType: 'image/jpeg',
    );
  }

  /// Upload a notice image. Returns the download URL.
  Future<Result<String>> uploadNoticeImage({
    required String noticeId,
    required File file,
  }) =>
      _uploadFile(
        path: '${AppConstants.storageNotices}/$noticeId.jpg',
        file: file,
        contentType: 'image/jpeg',
      );

  /// Upload an ID proof document. Returns the download URL.
  Future<Result<String>> uploadIdProof({
    required String uid,
    required File file,
    required String extension, // 'pdf' | 'jpg' | 'png'
  }) =>
      _uploadFile(
        path: '${AppConstants.storageIdProofs}/$uid.$extension',
        file: file,
        contentType: extension == 'pdf' ? 'application/pdf' : 'image/jpeg',
      );

  // ─── Delete ───────────────────────────────────────────────

  /// Delete a file by its full [downloadUrl].
  Future<Result<void>> deleteByUrl(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
      return const Success(null);
    } on FirebaseException catch (e) {
      // If the file doesn't exist, treat it as success
      if (e.code == 'object-not-found') return const Success(null);
      return Failure(StorageFailure(message: e.message ?? 'Delete failed'));
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }

  // ─── Upload with Progress ─────────────────────────────────

  /// Upload a file and report progress via [onProgress] (0.0 – 1.0).
  Future<Result<String>> uploadWithProgress({
    required String storagePath,
    required File file,
    required String contentType,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final ref = _storage.ref(storagePath);
      final metadata = SettableMetadata(contentType: contentType);
      final uploadTask = ref.putFile(file, metadata);

      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((snapshot) {
          final progress =
              snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        });
      }

      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      return Success(url);
    } on FirebaseException catch (e) {
      return Failure(StorageFailure(message: e.message ?? 'Upload failed'));
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }

  // ─── Private ──────────────────────────────────────────────

  Future<Result<String>> _uploadFile({
    required String path,
    required File file,
    required String contentType,
  }) async {
    try {
      final ref = _storage.ref(path);
      final metadata = SettableMetadata(contentType: contentType);
      final snapshot = await ref.putFile(file, metadata);
      final url = await snapshot.ref.getDownloadURL();
      return Success(url);
    } on FirebaseException catch (e) {
      return Failure(StorageFailure(message: e.message ?? 'Upload failed'));
    } catch (e) {
      return Failure(UnknownFailure.fromException(e));
    }
  }
}
