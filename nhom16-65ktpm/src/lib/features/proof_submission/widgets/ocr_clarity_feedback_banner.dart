import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/ocr_clarity_assessment.dart';

/// Banner phản hồi trực quan khi phát hiện ảnh chụp bị mờ, nhiễu sáng hoặc không có chữ (Sprint 4 - Giai đoạn 3).
/// Tự động ẩn khi ảnh đã đạt độ rõ nét tốt ([OcrClarityLevel.clear]).
class OcrClarityFeedbackBanner extends StatelessWidget {
  const OcrClarityFeedbackBanner({
    super.key,
    required this.assessment,
    this.onRetakeCamera,
  });

  final OcrClarityAssessment assessment;
  final VoidCallback? onRetakeCamera;

  (Color, IconData) _resolveStyle() {
    switch (assessment.level) {
      case OcrClarityLevel.noText:
      case OcrClarityLevel.severelyBlurry:
        return (AppColors.danger, Icons.blur_on_rounded);
      case OcrClarityLevel.slightlyBlurry:
        return (AppColors.warning, Icons.tips_and_updates_outlined);
      case OcrClarityLevel.clear:
        return (AppColors.success, Icons.check_circle_outline);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!assessment.requiresAttention) {
      return const SizedBox.shrink();
    }

    final (accentColor, iconData) = _resolveStyle();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(iconData, color: accentColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  assessment.statusTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            assessment.summaryMessage,
            style: const TextStyle(fontSize: 13),
          ),
          if (assessment.retakeTips.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...assessment.retakeTips.map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        tip,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (onRetakeCamera != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: onRetakeCamera,
                icon: const Icon(Icons.camera_enhance_outlined, size: 18),
                label: const Text('Chụp lại ảnh rõ nét hơn'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
