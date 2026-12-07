import 'dart:async';

import 'package:cabo/domain/feedback/feedback_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'feedback_service_test.mocks.dart';

class _FakeUploadTask extends Fake implements UploadTask {
  _FakeUploadTask(this._result);

  final Future<TaskSnapshot> _result;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(TaskSnapshot) onValue, {
    Function? onError,
  }) => _result.then(onValue, onError: onError);
}

@GenerateNiceMocks(<MockSpec<dynamic>>[
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseStorage>(),
  MockSpec<CollectionReference<Map<String, dynamic>>>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(),
  MockSpec<Reference>(),
  MockSpec<TaskSnapshot>(),
])
void main() {
  const String storedImagePath = 'feedback_images/2026-12-07T10:00:00.000.jpg';

  late MockFirebaseFirestore firestore;
  late MockFirebaseStorage storage;
  late MockCollectionReference collection;
  late MockReference rootReference;
  late MockReference folderReference;
  late MockReference fileReference;
  late FeedbackService service;

  setUp(() {
    firestore = MockFirebaseFirestore();
    storage = MockFirebaseStorage();
    collection = MockCollectionReference();
    rootReference = MockReference();
    folderReference = MockReference();
    fileReference = MockReference();
    when(firestore.collection('feedback')).thenReturn(collection);
    when(collection.add(any)).thenAnswer((_) async => MockDocumentReference());
    when(storage.ref()).thenReturn(rootReference);
    when(rootReference.child('feedback_images')).thenReturn(folderReference);
    when(folderReference.child(any)).thenReturn(fileReference);
    when(fileReference.fullPath).thenReturn(storedImagePath);
    service = FeedbackService(firestore: firestore, storage: storage);
  });

  Map<String, dynamic> capturedDocument() =>
      verify(collection.add(captureAny)).captured.single
          as Map<String, dynamic>;

  test(
    'stores text, trimmed e-mail and no image path without an image',
    () async {
      await service.sendFeedback(text: 'Great app', email: ' me@cabo.de ');

      final Map<String, dynamic> document = capturedDocument();
      expect(document.keys, <String>[
        'text',
        'email',
        'imagePath',
        'timestamp',
      ]);
      expect(document['text'], 'Great app');
      expect(document['email'], 'me@cabo.de');
      expect(document['imagePath'], isNull);
      expect(document['timestamp'], isA<FieldValue>());
      verifyNever(storage.ref());
    },
  );

  test('uploads the image as jpg and stores its storage path', () async {
    when(fileReference.putFile(any)).thenAnswer(
      (_) => _FakeUploadTask(Future<TaskSnapshot>.value(MockTaskSnapshot())),
    );

    await service.sendFeedback(
      text: 'Bug',
      email: '',
      imageFilePath: '/tmp/screenshot.jpg',
    );

    final String fileName =
        verify(folderReference.child(captureAny)).captured.single as String;
    expect(fileName, endsWith('.jpg'));
    final Map<String, dynamic> document = capturedDocument();
    expect(document['imagePath'], storedImagePath);
    expect(document['email'], isNull);
  });

  test('does not store the feedback when the upload fails', () async {
    when(fileReference.putFile(any)).thenAnswer(
      (_) => _FakeUploadTask(
        Future<TaskSnapshot>.error(
          FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'),
        ),
      ),
    );

    await expectLater(
      service.sendFeedback(
        text: 'Bug',
        email: '',
        imageFilePath: '/tmp/screenshot.jpg',
      ),
      throwsA(isA<FirebaseException>()),
    );
    verifyNever(collection.add(any));
  });
}
