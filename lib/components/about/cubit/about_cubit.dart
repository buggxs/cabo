import 'package:bloc/bloc.dart';
import 'package:cabo/domain/feedback/feedback_service.dart';
import 'package:cabo/misc/utils/logger.dart';
import 'package:equatable/equatable.dart';

part 'about_state.dart';

class AboutCubit extends Cubit<AboutState> with LoggerMixin {
  AboutCubit({required FeedbackService feedbackService})
    : _feedbackService = feedbackService,
      super(const AboutState());

  final FeedbackService _feedbackService;

  Future<void> sendFeedback({
    required String text,
    required String email,
    String? imageFilePath,
  }) async {
    _safeEmit(state.copyWith(feedbackStatus: FeedbackStatus.sending));
    try {
      await _feedbackService.sendFeedback(
        text: text,
        email: email,
        imageFilePath: imageFilePath,
      );
      _safeEmit(state.copyWith(feedbackStatus: FeedbackStatus.sent));
    } on Exception catch (e, stackTrace) {
      logger.severe('Failed to send feedback', e, stackTrace);
      _safeEmit(state.copyWith(feedbackStatus: FeedbackStatus.failed));
    }
  }

  // The about screen owns this cubit, so it is closed as soon as the user
  // leaves the screen, which can happen while the upload is still running.
  void _safeEmit(AboutState next) {
    if (isClosed) return;
    emit(next);
  }
}
