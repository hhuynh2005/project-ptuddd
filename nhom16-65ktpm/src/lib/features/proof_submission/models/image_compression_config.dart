/// Các chế độ nén ảnh thích ứng khi chụp hoặc tải ảnh minh chứng (Sprint 4 - Giai đoạn 4).
enum ImageCompressionPreset {
  dataSaver,
  balanced,
  ocrSharp,
}

/// Cấu hình thông số kích thước và chất lượng nén ảnh minh chứng (Sprint 4 - Giai đoạn 4).
/// Giúp cân bằng giữa chống tràn bộ nhớ thiết bị và giữ độ sắc nét cho AI OCR đọc chữ nhỏ.
class ImageCompressionConfig {
  const ImageCompressionConfig({
    required this.preset,
    required this.maxWidth,
    required this.maxHeight,
    required this.imageQuality,
    required this.label,
    required this.description,
  });

  final ImageCompressionPreset preset;
  final double maxWidth;
  final double maxHeight;
  final int imageQuality;
  final String label;
  final String description;

  static const ImageCompressionConfig dataSaver = ImageCompressionConfig(
    preset: ImageCompressionPreset.dataSaver,
    maxWidth: 960,
    maxHeight: 960,
    imageQuality: 70,
    label: 'Tiết kiệm',
    description: 'Nhẹ bộ nhớ (~80-150KB), phù hợp chụp mặt đồng hồ chữ lớn.',
  );

  static const ImageCompressionConfig balanced = ImageCompressionConfig(
    preset: ImageCompressionPreset.balanced,
    maxWidth: 1280,
    maxHeight: 1280,
    imageQuality: 82,
    label: 'Cân bằng',
    description: 'Chuẩn mặc định (1280px, 82%), cân bằng tốc độ AI và dung lượng.',
  );

  static const ImageCompressionConfig ocrSharp = ImageCompressionConfig(
    preset: ImageCompressionPreset.ocrSharp,
    maxWidth: 1920,
    maxHeight: 1920,
    imageQuality: 92,
    label: 'Rõ chữ nhỏ',
    description: 'Độ nét cao (1920px, 92%), tối ưu đọc trang vở toán & màn hình code.',
  );

  static const List<ImageCompressionConfig> presets = [
    dataSaver,
    balanced,
    ocrSharp,
  ];

  static ImageCompressionConfig fromPreset(ImageCompressionPreset preset) {
    switch (preset) {
      case ImageCompressionPreset.dataSaver:
        return dataSaver;
      case ImageCompressionPreset.balanced:
        return balanced;
      case ImageCompressionPreset.ocrSharp:
        return ocrSharp;
    }
  }
}
