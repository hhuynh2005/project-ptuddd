import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/features/proof_submission/mlkit_ocr_service.dart';
import 'package:gooddeeds_fund/features/proof_submission/models/ocr_performance_metrics.dart';
import 'package:gooddeeds_fund/features/proof_submission/widgets/ocr_result_analysis_card.dart';

void main() {
  group('OcrResultAnalysisCard Widget Tests (Sprint 4 - Stage 5)', () {
    testWidgets('Hiển thị điểm tin cậy AI, huy hiệu tốc độ Cache và kích hoạt Auto-fill', (
      WidgetTester tester,
    ) async {
      final ocrService = MlKitOcrService();
      final result = ocrService.analyzeText(
        '05:42 AM - 22/11/2026\nÔn tập Lập trình Flutter',
        targetChallengeId: 'ch_01',
        performanceMetrics: const OcrPerformanceMetrics(
          processingDurationMs: 2,
          isFromCache: true,
        ),
      );

      var autoFillTapped = false;
      var suggestedTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: OcrResultAnalysisCard(
                result: result,
                selectedChallengeId: 'ch_02',
                suggestedChallengeTitle: 'Dậy sớm trước 6:00 sáng',
                onApplySuggestedChallenge: () => suggestedTapped = true,
                onAutoFillNote: () => autoFillTapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.textContaining('Giờ ảnh: 05:42'), findsOneWidget);
      expect(find.text('2ms • Cache'), findsOneWidget);
      expect(find.text('Tự động điền vào ghi chú'), findsOneWidget);

      await tester.tap(find.text('Tự động điền vào ghi chú'));
      await tester.pump();
      expect(autoFillTapped, isTrue);

      if (find.text('Chuyển sang thử thách gợi ý').evaluate().isNotEmpty) {
        await tester.tap(find.text('Chuyển sang thử thách gợi ý'));
        await tester.pump();
        expect(suggestedTapped, isTrue);
      }

      await ocrService.dispose();
    });
  });
}
