import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models/proof_model.dart';
import 'proof_image_view.dart';

// Thẻ minh chứng trong danh sách chờ duyệt với giao diện rõ nét,
// hỗ trợ nút Duyệt nhanh / Từ chối trực tiếp ngay trên thẻ hoặc bấm vào để xem ảnh chi tiết.
class ProofCard extends StatelessWidget {
  const ProofCard({
    super.key,
    required this.proof,
    required this.timeText,
    required this.onTap,
    this.onApprove,
    this.onReject,
  });

  final ProofModel proof;
  final String timeText;
  final VoidCallback onTap;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    child: Text(
                      proof.memberName.isNotEmpty ? proof.memberName[0] : '?',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          proof.challengeTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${proof.memberName} • $timeText',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.green.shade400,
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      '+${NumberFormat.decimalPattern('vi_VN').format(proof.rewardAmount.round())} đ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isDark
                            ? Colors.greenAccent.shade200
                            : Colors.green.shade800,
                      ),
                    ),
                  ),
                ],
              ),
              if (proof.imagePath.trim().isNotEmpty &&
                  !proof.imagePath.trim().startsWith('mock://')) ...[
                const SizedBox(height: 10),
                ProofImageView(
                  imagePath: proof.imagePath,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  borderRadius: 12,
                ),
              ],
              if (proof.note.isNotEmpty ||
                  (proof.ocrExtractedText?.isNotEmpty ?? false)) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.description_outlined,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          proof.note.isNotEmpty
                              ? proof.note
                              : 'OCR: ${proof.ocrExtractedText}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(
                          color: Colors.redAccent, width: 0.8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: onReject ?? onTap,
                    icon: const Icon(Icons.close_rounded, size: 15),
                    label:
                        const Text('Từ chối', style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.teal.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: onApprove ?? onTap,
                    icon: const Icon(Icons.check_circle_outline_rounded,
                        size: 15),
                    label: const Text(
                      'Duyệt ngay',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
