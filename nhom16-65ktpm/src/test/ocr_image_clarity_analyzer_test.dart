import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/features/proof_submission/data/mock_ocr_samples.dart';
import 'package:gooddeeds_fund/features/proof_submission/mlkit_ocr_service.dart';
import 'package:gooddeeds_fund/features/proof_submission/models/ocr_clarity_assessment.dart';
import 'package:gooddeeds_fund/features/proof_submission/services/ocr_image_clarity_analyzer.dart';
import 'package:gooddeeds_fund/features/proof_submission/services/proof_image_storage_service.dart';
import 'package:gooddeeds_fund/features/proof_submission/services/proof_validation_helper.dart';

void main() {
  group('OcrImageClarityAnalyzer Unit Tests (Sprint 4 - Stage 3)', () {
    const analyzer = OcrImageClarityAnalyzer();
    const validationHelper = ProofValidationHelper();

    test('Phân loại OcrClarityLevel.noText khi ảnh tối hoặc không có chữ', () {
      final assessment = analyzer.analyze('   ');
      expect(assessment.level, OcrClarityLevel.noText);
      expect(assessment.clarityScore, 0);
      expect(assessment.requiresAttention, isTrue);
      expect(assessment.retakeTips, isNotEmpty);
    });

    test('Phân loại OcrClarityLevel.severelyBlurry khi ảnh mờ chỉ toàn ký tự nhiễu', () {
      final blurrySample = mockOcrSamples.firstWhere(
        (s) => s.id == 'sample_blurry_noise',
      );
      final assessment = analyzer.analyze(blurrySample.sampleText);

      expect(assessment.level, OcrClarityLevel.severelyBlurry);
      expect(assessment.requiresAttention, isTrue);
      expect(assessment.alphanumericRatio, lessThan(0.45));
    });

    test('Phân loại OcrClarityLevel.slightlyBlurry khi chữ quá ít hoặc file quá nhỏ', () {
      final assessment = analyzer.analyze('05:30 AM', imageSizeBytes: 3000);
      expect(assessment.level, OcrClarityLevel.slightlyBlurry);
      expect(assessment.requiresAttention, isTrue);
    });

    test('Phân loại OcrClarityLevel.clear khi ảnh rõ nét nhiều từ có nghĩa', () {
      final clearSample = mockOcrSamples.firstWhere(
        (s) => s.id == 'sample_early_valid',
      );
      final assessment = analyzer.analyze(
        clearSample.sampleText,
        imageSizeBytes: 150 * 1024,
      );

      expect(assessment.level, OcrClarityLevel.clear);
      expect(assessment.requiresAttention, isFalse);
      expect(assessment.clarityScore, greaterThanOrEqualTo(75));
    });

    test('ProofValidationHelper bổ sung cảnh báo khi ảnh bị mờ nhòe nhiễu ký tự', () async {
      final ocrService = MlKitOcrService();
      final blurrySample = mockOcrSamples.firstWhere(
        (s) => s.id == 'sample_blurry_noise',
      );
      final scanResult = ocrService.analyzeText(
        blurrySample.sampleText,
        targetChallengeId: 'ch_01',
      );

      final check = validationHelper.evaluate(
        memberName: 'Nguyễn Trung Kiên',
        selectedChallengeId: 'ch_01',
        selectedChallengeTitle: 'Dậy sớm trước 6:00 sáng',
        storedImage: StoredProofImage(
          savedPath: '/tmp/blurry.jpg',
          fileName: 'blurry.jpg',
          fileSizeBytes: 80 * 1024,
          savedAt: DateTime(2026, 11, 29, 5, 45),
        ),
        imageIntegrity: const ImageIntegrityResult(isValid: true),
        ocrResult: scanResult,
      );

      expect(check.hasWarnings, isTrue);
      expect(
        check.warnings.any((w) => w.contains('nhiễu') || w.contains('mờ')),
        isTrue,
      );
      await ocrService.dispose();
    });
  });
}
