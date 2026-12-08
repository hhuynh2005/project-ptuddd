import 'package:path/path.dart' as p;

/// Đánh giá trạng thái sử dụng hạn mức lưu trữ ảnh minh chứng cục bộ (Sprint 4 - Giai đoạn 4).
class StorageQuotaStatus {
  const StorageQuotaStatus({
    required this.usedBytes,
    required this.maxBudgetBytes,
    required this.fileCount,
  });

  final int usedBytes;
  final int maxBudgetBytes;
  final int fileCount;

  /// Tỷ lệ bộ nhớ đã sử dụng (0.0 - 1.0+).
  double get usageRatio =>
      maxBudgetBytes > 0 ? usedBytes / maxBudgetBytes : 0.0;

  /// Cảnh báo khi dung lượng thư mục ảnh đã dùng từ 80% hạn mức trở lên.
  bool get isNearLimit => usageRatio >= 0.8 && usageRatio < 1.0;

  /// Đánh dấu khi dung lượng đã chạm hoặc vượt hạn mức cho phép.
  bool get isOverLimit => usageRatio >= 1.0;

  int get remainingBytes =>
      (maxBudgetBytes - usedBytes).clamp(0, maxBudgetBytes);
}

/// Dịch vụ quản lý hạn mức dung lượng và lọc tệp ảnh nháp mồ côi chống tràn bộ nhớ (Sprint 4 - Giai đoạn 4).
class ProofStorageQuotaManager {
  const ProofStorageQuotaManager({
    this.maxBudgetBytes = defaultMaxBudgetBytes,
  });

  /// Hạn mức lưu trữ khuyến nghị mặc định cho thư mục ảnh minh chứng cục bộ (50 MB).
  static const int defaultMaxBudgetBytes = 50 * 1024 * 1024;

  final int maxBudgetBytes;

  /// Tính toán trạng thái hạn mức dựa trên dung lượng hiện tại.
  StorageQuotaStatus evaluateQuota({
    required int currentTotalBytes,
    required int fileCount,
  }) {
    return StorageQuotaStatus(
      usedBytes: currentTotalBytes < 0 ? 0 : currentTotalBytes,
      maxBudgetBytes: maxBudgetBytes,
      fileCount: fileCount < 0 ? 0 : fileCount,
    );
  }

  /// Xác định danh sách đường dẫn tệp ảnh mồ côi (nằm trên đĩa nhưng không gắn với bất kỳ
  /// hồ sơ minh chứng nào trong cơ sở dữ liệu và cũng không phải ảnh nháp đang xem trước).
  List<String> findOrphanedImagePaths({
    required Iterable<String> allDiskFilePaths,
    required Iterable<String> referencedProofPaths,
    String? activeDraftPath,
  }) {
    final protectedNormalized = <String>{
      for (final ref in referencedProofPaths)
        if (ref.trim().isNotEmpty && !ref.startsWith('mock://'))
          _normalizePath(ref),
      if (activeDraftPath != null && activeDraftPath.trim().isNotEmpty)
        _normalizePath(activeDraftPath),
    };

    final orphans = <String>[];
    for (final diskPath in allDiskFilePaths) {
      if (diskPath.trim().isEmpty) continue;
      if (!protectedNormalized.contains(_normalizePath(diskPath))) {
        orphans.add(diskPath);
      }
    }
    return orphans;
  }

  String _normalizePath(String rawPath) {
    return p.normalize(rawPath.trim()).toLowerCase();
  }
}
