import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/data/datasources/database_helper.dart';
import 'package:gooddeeds_fund/data/models/challenge_model.dart';
import 'package:gooddeeds_fund/data/models/fund_transaction_model.dart';
import 'package:gooddeeds_fund/data/models/proof_model.dart';
import 'package:gooddeeds_fund/data/services/data_backup_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> _openBackupTestDb() async {
  return await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE ${DatabaseHelper.tableChallenges} (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            rewardAmount REAL NOT NULL,
            category TEXT NOT NULL,
            icon TEXT NOT NULL,
            isActive INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE ${DatabaseHelper.tableProofs} (
            id TEXT PRIMARY KEY,
            challengeId TEXT NOT NULL,
            challengeTitle TEXT NOT NULL,
            memberName TEXT NOT NULL,
            imagePath TEXT NOT NULL,
            ocrExtractedText TEXT,
            detectedTime TEXT,
            submittedAt TEXT NOT NULL,
            status TEXT NOT NULL,
            rewardAmount REAL NOT NULL,
            note TEXT,
            adminFeedback TEXT,
            FOREIGN KEY (challengeId) REFERENCES ${DatabaseHelper.tableChallenges} (id)
          )
        ''');

        await db.execute('''
          CREATE TABLE ${DatabaseHelper.tableFundTransactions} (
            id TEXT PRIMARY KEY,
            proofId TEXT,
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            proofImagePath TEXT,
            note TEXT,
            recipientOrSponsor TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            FOREIGN KEY (proofId) REFERENCES ${DatabaseHelper.tableProofs} (id)
          )
        ''');
      },
    ),
  );
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('DataBackupService & DatabaseHelper JSON Backup/Restore Tests', () {
    late Database testDb;
    late DataBackupService backupService;

    const sampleChallenge = ChallengeModel(
      id: 'ch_bk_01',
      title: 'Dậy sớm đọc sách',
      description: 'Đọc sách 30 phút trước 6h00',
      rewardAmount: 30000,
      category: 'Kỷ luật',
      icon: 'alarm',
    );

    final sampleProof = ProofModel(
      id: 'p_bk_01',
      challengeId: 'ch_bk_01',
      challengeTitle: 'Dậy sớm đọc sách',
      memberName: 'Lê Anh Tuấn',
      imagePath: '/local/proof_bk_01.jpg',
      ocrExtractedText: '05:30 AM',
      submittedAt: DateTime(2026, 11, 29, 5, 30),
      status: ProofStatus.pending,
      rewardAmount: 30000,
    );

    setUp(() async {
      testDb = await _openBackupTestDb();
      await DatabaseHelper.instance.setDatabaseForTesting(testDb);
      backupService = DataBackupService(dbHelper: DatabaseHelper.instance);

      await DatabaseHelper.instance.insertChallenge(sampleChallenge);
      await DatabaseHelper.instance.insertProof(sampleProof);
      await DatabaseHelper.instance.approveProofAndCreditFund(sampleProof.id);
      await DatabaseHelper.instance.insertTransaction(
        FundTransactionModel(
          id: 'tx_bk_exp_01',
          type: TransactionType.chi,
          amount: 10000,
          title: 'Mua vở tặng học sinh',
          category: 'Giáo dục',
          recipientOrSponsor: 'Trường Nậm Cần',
          createdAt: DateTime(2026, 11, 29, 10, 0),
        ),
      );
    });

    tearDown(() async {
      await DatabaseHelper.instance.setDatabaseForTesting(null);
      await testDb.close();
    });

    test('1. exportToJsonString xuất đúng metadata và đủ 3 bảng dữ liệu',
        () async {
      final jsonStr = await backupService.exportToJsonString();
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;

      expect(decoded['appName'], 'GoodDeeds Fund');
      expect(decoded['schemaVersion'], 3);
      expect(decoded['exportedAt'], isNotNull);

      final summary = decoded['summary'] as Map<String, dynamic>;
      expect(summary['challengesCount'], 1);
      expect(summary['proofsCount'], 1);
      expect(summary['transactionsCount'], 2);
    });

    test(
        '2. Export ra tệp .json thật -> xóa sạch DB -> Import khôi phục toàn vẹn 100% số dư',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('gooddeeds_bk_');
      try {
        final exportRes = await backupService.exportToJsonFile(
          customDirectoryPath: tempDir.path,
        );

        expect(exportRes.savedPath, isNotNull);
        expect(await File(exportRes.savedPath!).exists(), isTrue);
        expect(exportRes.fileSizeBytes, greaterThan(0));
        expect(exportRes.totalRecords, 4);

        // Xóa sạch toàn bộ 3 bảng trong SQLite
        await testDb.delete(DatabaseHelper.tableFundTransactions);
        await testDb.delete(DatabaseHelper.tableProofs);
        await testDb.delete(DatabaseHelper.tableChallenges);
        expect(await DatabaseHelper.instance.getBalance(), 0.0);

        // Khôi phục từ tệp JSON vừa xuất
        final restoreRes = await backupService.importFromJsonFile(
          exportRes.savedPath!,
          clearExisting: true,
        );

        expect(restoreRes.success, isTrue);
        expect(restoreRes.challengesRestored, 1);
        expect(restoreRes.proofsRestored, 1);
        expect(restoreRes.transactionsRestored, 2);

        // Xác minh toàn vẹn số dư: Thu 30.000 - Chi 10.000 = 20.000
        expect(await DatabaseHelper.instance.getTotalIncome(), 30000.0);
        expect(await DatabaseHelper.instance.getTotalExpense(), 10000.0);
        expect(await DatabaseHelper.instance.getBalance(), 20000.0);
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });

    test('3. Import lặp lại nhiều lần không gây trùng ID hay sai lệch số dư',
        () async {
      final jsonStr = await backupService.exportToJsonString();

      final r1 = await backupService.importFromJsonString(jsonStr);
      final r2 = await backupService.importFromJsonString(jsonStr);

      expect(r1.success, isTrue);
      expect(r2.success, isTrue);
      expect((await DatabaseHelper.instance.getAllTransactions()).length, 2);
      expect(await DatabaseHelper.instance.getBalance(), 20000.0);
    });

    test('4. Bắt lỗi an toàn khi JSON hỏng, rỗng hoặc không tìm thấy tệp',
        () async {
      final emptyRes = await backupService.importFromJsonString('   ');
      expect(emptyRes.success, isFalse);

      final invalidJsonRes =
          await backupService.importFromJsonString('{not-valid-json');
      expect(invalidJsonRes.success, isFalse);

      final missingDataRes =
          await backupService.importFromJsonString('{"appName":"Test"}');
      expect(missingDataRes.success, isFalse);

      final missingFileRes = await backupService
          .importFromJsonFile('/non_existent_folder/backup_missing.json');
      expect(missingFileRes.success, isFalse);
    });
  });
}
