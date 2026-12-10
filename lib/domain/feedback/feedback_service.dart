import 'dart:io';

import 'package:cabo/domain/feedback/feedback_image_type.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Sends user feedback: uploads the optional screenshot to Firebase Storage
/// and stores the feedback document in Firestore.
///
/// The document fields and the storage path are matched by the security rules
/// in the backend repository, so they must not change on their own.
class FeedbackService {
  FeedbackService({FirebaseFirestore? firestore, FirebaseStorage? storage})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _storage = storage ?? FirebaseStorage.instance;

  static const String feedbackCollection = 'feedback';
  static const String imageFolder = 'feedback_images';

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  Future<void> sendFeedback({
    required String text,
    required String email,
    String? imageFilePath,
  }) async {
    final String? imagePath = imageFilePath == null
        ? null
        : await _uploadImage(imageFilePath);
    final String trimmedEmail = email.trim();
    await _firestore.collection(feedbackCollection).add(<String, dynamic>{
      'text': text,
      'email': trimmedEmail.isEmpty ? null : trimmedEmail,
      'imagePath': imagePath,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Returns the storage path instead of a download URL.
  Future<String> _uploadImage(String imageFilePath) async {
    final File imageFile = File(imageFilePath);
    final FeedbackImageType imageType = await _detectImageType(imageFile);
    final String fileName =
        '${DateTime.now().toIso8601String()}.${imageType.fileExtension}';
    final Reference reference = _storage
        .ref()
        .child(imageFolder)
        .child(fileName);
    await reference.putFile(
      imageFile,
      SettableMetadata(contentType: imageType.contentType),
    );
    return reference.fullPath;
  }

  Future<FeedbackImageType> _detectImageType(File imageFile) async {
    final List<int> header = await imageFile
        .openRead(0, FeedbackImageType.headerLength)
        .expand((List<int> chunk) => chunk)
        .toList();
    final FeedbackImageType? imageType = FeedbackImageType.fromHeader(header);
    if (imageType == null) {
      throw FormatException('Unsupported feedback image type', imageFile.path);
    }
    return imageType;
  }
}
