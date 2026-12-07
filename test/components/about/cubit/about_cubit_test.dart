import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:cabo/components/about/cubit/about_cubit.dart';
import 'package:cabo/domain/feedback/feedback_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'about_cubit_test.mocks.dart';

@GenerateNiceMocks(<MockSpec<dynamic>>[MockSpec<FeedbackService>()])
void main() {
  late MockFeedbackService feedbackService;

  setUp(() {
    feedbackService = MockFeedbackService();
  });

  AboutCubit buildCubit() => AboutCubit(feedbackService: feedbackService);

  Future<void> sendFeedback(AboutCubit cubit) => cubit.sendFeedback(
    text: 'Great app',
    email: 'me@cabo.de',
    imageFilePath: '/tmp/screenshot.jpg',
  );

  group('AboutCubit.sendFeedback', () {
    blocTest<AboutCubit, AboutState>(
      'reports the feedback as sent when the service succeeds',
      build: buildCubit,
      setUp: () => when(
        feedbackService.sendFeedback(
          text: anyNamed('text'),
          email: anyNamed('email'),
          imageFilePath: anyNamed('imageFilePath'),
        ),
      ).thenAnswer((_) async {}),
      act: sendFeedback,
      expect: () => <AboutState>[
        const AboutState(feedbackStatus: FeedbackStatus.sending),
        const AboutState(feedbackStatus: FeedbackStatus.sent),
      ],
    );

    blocTest<AboutCubit, AboutState>(
      'reports a failure when the image upload throws',
      build: buildCubit,
      setUp: () =>
          when(
            feedbackService.sendFeedback(
              text: anyNamed('text'),
              email: anyNamed('email'),
              imageFilePath: anyNamed('imageFilePath'),
            ),
          ).thenThrow(
            FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'),
          ),
      act: sendFeedback,
      expect: () => <AboutState>[
        const AboutState(feedbackStatus: FeedbackStatus.sending),
        const AboutState(feedbackStatus: FeedbackStatus.failed),
      ],
    );

    test('does not throw when the screen is closed while sending', () async {
      final Completer<void> upload = Completer<void>();
      when(
        feedbackService.sendFeedback(
          text: anyNamed('text'),
          email: anyNamed('email'),
          imageFilePath: anyNamed('imageFilePath'),
        ),
      ).thenAnswer((_) => upload.future);
      final AboutCubit cubit = buildCubit();

      final Future<void> sending = sendFeedback(cubit);
      await cubit.close();
      upload.complete();

      await expectLater(sending, completes);
    });
  });
}
