/// Bộ tiền xử lý và khử nhiễu văn bản AI OCR (Sprint 4 - Giai đoạn 2).
/// Xử lý các lỗi nhận diện ký tự thường gặp khi chụp đồng hồ LED 7 thanh,
/// màn hình điện tử bị lóa sáng hoặc ảnh chụp bàn học thiếu sáng.
class OcrTextNormalizer {
  const OcrTextNormalizer();

  /// Nhận diện dòng chỉ chứa ký hiệu nhiễu rìa ảnh (không có chữ cái hoặc chữ số nào).
  static final RegExp _pureNoiseLinePattern = RegExp(
    r'^[^a-zA-Z0-9À-ỹ]+$',
  );

  /// Nhận diện ngày tháng phân cách bằng dấu chấm (vd: 29.11.2026 -> 29/11/2026).
  static final RegExp _dotDatePattern = RegExp(
    r'\b(0?[1-9]|[12]\d|3[01])\.(0?[1-9]|1[0-2])\.(20\d{2})\b',
  );

  /// Nhận diện cụm giờ đồng hồ bị lóa/nhầm ký tự O, o, I, l và dấu ; hoặc .
  /// Ví dụ: 'O5;3O', '05;42', 'I9:I5', '05.42 AM' (không khớp với '3.45 km').
  static final RegExp _noisyClockTokenPattern = RegExp(
    r'\b([0-2OoIl]?[0-9OoIl])[;:hH\.]([0-5OoIl][0-9OoIl])(?=\s*(?:AM|PM|am|pm)\b|(?!\s*km\b)\b)',
  );

  static final RegExp _multiSpacesPattern = RegExp(r'[ \t]{2,}');

  /// Làm sạch văn bản thô từ OCR: lọc dòng rác rìa ảnh và chuẩn hóa khoảng trắng.
  String cleanRawText(String rawText) {
    if (rawText.trim().isEmpty) return '';

    final cleanedLines = <String>[];
    for (final rawLine in rawText.split(RegExp(r'\r?\n'))) {
      final trimmed = rawLine.trim();
      if (trimmed.isEmpty) continue;
      if (_pureNoiseLinePattern.hasMatch(trimmed)) continue;
      cleanedLines.add(trimmed.replaceAll(_multiSpacesPattern, ' '));
    }

    return cleanedLines.join('\n');
  }

  /// Khử nhiễu chuyên biệt cho cụm giờ đồng hồ LED 7 thanh và ngày tháng.
  String normalizeTimeTokens(String rawText) {
    final cleaned = cleanRawText(rawText);
    if (cleaned.isEmpty) return '';

    // 1. Chuẩn hóa ngày tháng dùng dấu chấm trước để không nhầm với giờ đồng hồ.
    final dateNormalized = cleaned.replaceAllMapped(_dotDatePattern, (match) {
      return '${match.group(1)}/${match.group(2)}/${match.group(3)}';
    });

    // 2. Sửa các ký tự chữ bị nhận diện nhầm thành số trong cụm giờ đồng hồ.
    return dateNormalized.replaceAllMapped(_noisyClockTokenPattern, (match) {
      final rawHour = _replaceMisreadDigits(match.group(1)!);
      final rawMinute = _replaceMisreadDigits(match.group(2)!);

      final hourVal = int.tryParse(rawHour);
      final minVal = int.tryParse(rawMinute);
      if (hourVal == null ||
          minVal == null ||
          hourVal > 23 ||
          minVal > 59) {
        return match.group(0)!;
      }

      // Nếu phân tách bằng dấu chấm '.' nhưng không có số 0 đứng đầu giờ (vd: '3.45')
      // và không đi kèm AM/PM thì giữ nguyên để tránh sửa nhầm số thập phân.
      final fullToken = match.group(0)!;
      if (fullToken.contains('.') && rawHour.length == 1) {
        return fullToken;
      }

      return '${hourVal.toString().padLeft(2, '0')}:${minVal.toString().padLeft(2, '0')}';
    });
  }

  /// Chuẩn hóa văn bản bài làm để tăng độ chính xác khi đối chiếu từ khóa và chỉ số.
  String normalizeForMatching(String rawText) {
    final cleaned = cleanRawText(rawText);
    if (cleaned.isEmpty) return '';
    return cleaned
        .replaceAll(RegExp(r'[\|\~`\^]+'), ' ')
        .replaceAll(_multiSpacesPattern, ' ')
        .trim();
  }

  String _replaceMisreadDigits(String token) {
    return token
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('l', '1');
  }
}
