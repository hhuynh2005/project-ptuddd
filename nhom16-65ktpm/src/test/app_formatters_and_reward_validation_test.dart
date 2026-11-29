import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/core/utils/app_formatters.dart';
import 'package:gooddeeds_fund/data/models/challenge_model.dart';
import 'package:gooddeeds_fund/data/models/fund_transaction_model.dart';
import 'package:gooddeeds_fund/data/models/proof_model.dart';

void main() {
  group('Task 7: AppFormatters Unit Tests', () {
    test('Định dạng phân cách hàng nghìn chuẩn Việt Nam', () {
      expect(AppFormatters.formatCurrency(0), '0 đ');
      expect(AppFormatters.formatCurrency(1000), '1.000 đ');
      expect(AppFormatters.formatCurrency(50000), '50.000 đ');
      expect(AppFormatters.formatCurrency(1250000), '1.250.000 đ');
      expect(AppFormatters.formatCurrency(50000, showSymbol: false), '50.000');
    });

    test('Định dạng kèm dấu Thu (+) và Chi (-)', () {
      expect(
        AppFormatters.formatCurrency(20000, withSign: true, isIncome: true),
        '+20.000 đ',
      );
      expect(
        AppFormatters.formatCurrency(500000, withSign: true, isIncome: false),
        '-500.000 đ',
      );
    });

    test('Định dạng rút gọn compact (K, M)', () {
      expect(AppFormatters.formatCompact(500), '500');
      expect(AppFormatters.formatCompact(25000), '25K');
      expect(AppFormatters.formatCompact(1500000), '1.5M');
      expect(AppFormatters.formatCompact(2000000), '2M');
    });

    test('Định dạng ngày tháng chuẩn dd/MM/yyyy', () {
      final date = DateTime(2026, 11, 28, 14, 30);
      expect(AppFormatters.formatDate(date), '28/11/2026');
      expect(AppFormatters.formatDateTime(date), '14:30 - 28/11/2026');
    });

    test('Chuyển đổi chuỗi nhập liệu tiền tệ (parseCurrency)', () {
      expect(AppFormatters.parseCurrency('50.000 đ'), 50000.0);
      expect(AppFormatters.parseCurrency('25,000'), 25000.0);
      expect(AppFormatters.parseCurrency('1000000'), 1000000.0);
      expect(AppFormatters.parseCurrency('abc'), isNull);
      expect(AppFormatters.parseCurrency(''), isNull);
    });

    test('Model tích hợp AppFormatters đồng bộ', () {
      const challenge = ChallengeModel(
        id: 'c1',
        title: 'Chạy bộ',
        description: 'Mô tả',
        rewardAmount: 25000,
        category: 'Sức khỏe',
        icon: 'directions_run',
      );
      expect(challenge.formattedRewardAmount, '25.000 đ');

      final txThu = FundTransactionModel(
        id: 'tx1',
        type: TransactionType.thu,
        amount: 50000,
        title: 'Tài trợ',
        category: 'Kỷ luật',
        recipientOrSponsor: 'Quỹ Bảo Trợ',
        createdAt: DateTime(2026, 11, 28, 9, 0),
      );
      expect(txThu.formattedAmount, '+50.000 đ');
      expect(txThu.formattedCreatedAt, '09:00 - 28/11/2026');

      final proof = ProofModel(
        id: 'p1',
        challengeId: 'c1',
        challengeTitle: 'Chạy bộ',
        memberName: 'Huỳnh',
        rewardAmount: 30000,
        imagePath: '/path/to/img.jpg',
        ocrExtractedText: 'Chạy bộ hoàn thành',
        submittedAt: DateTime(2026, 11, 28, 10, 15),
      );
      expect(proof.formattedRewardAmount, '30.000 đ');
      expect(proof.formattedSubmittedAt, '10:15 - 28/11/2026');
    });
  });

  group('Task 6: Ràng buộc số tiền thưởng thử thách (rewardAmount)', () {
    test('Số tiền < 1.000 đ không hợp lệ', () {
      final reward = AppFormatters.parseCurrency('500');
      final isValid = reward != null && reward >= 1000;
      expect(isValid, isFalse);
    });

    test('Số tiền = 0 hoặc âm không hợp lệ', () {
      final rewardZero = AppFormatters.parseCurrency('0');
      final isValidZero = rewardZero != null && rewardZero >= 1000;
      expect(isValidZero, isFalse);
    });

    test('Số tiền >= 1.000 đ hợp lệ', () {
      final rewardValid = AppFormatters.parseCurrency('20.000 đ');
      expect(rewardValid, 20000.0);
      final isValid = rewardValid != null && rewardValid >= 1000 && rewardValid <= 50000000;
      expect(isValid, isTrue);
    });
  });
}
