import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/data/models/proof_model.dart';
import 'package:gooddeeds_fund/features/proof_submission/widgets/submitted_proof_history_list.dart';

void main() {
  group('SubmittedProofHistoryList Widget Tests (Sprint 4 - Stage 5)', () {
    testWidgets('Hiển thị thông báo trạng thái rỗng khi chưa có minh chứng nào', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubmittedProofHistoryList(proofs: []),
          ),
        ),
      );

      expect(find.text('Minh chứng đã lưu trên máy (0)'), findsOneWidget);
      expect(
        find.textContaining('Chưa có minh chứng nào được lưu'),
        findsOneWidget,
      );
    });

    testWidgets('Hiển thị đầy đủ 3 trạng thái Chờ duyệt, Đã duyệt và Từ chối', (
      WidgetTester tester,
    ) async {
      final now = DateTime(2026, 12, 8, 5, 45);
      final sampleProofs = [
        ProofModel(
          id: 'p_1',
          challengeId: 'ch_01',
          challengeTitle: 'Dậy sớm trước 6:00 sáng',
          memberName: 'Nguyễn Trung Kiên',
          imagePath: 'mock://proof_1.jpg',
          ocrExtractedText: '05:45 AM - Ôn tập Flutter',
          detectedTime: '05:45',
          submittedAt: now,
          status: ProofStatus.pending,
          rewardAmount: 20000,
        ),
        ProofModel(
          id: 'p_2',
          challengeId: 'ch_02',
          challengeTitle: 'Gia sư dạy học cho trẻ em',
          memberName: 'Nguyễn Trung Kiên',
          imagePath: 'mock://proof_2.jpg',
          ocrExtractedText: '19:00 - Lớp học tình thương',
          detectedTime: '19:00',
          submittedAt: now,
          status: ProofStatus.approved,
          rewardAmount: 50000,
        ),
        ProofModel(
          id: 'p_3',
          challengeId: 'ch_03',
          challengeTitle: 'Giải 5 bài toán tư duy',
          memberName: 'Nguyễn Trung Kiên',
          imagePath: 'mock://proof_3.jpg',
          ocrExtractedText: '',
          submittedAt: now,
          status: ProofStatus.rejected,
          rewardAmount: 30000,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SubmittedProofHistoryList(proofs: sampleProofs),
            ),
          ),
        ),
      );

      expect(find.text('Minh chứng đã lưu trên máy (3)'), findsOneWidget);
      expect(find.text('Chờ duyệt'), findsOneWidget);
      expect(find.text('Đã duyệt'), findsOneWidget);
      expect(find.text('Từ chối'), findsOneWidget);
      expect(find.textContaining('05:45 AM - Ôn tập Flutter'), findsOneWidget);
    });
  });
}
