import '../models/ocr_clarity_assessment.dart';

/// Bộ phân tích độ rõ nét và phát hiện ảnh chụp mờ / không có chữ (Sprint 4 - Giai đoạn 3).
/// Đánh giá dựa trên tỷ lệ ký tự nhiễu OCR, mật độ từ có nghĩa và dung lượng tệp ảnh.
class OcrImageClarityAnalyzer {
  const OcrImageClarityAnalyzer();

  static final RegExp _alphanumericCharPattern = RegExp(r'[a-zA-Z0-9À-ỹ]');
  static final RegExp _nonWhitespacePattern = RegExp(r'\S');
  static final RegExp _meaningfulWordPattern = RegExp(
    r'[a-zA-Z0-9À-ỹ]{2,}',
  );

  /// Phân tích chuỗi văn bản thô [rawText] từ ML Kit để xác định tình trạng mờ/nhiễu của ảnh.
  OcrClarityAssessment analyze(
    String rawText, {
    int? imageSizeBytes,
  }) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      return const OcrClarityAssessment(
        level: OcrClarityLevel.noText,
        clarityScore: 0,
        alphanumericRatio: 0.0,
        meaningfulWordCount: 0,
        summaryMessage:
            'AI không tìm thấy bất kỳ ký tự nào trên ảnh chụp (ảnh tối, quá mờ hoặc chưa hướng vào nội dung).',
        retakeTips: [
          'Bật đủ ánh sáng đèn bàn học và tránh chụp ngược sáng.',
          'Đưa camera lại gần mặt đồng hồ, trang vở bài tập hoặc màn hình ứng dụng.',
          'Giữ chắc điện thoại 1-2 giây để camera lấy nét tự động trước khi bấm chụp.',
        ],
      );
    }

    final totalNonSpace = _nonWhitespacePattern.allMatches(trimmed).length;
    final validChars = _alphanumericCharPattern.allMatches(trimmed).length;
    final meaningfulWords = _meaningfulWordPattern.allMatches(trimmed).length;

    final ratio = totalNonSpace > 0 ? validChars / totalNonSpace : 0.0;

    // Trường hợp 1: Ảnh bị mờ nhòe / rung tay tạo ra chủ yếu ký tự đặc biệt nhiễu (~#*|^..)
    if (meaningfulWords == 0 || ratio < 0.45) {
      final score = (ratio * 45).round().clamp(5, 35);
      return OcrClarityAssessment(
        level: OcrClarityLevel.severelyBlurry,
        clarityScore: score,
        alphanumericRatio: ratio,
        meaningfulWordCount: meaningfulWords,
        summaryMessage:
            'Ảnh có tỷ lệ ký tự nhiễu cao (${((1 - ratio) * 100).round()}% nhiễu), dấu hiệu bị rung tay hoặc lóa sáng mạnh.',
        retakeTips: const [
          'Lau sạch ống kính camera và tránh góc phản chiếu trực tiếp từ màn hình.',
          'Giữ yên tay khi chụp để chữ trên bài làm không bị nhòe nét.',
        ],
      );
    }

    // Trường hợp 2: Ảnh hơi mờ, chụp quá xa hoặc tệp ảnh nén quá nhỏ (< 5 KB)
    final isTinyFile = imageSizeBytes != null &&
        imageSizeBytes > 0 &&
        imageSizeBytes < 5 * 1024;
    if (meaningfulWords < 3 || ratio < 0.68 || isTinyFile) {
      final baseScore = (ratio * 75).round().clamp(40, 69);
      return OcrClarityAssessment(
        level: OcrClarityLevel.slightlyBlurry,
        clarityScore: baseScore,
        alphanumericRatio: ratio,
        meaningfulWordCount: meaningfulWords,
        summaryMessage:
            'Đọc được ít từ rõ nét ($meaningfulWords từ). Nên chụp gần hơn để Admin dễ kiểm duyệt.',
        retakeTips: const [
          'Căn khung hình sát vào giờ đồng hồ và tiêu đề bài làm.',
          'Đảm bảo mặt chữ nằm ngang, không bị nghiêng góc quá lớn.',
        ],
      );
    }

    // Trường hợp 3: Ảnh rõ nét, văn bản mạch lạc
    final wordBonus = (meaningfulWords * 3).clamp(0, 20);
    final clearScore = ((ratio * 80) + wordBonus).round().clamp(75, 100);
    return OcrClarityAssessment(
      level: OcrClarityLevel.clear,
      clarityScore: clearScore,
      alphanumericRatio: ratio,
      meaningfulWordCount: meaningfulWords,
      summaryMessage:
          'Văn bản trên ảnh rõ nét ($meaningfulWords từ hợp lệ), thuận lợi cho đối soát tự động.',
    );
  }
}
