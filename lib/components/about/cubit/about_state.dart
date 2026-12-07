part of 'about_cubit.dart';

enum FeedbackStatus { idle, sending, sent, failed }

class AboutState extends Equatable {
  const AboutState({this.feedbackStatus = FeedbackStatus.idle});

  final FeedbackStatus feedbackStatus;

  bool get isSendingFeedback => feedbackStatus == FeedbackStatus.sending;

  AboutState copyWith({FeedbackStatus? feedbackStatus}) {
    return AboutState(feedbackStatus: feedbackStatus ?? this.feedbackStatus);
  }

  @override
  List<Object?> get props => <Object?>[feedbackStatus];
}
