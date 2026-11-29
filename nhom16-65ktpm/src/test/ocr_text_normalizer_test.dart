import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/features/proof_submission/data/mock_ocr_samples.dart';
import 'package:gooddeeds_fund/features/proof_submission/services/ocr_homework_matcher.dart';
import 'package:gooddeeds_fund/features/proof_submission/services/ocr_text_normalizer.dart';
import 'package:gooddeeds_fund/features/proof_submission/services/ocr_time_extractor.dart';

void main() {
  group('OcrTextNormalizer Unit Tests (Sprint 4 - Stage 2)', () {
    const normalizer = OcrTextNormalizer();
    const timeExtractor = OcrTimeExtractor();
    const homeworkMatcher = OcrHomeworkMatcher();

    test('Khử nhiễu ký tự chữ O/I và dấu chấm phẩy trên đồng hồ LED 7 thanh', () {
      const noisyLed = '~^*|_\nO5;3O AM - 29.11.2026\nBàn học buổi sáng';
      final normalized = normalizer.normalizeTimeTokens(noisyLed);

      expect(normalized, contains('05:30 AM'));
      expect(normalized, contains('29/11/2026'));
      expect(normalized.contains('~^*|_'), isFalse);

      final extracted = timeExtractor.extract(noisyLed);
      expect(extracted.formattedTime24h, '05:30');
      expect(extracted.extractedDate, '29/11/2026');
      expect(extracted.isEarlyWakeUpValid, isTrue);
    });

    test('Sửa đúng chữ I/l bị nhầm thành số 1 trong giờ buổi tối I9:I5', () {
      const text = 'I9:I5 - Lớp học tình thương dạy kèm học sinh';
      final extracted = timeExtractor.extract(text);

      expect(extracted.formattedTime24h, '19:15');
      expect(extracted.periodLabel, 'Buổi tối');
    });

    test('Không làm hỏng số thập phân quãng đường chạy bộ 3.45 km', () {
      const stravaText = '06:15 - Strava\nDistance: 3.45 km | Pace: 5:40 /km';
      final normalized = normalizer.normalizeTimeTokens(stravaText);
      expect(normalized, contains('3.45 km'));

      final match = homeworkMatcher.matchHomeworkContent(
        stravaText,
        targetChallengeId: 'ch_04',
      );
      expect(match.homeworkMetrics['quang_duong'], '3.45 km');
    });

    test('Kiểm thử kịch bản mẫu đồng hồ LED bị lóa trong mockOcrSamples', () {
      final glareSample = mockOcrSamples.firstWhere(
        (s) => s.id == 'sample_led_glare',
      );
      final timeInfo = timeExtractor.extract(glareSample.sampleText);
      expect(timeInfo.formattedTime24h, '05:30');
      expect(timeInfo.isEarlyWakeUpValid, isTrue);
    });
  });
}
