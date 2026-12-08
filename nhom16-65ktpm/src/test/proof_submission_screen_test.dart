import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/features/proof_submission/proof_submission_screen.dart';
import 'package:gooddeeds_fund/features/proof_submission/widgets/proof_image_preview_card.dart';

void main() {
  group('ProofSubmissionScreen Integration Widget Tests (Sprint 4 - Stage 5)', () {
    testWidgets('Hiển thị đầy đủ form, đổi chế độ nén ảnh và tự động điền ghi chú từ AI OCR', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProofSubmissionScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Kiểm tra các thành phần cốt lõi trên màn hình
      expect(find.text('1. Thông tin thử thách & Người nộp'), findsOneWidget);
      expect(find.text('Chế độ nén & độ nét ảnh chụp'), findsOneWidget);
      expect(find.byKey(ProofImagePreviewCard.cameraButtonKey), findsOneWidget);
      expect(find.byKey(ProofImagePreviewCard.galleryButtonKey), findsOneWidget);

      // 2. Chọn chế độ nén "Rõ chữ nhỏ" (ưu tiên OCR)
      final sharpChip = find.text('Rõ chữ nhỏ');
      await tester.ensureVisible(sharpChip);
      await tester.tap(sharpChip);
      await tester.pumpAndSettle();
      expect(find.textContaining('1920px, 92%'), findsOneWidget);

      // 3. Cuộn tới nút "Tự động điền vào ghi chú" và kiểm tra điền dữ liệu
      final autoFillBtn = find.text('Tự động điền vào ghi chú');
      await tester.ensureVisible(autoFillBtn);
      await tester.pumpAndSettle();
      await tester.tap(autoFillBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('Check-in lúc 05:42'), findsOneWidget);
    });
  });
}
