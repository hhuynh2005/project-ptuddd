import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/core/services/supabase_sync_service.dart';
import 'package:gooddeeds_fund/data/datasources/database_helper.dart';
import 'package:gooddeeds_fund/data/models/challenge_model.dart';
import 'package:gooddeeds_fund/data/models/fund_transaction_model.dart';
import 'package:gooddeeds_fund/data/models/proof_model.dart';
import 'package:gooddeeds_fund/data/models/user_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> _createFullSchemaTestDb() async {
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

        await db.execute('''
          CREATE TABLE ${DatabaseHelper.tableUsers} (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            studentId TEXT NOT NULL UNIQUE,
            email TEXT NOT NULL UNIQUE,
            role TEXT NOT NULL,
            avatar TEXT,
            password TEXT NOT NULL
          )
        ''');

        await DatabaseHelper.instance.createIndexesForTesting(db);
      },
    ),
  );
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SQLite Optimization & Integrity Tests (Issue #52)', () {
    late Database testDb;

    setUp(() async {
      testDb = await _createFullSchemaTestDb();
      await DatabaseHelper.instance.setDatabaseForTesting(testDb);
    });

    tearDown(() async {
      await DatabaseHelper.instance.setDatabaseForTesting(null);
      await testDb.close();
    });

    test('1. Tạo đầy đủ 6 SQLite Indexes và kiểm tra toàn vẹn 4 bảng thành công',
        () async {
      const user = UserModel(
        id: 'u_01',
        name: 'Lê Anh Tuấn',
        studentId: '2151060296',
        email: 'tuan.la@tlu.edu.vn',
        role: 'member',
        password: '123',
      );
      const challenge = ChallengeModel(
        id: 'ch_01',
        title: 'Dậy sớm đọc sách',
        description: 'Đọc sách 30 phút trước 6h sáng',
        rewardAmount: 20000,
        category: 'Kỷ luật',
        icon: 'alarm',
      );
      final proof = ProofModel(
        id: 'p_01',
        challengeId: challenge.id,
        challengeTitle: challenge.title,
        memberName: user.name,
        imagePath: '/local/proof_01.jpg',
        ocrExtractedText: '05:40 AM',
        submittedAt: DateTime(2026, 11, 29, 5, 40),
        status: ProofStatus.pending,
        rewardAmount: 20000,
      );

      await DatabaseHelper.instance.insertUser(user);
      await DatabaseHelper.instance.insertChallenge(challenge);
      await DatabaseHelper.instance.insertProof(proof);

      final creditResult =
          await DatabaseHelper.instance.approveProofAndCreditFund(proof.id);
      expect(creditResult.approved, isTrue);

      final report = await DatabaseHelper.instance.getDatabaseIntegrityReport();
      final tables = report['tables'] as Map<String, dynamic>;
      final financials = report['financials'] as Map<String, dynamic>;
      final integrity = report['integrity'] as Map<String, dynamic>;
      final indexes = report['activeIndexes'] as List<String>;

      expect(report['schemaVersion'], 3);
      expect(tables[DatabaseHelper.tableUsers], 1);
      expect(tables[DatabaseHelper.tableChallenges], 1);
      expect(tables[DatabaseHelper.tableProofs], 1);
      expect(tables[DatabaseHelper.tableFundTransactions], 1);

      expect(financials['totalIncome'], 20000.0);
      expect(financials['totalExpense'], 0.0);
      expect(financials['balance'], 20000.0);

      expect(integrity['orphanProofsCount'], 0);
      expect(integrity['orphanTransactionsCount'], 0);
      expect(integrity['duplicateProofCreditCount'], 0);
      expect(integrity['isHealthy'], isTrue);

      expect(
        indexes,
        containsAll([
          'idx_fund_tx_category',
          'idx_fund_tx_proof_id',
          'idx_fund_tx_type_created',
          'idx_proofs_challenge_id',
          'idx_proofs_status',
          'idx_users_email',
        ]),
      );
    });
  });

  group('SupabaseConfig & SupabaseRecordMapper Unit Tests', () {
    test('2. SupabaseConfig kiểm tra cấu hình và sinh đường dẫn Storage Bucket chuẩn',
        () {
      const emptyConfig = SupabaseConfig();
      expect(emptyConfig.isConfigured, isFalse);

      const validConfig = SupabaseConfig(
        projectUrl: 'https://gooddeeds-demo.supabase.co/',
        anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9',
      );
      expect(validConfig.isConfigured, isTrue);

      final objectPath = validConfig.buildStorageObjectPath(
        bucket: SupabaseConfig.receiptsBucket,
        fileName: 'receipt VCB#01.jpg',
        timestamp: DateTime(2026, 11, 29),
      );
      expect(objectPath, 'disbursement_receipts/2026/11/receipt_VCB_01.jpg');

      final publicUrl = validConfig.buildPublicStorageUrl(
        bucket: SupabaseConfig.receiptsBucket,
        objectPath: objectPath,
      );
      expect(
        publicUrl,
        'https://gooddeeds-demo.supabase.co/storage/v1/object/public/disbursement_receipts/2026/11/receipt_VCB_01.jpg',
      );
    });

    test('3. SupabaseRecordMapper ánh xạ hai chiều SQLite <-> PostgreSQL toàn vẹn',
        () {
      const challenge = ChallengeModel(
        id: 'ch_map',
        title: 'Chạy bộ 3km',
        description: 'Chạy bộ sáng sớm',
        rewardAmount: 25000,
        category: 'Sức khỏe',
        icon: 'directions_run',
      );
      final chRow = SupabaseRecordMapper.challengeToRow(challenge);
      expect(chRow['reward_amount'], 25000);
      expect(chRow['is_active'], true);
      expect(SupabaseRecordMapper.challengeFromRow(chRow).id, challenge.id);

      final tx = FundTransactionModel(
        id: 'tx_map',
        proofId: 'p_map',
        type: TransactionType.thu,
        amount: 25000,
        title: 'Tài trợ: Chạy bộ 3km',
        category: 'Sức khỏe',
        proofImagePath: 'proof_images/2026/11/p_map.jpg',
        note: 'Đã duyệt',
        recipientOrSponsor: 'Quỹ Bảo trợ',
        createdAt: DateTime(2026, 11, 29, 8, 0),
      );
      final txRow = SupabaseRecordMapper.transactionToRow(tx);
      expect(txRow['proof_id'], 'p_map');
      expect(txRow['recipient_or_sponsor'], 'Quỹ Bảo trợ');
      final restoredTx = SupabaseRecordMapper.transactionFromRow(txRow);
      expect(restoredTx.id, tx.id);
      expect(restoredTx.amount, tx.amount);
      expect(restoredTx.type, TransactionType.thu);
    });
  });

  group('SupabaseSyncService Offline-First Tests', () {
    late Database testDb;

    setUp(() async {
      testDb = await _createFullSchemaTestDb();
      await DatabaseHelper.instance.setDatabaseForTesting(testDb);
      await DatabaseHelper.instance.insertChallenge(
        const ChallengeModel(
          id: 'ch_sync',
          title: 'Gia sư tình thương',
          description: 'Dạy học 1 buổi',
          rewardAmount: 50000,
          category: 'Cộng đồng',
          icon: 'school',
        ),
      );
      await DatabaseHelper.instance.insertProof(
        ProofModel(
          id: 'p_sync',
          challengeId: 'ch_sync',
          challengeTitle: 'Gia sư tình thương',
          memberName: 'Lê Anh Tuấn',
          imagePath: '/local/p_sync.jpg',
          ocrExtractedText: 'Lớp học tình thương',
          submittedAt: DateTime(2026, 11, 29, 9, 0),
          status: ProofStatus.pending,
          rewardAmount: 50000,
        ),
      );
      await DatabaseHelper.instance.approveProofAndCreditFund('p_sync');
    });

    tearDown(() async {
      await DatabaseHelper.instance.setDatabaseForTesting(null);
      await testDb.close();
    });

    test('4. Chưa cấu hình Supabase trả về notConfigured và không gây lỗi offline',
        () async {
      final service = SupabaseSyncService(dbHelper: DatabaseHelper.instance);
      final result = await service.syncAll();

      expect(result.success, isFalse);
      expect(result.status, CloudSyncStatus.notConfigured);
    });

    test('5. Push thành công theo đúng thứ tự khóa ngoại và fallback an toàn khi mất mạng',
        () async {
      final pushedOrder = <String>[];
      const validConfig = SupabaseConfig(
        projectUrl: 'https://gooddeeds-demo.supabase.co',
        anonKey: 'anon-key-demo',
      );

      final onlineService = SupabaseSyncService(
        config: validConfig,
        dbHelper: DatabaseHelper.instance,
        remoteUpsertHandler: (tableName, rows) async {
          pushedOrder.add(tableName);
        },
      );

      final okResult = await onlineService.syncAll();
      expect(okResult.success, isTrue);
      expect(okResult.status, CloudSyncStatus.synced);
      expect(okResult.pushedChallenges, 1);
      expect(okResult.pushedProofs, 1);
      expect(okResult.pushedTransactions, 1);
      expect(okResult.totalPushed, 3);
      expect(pushedOrder, ['challenges', 'proofs', 'fund_transactions']);

      // Mô phỏng mất kết nối mạng -> fallback về offlineFallback an toàn
      final offlineService = SupabaseSyncService(
        config: validConfig,
        dbHelper: DatabaseHelper.instance,
        remoteUpsertHandler: (_, __) async =>
            throw Exception('SocketException: No internet'),
      );
      final fallbackResult = await offlineService.syncAll();
      expect(fallbackResult.success, isFalse);
      expect(fallbackResult.status, CloudSyncStatus.offlineFallback);
    });
  });
}
