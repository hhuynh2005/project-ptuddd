import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Hiển thị ảnh minh chứng từ đường dẫn cục bộ, asset hoặc URL mạng.
class ProofImageView extends StatelessWidget {
  const ProofImageView({
    super.key,
    required this.imagePath,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius = 12,
  });

  final String imagePath;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final trimmed = imagePath.trim();
    Widget child;

    if (trimmed.isEmpty || trimmed.startsWith('mock://')) {
      child = _buildPlaceholder(context, 'Chưa có ảnh minh chứng');
    } else if (trimmed.startsWith('http') ||
        trimmed.startsWith('blob:') ||
        trimmed.startsWith('data:image')) {
      child = Image.network(
        trimmed,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (_, _, _) =>
            _buildPlaceholder(context, 'Không tải được ảnh'),
      );
    } else if (trimmed.startsWith('assets/')) {
      child = Image.asset(
        trimmed,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (_, _, _) =>
            _buildPlaceholder(context, 'Không tìm thấy ảnh mẫu'),
      );
    } else if (!kIsWeb) {
      final file = File(trimmed);
      if (file.existsSync()) {
        child = Image.file(
          file,
          height: height,
          width: width,
          fit: fit,
          errorBuilder: (_, _, _) =>
              _buildPlaceholder(context, 'Lỗi đọc tệp ảnh'),
        );
      } else {
        child = _buildPlaceholder(context, 'Không tìm thấy tệp ảnh trên máy');
      }
    } else {
      child = _buildPlaceholder(context, 'Ảnh lưu cục bộ trên thiết bị');
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: width,
        child: child,
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context, String message) {
    return Container(
      height: height,
      width: width,
      color: Theme.of(context)
          .colorScheme
          .surfaceContainerHighest
          .withValues(alpha: 0.6),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: (height != null && height! < 90) ? 24 : 40,
              color: Colors.grey,
            ),
            if (height == null || height! >= 90) ...[
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
