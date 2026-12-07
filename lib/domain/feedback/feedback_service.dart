import 'dart:io';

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
    final String fileName = '${DateTime.now().toIso8601String()}.jpg';
    final Reference reference = _storage
        .ref()
        .child(imageFolder)
        .child(fileName);
    await reference.putFile(File(imageFilePath));
    return reference.fullPath;
  }
}
