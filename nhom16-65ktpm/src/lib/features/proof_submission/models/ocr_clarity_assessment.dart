/// Phân loại mức độ rõ nét của nội dung chữ trên ảnh minh chứng (Sprint 4 - Giai đoạn 3).
enum OcrClarityLevel {
  clear,
  slightlyBlurry,
  severelyBlurry,
  noText,
}

/// Kết quả đánh giá chất lượng và độ rõ nét văn bản trên ảnh chụp (Sprint 4 - Giai đoạn 3).
/// Hỗ trợ phát hiện ảnh chụp bị mờ, rung tay, thiếu sáng hoặc không có chữ để hướng dẫn chụp lại.
class OcrClarityAssessment {
  const OcrClarityAssessment({
    required this.level,
    required this.clarityScore,
    required this.alphanumericRatio,
    required this.meaningfulWordCount,
    required this.summaryMessage,
    this.retakeTips = const [],
  });

  /// Mức phân loại độ rõ nét của ảnh dựa trên văn bản nhận diện được.
  final OcrClarityLevel level;

  /// Điểm độ rõ nét ước lượng (thang điểm 0 - 100).
  final int clarityScore;

  /// Tỷ lệ ký tự chữ cái / chữ số hợp lệ trên tổng số ký tự không khoảng trắng (0.0 - 1.0).
  final double alphanumericRatio;

  /// Số lượng từ có nghĩa (từ 2 ký tự chữ/số trở lên) đọc được trên ảnh.
  final int meaningfulWordCount;

  /// Thông điệp nhận xét tình trạng rõ nét của ảnh.
  final String summaryMessage;

  /// Danh sách mẹo hướng dẫn người dùng chụp lại ảnh rõ hơn.
  final List<String> retakeTips;

  /// Đánh dấu ảnh có dấu hiệu mờ, nhiễu hoặc trống chữ cần người dùng lưu ý.
  bool get requiresAttention => level != OcrClarityLevel.clear;

  /// Tiêu đề ngắn hiển thị trên thanh cảnh báo giao diện.
  String get statusTitle {
    switch (level) {
      case OcrClarityLevel.clear:
        return 'Ảnh chụp rõ nét ($clarityScore%)';
      case OcrClarityLevel.slightlyBlurry:
        return 'Ảnh hơi mờ hoặc chữ nhỏ ($clarityScore%)';
      case OcrClarityLevel.severelyBlurry:
        return 'Ảnh bị mờ nhòe / nhiễu sáng ($clarityScore%)';
      case OcrClarityLevel.noText:
        return 'Không phát hiện chữ trên ảnh';
    }
  }
}
