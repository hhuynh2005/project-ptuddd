import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/features/proof_submission/models/ocr_clarity_assessment.dart';
import 'package:gooddeeds_fund/features/proof_submission/widgets/ocr_clarity_feedback_banner.dart';

void main() {
  group('OcrClarityFeedbackBanner Widget Tests (Sprint 4 - Stage 5)', () {
    testWidgets('Ẩn hoàn toàn khi ảnh chụp đạt mức rõ nét OcrClarityLevel.clear', (
      WidgetTester tester,
    ) async {
      const clearAssessment = OcrClarityAssessment(
        level: OcrClarityLevel.clear,
        clarityScore: 92,
        alphanumericRatio: 0.9,
        meaningfulWordCount: 10,
        summaryMessage: 'Văn bản rõ nét.',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OcrClarityFeedbackBanner(assessment: clearAssessment),
          ),
        ),
      );

      expect(find.text('Chụp lại ảnh rõ nét hơn'), findsNothing);
    });

    testWidgets('Hiển thị cảnh báo, mẹo chụp lại và gọi callback khi ảnh bị mờ/không có chữ', (
      WidgetTester tester,
    ) async {
      var retakePressed = false;
      const blurryAssessment = OcrClarityAssessment(
        level: OcrClarityLevel.noText,
        clarityScore: 0,
        alphanumericRatio: 0.0,
        meaningfulWordCount: 0,
        summaryMessage: 'Không tìm thấy ký tự nào trên ảnh.',
        retakeTips: [
          'Bật đủ ánh sáng đèn bàn học.',
          'Giữ chắc điện thoại trước khi chụp.',
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OcrClarityFeedbackBanner(
              assessment: blurryAssessment,
              onRetakeCamera: () => retakePressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Không phát hiện chữ trên ảnh'), findsOneWidget);
      expect(find.text('Bật đủ ánh sáng đèn bàn học.'), findsOneWidget);

      await tester.tap(find.text('Chụp lại ảnh rõ nét hơn'));
      await tester.pump();
      expect(retakePressed, isTrue);
    });
  });
}
