/// Image types the storage rules accept for feedback screenshots.
///
/// The type is detected from the file signature instead of the file name,
/// because image_picker on Android re-encodes resized images as JPEG or PNG
/// but keeps the original file extension.
enum FeedbackImageType {
  jpeg(
    contentType: 'image/jpeg',
    fileExtension: 'jpg',
    signature: <int>[0xFF, 0xD8, 0xFF],
  ),
  png(
    contentType: 'image/png',
    fileExtension: 'png',
    signature: <int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
  ),
  gif(
    contentType: 'image/gif',
    fileExtension: 'gif',
    signature: <int>[0x47, 0x49, 0x46, 0x38],
  ),
  // A RIFF container whose format identifier at byte 8 is "WEBP".
  webp(
    contentType: 'image/webp',
    fileExtension: 'webp',
    signature: <int>[0x57, 0x45, 0x42, 0x50],
    signatureOffset: 8,
  );

  const FeedbackImageType({
    required this.contentType,
    required this.fileExtension,
    required this.signature,
    this.signatureOffset = 0,
  });

  static const int headerLength = 12;

  final String contentType;
  final String fileExtension;
  final List<int> signature;
  final int signatureOffset;

  /// Returns the type whose signature starts the given file [header], or
  /// null for any other format (e.g. HEIC).
  static FeedbackImageType? fromHeader(List<int> header) {
    for (final FeedbackImageType type in values) {
      if (type._matches(header)) {
        return type;
      }
    }
    return null;
  }

  bool _matches(List<int> header) {
    if (header.length < signatureOffset + signature.length) {
      return false;
    }
    for (int index = 0; index < signature.length; index++) {
      if (header[signatureOffset + index] != signature[index]) {
        return false;
      }
    }
    return true;
  }
}
