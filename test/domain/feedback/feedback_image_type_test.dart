import 'package:cabo/domain/feedback/feedback_image_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects webp from the format identifier inside the RIFF header', () {
    final List<int> header = <int>[...'RIFF'.codeUnits, 0, 0, 0, 0];
    header.addAll('WEBP'.codeUnits);

    final FeedbackImageType? imageType = FeedbackImageType.fromHeader(header);

    expect(imageType, FeedbackImageType.webp);
    expect(imageType?.contentType, 'image/webp');
  });

  test('returns null for a format the storage rules reject (HEIC)', () {
    final List<int> header = <int>[0, 0, 0, 0x18, ...'ftypheic'.codeUnits];

    expect(FeedbackImageType.fromHeader(header), isNull);
  });
}
