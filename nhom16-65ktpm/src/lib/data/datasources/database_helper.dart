import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/database/database_factory_setup.dart';
import '../../core/services/supabase_sync_service.dart';
import '../models/challenge_model.dart';
import '../models/fund_transaction_model.dart';
import '../models/proof_model.dart';
import '../models/user_model.dart';
import '../services/proof_approval_credit_helper.dart';

/// DatabaseHelper - Quản lý lưu trữ SQLite đa nền tảng (Cross-Platform Storage)
/// Hỗ trợ mượt mà trên:
/// 1. Android / iOS (Mobile / Máy ảo Emulator) -> Native SQLite qua sqflite
/// 2. Windows / macOS / Linux (Desktop) -> sqflite_common_ffi
/// 3. Web (Chrome / Edge / Firefox) -> sqflite_common_ffi_web qua Wasm & Web Worker (lưu trữ IndexedDB)
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;
  static const String _dbName = 'gooddeeds_fund.db';
  static const int _dbVersion = 3;

  // Tên các bảng
  static const String tableChallenges = 'challenges';
  static const String tableProofs = 'proofs';
  static const String tableFundTransactions = 'fund_transactions';
  static const String tableUsers = 'users';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Khởi tạo databaseFactory tương ứng với nền tảng hiện tại (Desktop FFI / Web Wasm)
    setupDatabaseFactory();

    try {
      final dbPath = await getDatabasesPath();
      final path = kIsWeb ? _dbName : p.join(dbPath, _dbName);

      final db = await openDatabase(
        path,
        version: _dbVersion,
        onConfigure: (db) async {
          // Bật ràng buộc khóa ngoại trên SQLite
          try {
            await db.execute('PRAGMA foreign_keys = ON');
          } catch (_) {}
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );

      if (kIsWeb) {
        await _restoreWebSnapshotIfAny(db);
      }
      return db;
    } catch (e) {
      // Fallback an toàn cho môi trường test VM nếu chưa nạp driver
      debugPrint('[DatabaseHelper] Fallback mở database inMemory: $e');
      final fallbackDb = await openDatabase(
        inMemoryDatabasePath,
        version: _dbVersion,
        onCreate: _onCreate,
      );
      if (kIsWeb) {
        await _restoreWebSnapshotIfAny(fallbackDb);
      }
      return fallbackDb;
    }
  }

  static const String _webSnapshotKey = 'gooddeeds_web_snapshot';

  /// Lưu ảnh chụp dữ liệu vào localStorage trình duyệt (chỉ chạy trên Web)
  Future<void> _persistWebSnapshot() async {
    _autoSyncCloud();
    if (!kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = await exportToJsonMap();
      await prefs.setString(_webSnapshotKey, jsonEncode(data));
      debugPrint('[DatabaseHelper] Đã lưu snapshot web vào localStorage');
    } catch (e) {
      debugPrint('[DatabaseHelper] Lỗi lưu snapshot web: $e');
    }
  }

  /// Tự động đẩy dữ liệu lên Supabase Cloud ngầm không làm đơ giao diện
  void _autoSyncCloud() {
    try {
      final syncService = SupabaseSyncService(
        config: SupabaseConfig.fromEnvironment(),
      );
      if (syncService.config.isConfigured) {
        unawaited(syncService.syncAll().then((res) {
          if (res.success) {
            debugPrint('[AutoSync] Tự động đồng bộ Supabase Cloud thành công');
          }
        }));
      }
    } catch (_) {}
  }

  /// Khôi phục toàn vẹn dữ liệu từ localStorage khi người dùng bấm F5 trên Web
  Future<void> _restoreWebSnapshotIfAny(Database db) async {
    if (!kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_webSnapshotKey);
      if (raw != null && raw.isNotEmpty) {
        final payload = jsonDecode(raw) as Map<String, dynamic>;
        final rawData = payload['data'];
        if (rawData is Map<String, dynamic>) {
          final challenges = rawData[tableChallenges];
          final proofs = rawData[tableProofs];
          final txs = rawData[tableFundTransactions];

          await db.transaction((txn) async {
            if (challenges is List && challenges.isNotEmpty) {
              for (final c in challenges) {
                await txn.insert(
                  tableChallenges,
                  Map<String, dynamic>.from(c as Map),
                  conflictAlgorithm: ConflictAlgorithm.replace,
                );
              }
            }
            if (proofs is List && proofs.isNotEmpty) {
              for (final p in proofs) {
                await txn.insert(
                  tableProofs,
                  Map<String, dynamic>.from(p as Map),
                  conflictAlgorithm: ConflictAlgorithm.replace,
                );
              }
            }
            if (txs is List && txs.isNotEmpty) {
              for (final tx in txs) {
                await txn.insert(
                  tableFundTransactions,
                  Map<String, dynamic>.from(tx as Map),
                  conflictAlgorithm: ConflictAlgorithm.replace,
                );
              }
            }
          });
          debugPrint('[DatabaseHelper] Khôi phục thành công dữ liệu từ localStorage sau F5');
        }
      }
    } catch (e) {
      debugPrint('[DatabaseHelper] Lỗi đọc web snapshot: $e');
    }
  }

  /// Tạo cấu trúc 4 bảng: challenges, proofs, fund_transactions, users
  Future<void> _onCreate(Database db, int version) async {
    // 1. Bảng challenges
    await db.execute('''
      CREATE TABLE $tableChallenges (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        rewardAmount REAL NOT NULL,
        category TEXT NOT NULL,
        icon TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // 2. Bảng proofs
    await db.execute('''
      CREATE TABLE $tableProofs (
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
        FOREIGN KEY (challengeId) REFERENCES $tableChallenges (id)
      )
    ''');

    // 3. Bảng fund_transactions
    await db.execute('''
      CREATE TABLE $tableFundTransactions (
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
        FOREIGN KEY (proofId) REFERENCES $tableProofs (id)
      )
    ''');

    // 4. Bảng users
    await _createUsersTable(db);

    // 5. Tạo các chỉ mục (Indexes) tối ưu hóa hiệu năng truy vấn
    await _createIndexes(db);

    // Chèn dữ liệu mẫu ban đầu (Seed Data)
    await _seedInitialData(db);
    await _seedUsersData(db);
  }

  /// Tạo các chỉ mục SQLite cho các cột truy vấn thường xuyên trên 4 bảng
  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_proofs_status ON $tableProofs (status)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_proofs_challenge_id ON $tableProofs (challengeId)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_fund_tx_type_created ON $tableFundTransactions (type, createdAt DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_fund_tx_proof_id ON $tableFundTransactions (proofId)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_fund_tx_category ON $tableFundTransactions (category)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_users_email ON $tableUsers (email)',
    );
  }

  /// Hỗ trợ kiểm thử tạo indexes trên in-memory DB
  @visibleForTesting
  Future<void> createIndexesForTesting(Database db) => _createIndexes(db);

  /// Tạo bảng users lưu trữ tài khoản người dùng và phân quyền
  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableUsers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        studentId TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL UNIQUE,
        role TEXT NOT NULL,
        avatar TEXT,
        password TEXT NOT NULL
      )
    ''');
  }

  /// Nâng cấp CSDL khi version tăng
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createUsersTable(db);
      await _seedUsersData(db);
    }
    if (oldVersion < 3) {
      await _createIndexes(db);
    }
  }

  /// Nạp sẵn 4 tài khoản của 4 thành viên nhóm 16 vào SQLite
  Future<void> _seedUsersData(Database db) async {
    const defaultUsers = [
      UserModel(
        id: 'usr_01',
        name: 'Nguyễn Văn Huỳnh',
        studentId: '2351170599',
        email: 'huynh@gooddeeds.vn',
        role: 'admin',
        password: 'GoodDeeds@2026',
      ),
      UserModel(
        id: 'usr_02',
        name: 'Lê Anh Tuấn',
        studentId: '2151060296',
        email: 'latuan@gooddeeds.vn',
        role: 'member',
        password: 'GoodDeeds@2026',
      ),
      UserModel(
        id: 'usr_03',
        name: 'Nguyễn Trung Kiên',
        studentId: '2251172394',
        email: 'kien@gooddeeds.vn',
        role: 'member',
        password: 'GoodDeeds@2026',
      ),
      UserModel(
        id: 'usr_04',
        name: 'Trần Anh Tuấn',
        studentId: '2351170629',
        email: 'tatuan@gooddeeds.vn',
        role: 'member',
        password: 'GoodDeeds@2026',
      ),
    ];

    for (final u in defaultUsers) {
      await db.insert(
        tableUsers,
        u.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  /// Khởi tạo dữ liệu mẫu ban đầu cho chiến dịch
  Future<void> _seedInitialData(Database db) async {
    final now = DateTime.now();

    final defaultChallenges = [
      const ChallengeModel(
        id: 'ch_01',
        title: 'Dậy sớm trước 6:00 sáng',
        description: 'Chụp ảnh bàn học, đồng hồ hoặc app báo thức chứng minh bạn đã dậy và học bài trước 6h00.',
        rewardAmount: 20000,
        category: 'Kỷ luật',
        icon: 'wb_sunny',
      ),
      const ChallengeModel(
        id: 'ch_02',
        title: 'Gia sư dạy học cho trẻ em',
        description: 'Dạy kèm 1 buổi học (toán, tiếng Việt, tiếng Anh) cho các em nhỏ có hoàn cảnh khó khăn.',
        rewardAmount: 50000,
        category: 'Gia sư',
        icon: 'school',
      ),
      const ChallengeModel(
        id: 'ch_03',
        title: 'Giải 5 bài toán tư duy / code thuật toán',
        description: 'Chụp ảnh bài giải hoặc commit code trên nền tảng LeetCode/HackerRank rèn luyện tư duy.',
        rewardAmount: 30000,
        category: 'Học tập',
        icon: 'psychology',
      ),
      const ChallengeModel(
        id: 'ch_04',
        title: 'Chạy bộ 3km hoặc rèn luyện thể thao',
        description: 'Chụp ảnh màn hình ứng dụng Strava / Smartwatch ghi nhận hoạt động chạy bộ nâng cao sức khỏe.',
        rewardAmount: 25000,
        category: 'Sức khỏe',
        icon: 'directions_run',
      ),
    ];

    for (final ch in defaultChallenges) {
      await db.insert(tableChallenges, ch.toMap());
    }

    final initialTx = FundTransactionModel(
      id: 'tx_init_01',
      type: TransactionType.thu,
      amount: 2000000,
      title: 'Tài trợ mở quỹ từ Cựu sinh viên KTPM',
      category: 'Tài trợ mở quỹ',
      note: 'Khoản tài trợ ban đầu của cựu sinh viên khóa 60 cho GoodDeeds Fund',
      recipientOrSponsor: 'Cựu sinh viên Khoa CNTT',
      createdAt: now.subtract(const Duration(days: 10)),
    );
    await db.insert(tableFundTransactions, initialTx.toMap());

    // Nạp sẵn 2 minh chứng chờ duyệt (Pending) cho Lê Anh Tuấn và Nguyễn Trung Kiên
    final initialProofs = [
      ProofModel(
        id: 'proof_seed_01',
        challengeId: 'ch_01',
        challengeTitle: 'Dậy sớm trước 6:00 sáng',
        memberName: 'Lê Anh Tuấn',
        imagePath: 'assets/images/proof_morning_demo.png',
        ocrExtractedText: 'Bàn học lúc 05:30 sáng - Học bài GoodDeeds Fund',
        detectedTime: '05:30',
        submittedAt: now.subtract(const Duration(hours: 2)),
        status: ProofStatus.pending,
        rewardAmount: 20000,
        note: 'Em nộp minh chứng dậy sớm học bài môn PTUDDD ạ!',
      ),
      ProofModel(
        id: 'proof_seed_02',
        challengeId: 'ch_03',
        challengeTitle: 'Giải 5 bài toán tư duy / code thuật toán',
        memberName: 'Nguyễn Trung Kiên',
        imagePath: 'assets/images/proof_code_demo.png',
        ocrExtractedText: 'LeetCode Problem 120 Solved - Algorithm Accepted',
        detectedTime: '21:15',
        submittedAt: now.subtract(const Duration(hours: 1)),
        status: ProofStatus.pending,
        rewardAmount: 30000,
        note: 'Em vừa giải xong 5 bài toán thuật toán rèn luyện tư duy ạ.',
      ),
    ];

    for (final p in initialProofs) {
      await db.insert(
        tableProofs,
        p.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // ==========================================
  // 1. CRUD CHO BẢNG CHALLENGES
  // ==========================================
  Future<List<ChallengeModel>> getAllChallenges() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableChallenges);
    return maps.map((map) => ChallengeModel.fromMap(map)).toList();
  }

  Future<ChallengeModel?> getChallengeById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableChallenges,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return ChallengeModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertChallenge(ChallengeModel challenge) async {
    final db = await database;
    final id = await db.insert(
      tableChallenges,
      challenge.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _persistWebSnapshot();
    return id;
  }

  // ==========================================
  // 2. CRUD CHO BẢNG PROOFS
  // ==========================================
  Future<List<ProofModel>> getAllProofs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableProofs,
      orderBy: 'submittedAt DESC',
    );
    return maps.map((map) => ProofModel.fromMap(map)).toList();
  }

  Future<List<ProofModel>> getPendingProofs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableProofs,
      where: 'status = ?',
      whereArgs: [ProofStatus.pending.name],
      orderBy: 'submittedAt DESC',
    );
    return maps.map((map) => ProofModel.fromMap(map)).toList();
  }

  Future<int> insertProof(ProofModel proof) async {
    final db = await database;
    final id = await db.insert(
      tableProofs,
      proof.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _persistWebSnapshot();
    return id;
  }

  /// Hỗ trợ truyền cơ sở dữ liệu in-memory độc lập trong môi trường kiểm thử tự động.
  @visibleForTesting
  Future<void> setDatabaseForTesting(Database? testDb) async {
    _database = testDb;
  }

  /// Duyệt minh chứng & tự động cộng tiền THU vào quỹ (trả về kết quả chi tiết):
  /// 1. Kiểm tra tồn tại, trạng thái pending, số tiền thưởng > 0 và chống cộng trùng theo proofId
  /// 2. Truy vấn đúng danh mục (`category`) từ bảng `challenges`
  /// 3. Cập nhật trạng thái Proof sang 'approved' & tự động ghi nhận giao dịch THU đính kèm ảnh minh chứng
  /// 4. Tính toán số dư mới nhất ngay trong cùng SQLite transaction nguyên tử
  Future<ApprovalCreditResult> approveProofAndCreditFund(
    String proofId, {
    String? adminFeedback,
  }) async {
    final db = await database;
    final result = await db.transaction((txn) async {
      final List<Map<String, dynamic>> maps = await txn.query(
        tableProofs,
        where: 'id = ?',
        whereArgs: [proofId],
        limit: 1,
      );

      if (maps.isEmpty) {
        return const ApprovalCreditResult(
          approved: false,
          status: ApprovalCreditStatus.notFound,
          message: 'Không tìm thấy minh chứng cần phê duyệt.',
        );
      }

      final proof = ProofModel.fromMap(maps.first);

      if (!proof.isPending) {
        return const ApprovalCreditResult(
          approved: false,
          status: ApprovalCreditStatus.alreadyProcessed,
          message: 'Minh chứng này đã được xử lý trước đó.',
        );
      }

      if (proof.rewardAmount <= 0) {
        return const ApprovalCreditResult(
          approved: false,
          status: ApprovalCreditStatus.invalidRewardAmount,
          message: 'Số tiền thưởng của minh chứng phải lớn hơn 0.',
        );
      }

      // Chống cộng trùng tiền Thu nếu đã có giao dịch gắn với proofId này
      final existingTx = await txn.query(
        tableFundTransactions,
        columns: ['id'],
        where: 'proofId = ? AND type = ?',
        whereArgs: [proof.id, TransactionType.thu.name],
        limit: 1,
      );
      if (existingTx.isNotEmpty) {
        return const ApprovalCreditResult(
          approved: false,
          status: ApprovalCreditStatus.duplicateTransaction,
          message: 'Minh chứng này đã được cộng tiền Thu vào quỹ trước đó.',
        );
      }

      // Lấy đúng thông tin thử thách gốc để đồng bộ chính xác `category`
      ChallengeModel? challenge;
      final challengeMaps = await txn.query(
        tableChallenges,
        where: 'id = ?',
        whereArgs: [proof.challengeId],
        limit: 1,
      );
      if (challengeMaps.isNotEmpty) {
        challenge = ChallengeModel.fromMap(challengeMaps.first);
      }

      final normalizedFeedback =
          ProofApprovalCreditHelper.normalizeFeedback(adminFeedback);

      // Cập nhật trạng thái proof sang Approved (chỉ cập nhật khi vẫn đang Pending)
      final updatedCount = await txn.update(
        tableProofs,
        {
          'status': ProofStatus.approved.name,
          'adminFeedback': normalizedFeedback,
        },
        where: 'id = ? AND status = ?',
        whereArgs: [proofId, ProofStatus.pending.name],
      );

      if (updatedCount == 0) {
        return const ApprovalCreditResult(
          approved: false,
          status: ApprovalCreditStatus.alreadyProcessed,
          message: 'Minh chứng này đã được xử lý trước đó.',
        );
      }

      // Tự động sinh giao dịch THU chuẩn vào bảng `fund_transactions`
      final newTx = ProofApprovalCreditHelper.buildIncomeTransaction(
        proof: proof,
        challenge: challenge,
        adminFeedback: adminFeedback,
      );
      await txn.insert(tableFundTransactions, newTx.toMap());

      // Tính toán số dư quỹ mới nhất ngay trong transaction
      final incomeRes = await txn.rawQuery(
        'SELECT SUM(amount) as total FROM $tableFundTransactions WHERE type = ?',
        [TransactionType.thu.name],
      );
      final expenseRes = await txn.rawQuery(
        'SELECT SUM(amount) as total FROM $tableFundTransactions WHERE type = ?',
        [TransactionType.chi.name],
      );
      final totalIncome = (incomeRes.first['total'] as num?)?.toDouble() ?? 0.0;
      final totalExpense =
          (expenseRes.first['total'] as num?)?.toDouble() ?? 0.0;

      return ApprovalCreditResult(
        approved: true,
        status: ApprovalCreditStatus.credited,
        message:
            'Đã duyệt minh chứng của ${proof.memberName} và tự động cộng quỹ thành công.',
        transaction: newTx,
        newBalance: totalIncome - totalExpense,
      );
    });
    if (result.approved) {
      await _persistWebSnapshot();
    }
    return result;
  }

  /// Duyệt minh chứng (tương thích ngược trả về bool):
  /// 1. Cập nhật trạng thái Proof sang 'approved'
  /// 2. Tự động sinh bản ghi THU tương ứng trong bảng `fund_transactions`
  Future<bool> approveProof(String proofId, {String? adminFeedback}) async {
    final result = await approveProofAndCreditFund(
      proofId,
      adminFeedback: adminFeedback,
    );
    return result.approved;
  }

  /// Từ chối minh chứng kèm lý do
  Future<bool> rejectProof(String proofId, {required String reason}) async {
    final db = await database;
    final count = await db.update(
      tableProofs,
      {
        'status': ProofStatus.rejected.name,
        'adminFeedback': reason,
      },
      where: 'id = ? AND status = ?',
      whereArgs: [proofId, ProofStatus.pending.name],
    );
    if (count > 0) {
      await _persistWebSnapshot();
    }
    return count > 0;
  }

  // ==========================================
  // 3. CRUD CHO BẢNG FUND_TRANSACTIONS (SỔ QUỸ)
  // ==========================================
  Future<List<FundTransactionModel>> getAllTransactions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableFundTransactions,
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => FundTransactionModel.fromMap(map)).toList();
  }

  Future<int> insertTransaction(FundTransactionModel tx) async {
    final db = await database;
    final id = await db.insert(
      tableFundTransactions,
      tx.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _persistWebSnapshot();
    return id;
  }

  Future<double> getTotalIncome() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total FROM $tableFundTransactions WHERE type = ?
    ''', [TransactionType.thu.name]);
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalExpense() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total FROM $tableFundTransactions WHERE type = ?
    ''', [TransactionType.chi.name]);
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getBalance() async {
    final income = await getTotalIncome();
    final expense = await getTotalExpense();
    return income - expense;
  }

  Future<List<FundTransactionModel>> filterTransactions({
    TransactionType? type,
    String? category,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final db = await database;
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (type != null) {
      whereClauses.add('type = ?');
      whereArgs.add(type.name);
    }

    if (category != null && category.isNotEmpty) {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    if (fromDate != null) {
      whereClauses.add('createdAt >= ?');
      whereArgs.add(fromDate.toIso8601String());
    }

    if (toDate != null) {
      whereClauses.add('createdAt <= ?');
      whereArgs.add(toDate.toIso8601String());
    }

    final whereString = whereClauses.isNotEmpty ? whereClauses.join(' AND ') : null;

    final List<Map<String, dynamic>> maps = await db.query(
      tableFundTransactions,
      where: whereString,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'createdAt DESC',
    );

    return maps.map((map) => FundTransactionModel.fromMap(map)).toList();
  }

  // ==========================================
  // 4. CRUD CHO BẢNG USERS (TÀI KHOẢN & PHÂN QUYỀN)
  // ==========================================
  Future<List<UserModel>> getAllUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableUsers);
    return maps.map((map) => UserModel.fromMap(map)).toList();
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableUsers,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<UserModel?> authenticateUser(String account, String password) async {
    final db = await database;
    final cleanAccount = account.trim().toLowerCase();
    final cleanPassword = password.trim();

    final List<Map<String, dynamic>> maps = await db.query(
      tableUsers,
      where: 'LOWER(email) = ? OR studentId = ?',
      whereArgs: [cleanAccount, cleanAccount],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    final user = UserModel.fromMap(maps.first);

    // Xác thực mật khẩu: chỉ khớp chính xác mật khẩu đang lưu trong CSDL
    if (user.password == cleanPassword) {
      return user;
    }
    return null;
  }

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert(
      tableUsers,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateUserPassword(String userId, String newPassword) async {
    final db = await database;
    return await db.update(
      tableUsers,
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // ==========================================
  // 5. KIỂM TRA TOÀN VẸN & TỐI ƯU HÓA CSDL (DATA INTEGRITY)
  // ==========================================

  /// Kiểm tra toàn vẹn dữ liệu trên cả 4 bảng (`challenges`, `proofs`,
  /// `fund_transactions`, `users`), đối chiếu số dư và liệt kê các SQLite Indexes.
  Future<Map<String, dynamic>> getDatabaseIntegrityReport() async {
    final db = await database;

    Future<int> countRows(String table) async {
      final res = await db.rawQuery('SELECT COUNT(*) as cnt FROM $table');
      return (res.first['cnt'] as num?)?.toInt() ?? 0;
    }

    final challengesCount = await countRows(tableChallenges);
    final proofsCount = await countRows(tableProofs);
    final transactionsCount = await countRows(tableFundTransactions);
    final usersCount = await countRows(tableUsers);

    // Kiểm tra bản ghi mồ côi (vi phạm tham chiếu khóa ngoại)
    final orphanProofsRes = await db.rawQuery('''
      SELECT COUNT(*) as cnt FROM $tableProofs p
      LEFT JOIN $tableChallenges c ON p.challengeId = c.id
      WHERE c.id IS NULL
    ''');
    final orphanProofsCount =
        (orphanProofsRes.first['cnt'] as num?)?.toInt() ?? 0;

    final orphanTxRes = await db.rawQuery('''
      SELECT COUNT(*) as cnt FROM $tableFundTransactions t
      LEFT JOIN $tableProofs p ON t.proofId = p.id
      WHERE t.proofId IS NOT NULL AND p.id IS NULL
    ''');
    final orphanTransactionsCount =
        (orphanTxRes.first['cnt'] as num?)?.toInt() ?? 0;

    // Kiểm tra chống cộng trùng tiền Thu cho cùng một minh chứng
    final dupCreditRes = await db.rawQuery('''
      SELECT COUNT(*) as cnt FROM (
        SELECT proofId FROM $tableFundTransactions
        WHERE proofId IS NOT NULL AND type = ?
        GROUP BY proofId
        HAVING COUNT(*) > 1
      )
    ''', [TransactionType.thu.name]);
    final duplicateProofCreditCount =
        (dupCreditRes.first['cnt'] as num?)?.toInt() ?? 0;

    // Lấy danh sách các custom index đang hoạt động
    final indexRows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%' ORDER BY name",
    );
    final activeIndexes =
        indexRows.map((row) => row['name'] as String).toList();

    final totalIncome = await getTotalIncome();
    final totalExpense = await getTotalExpense();
    final balance = await getBalance();

    final isHealthy = orphanProofsCount == 0 &&
        orphanTransactionsCount == 0 &&
        duplicateProofCreditCount == 0;

    return {
      'schemaVersion': _dbVersion,
      'tables': {
        tableChallenges: challengesCount,
        tableProofs: proofsCount,
        tableFundTransactions: transactionsCount,
        tableUsers: usersCount,
      },
      'financials': {
        'totalIncome': totalIncome,
        'totalExpense': totalExpense,
        'balance': balance,
      },
      'integrity': {
        'orphanProofsCount': orphanProofsCount,
        'orphanTransactionsCount': orphanTransactionsCount,
        'duplicateProofCreditCount': duplicateProofCreditCount,
        'isHealthy': isHealthy,
      },
      'activeIndexes': activeIndexes,
    };
  }

  // ==========================================
  // 6. SAO LƯU & KHÔI PHỤC DỮ LIỆU JSON (BACKUP / RESTORE)
  // ==========================================

  /// Xuất toàn bộ dữ liệu Sổ Quỹ (3 bảng: challenges, proofs, fund_transactions)
  /// thành cấu trúc Map chuẩn JSON để sao lưu hoặc chuyển dữ liệu giữa các thiết bị.
  Future<Map<String, dynamic>> exportToJsonMap() async {
    final db = await database;
    final challenges = await db.query(tableChallenges);
    final proofs = await db.query(tableProofs, orderBy: 'submittedAt DESC');
    final transactions = await db.query(
      tableFundTransactions,
      orderBy: 'createdAt DESC',
    );

    return {
      'appName': 'GoodDeeds Fund',
      'schemaVersion': _dbVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'summary': {
        'challengesCount': challenges.length,
        'proofsCount': proofs.length,
        'transactionsCount': transactions.length,
      },
      'data': {
        tableChallenges: challenges,
        tableProofs: proofs,
        tableFundTransactions: transactions,
      },
    };
  }

  /// Nhập (khôi phục / gộp) dữ liệu từ Map JSON vào SQLite trong một transaction nguyên tử.
  /// - Tuân thủ đúng thứ tự khóa ngoại: `challenges` -> `proofs` -> `fund_transactions`.
  /// - Dùng `ConflictAlgorithm.replace` để chống trùng ID khi khôi phục nhiều lần.
  /// - Nếu [clearExisting] = true sẽ xóa sạch dữ liệu cũ theo thứ tự ngược khóa ngoại trước khi nạp.
  Future<Map<String, int>> importFromJsonMap(
    Map<String, dynamic> payload, {
    bool clearExisting = false,
  }) async {
    final rawData = payload['data'];
    if (rawData is! Map<String, dynamic>) {
      throw const FormatException(
        'Tệp sao lưu JSON không hợp lệ: thiếu trường "data".',
      );
    }

    final rawChallenges = rawData[tableChallenges];
    final rawProofs = rawData[tableProofs];
    final rawTransactions = rawData[tableFundTransactions];

    if (rawChallenges is! List ||
        rawProofs is! List ||
        rawTransactions is! List) {
      throw const FormatException(
        'Tệp sao lưu JSON không hợp lệ: thiếu bảng challenges, proofs hoặc fund_transactions.',
      );
    }

    // Parse & validate toàn bộ bản ghi trước khi mở SQLite transaction
    final challenges = rawChallenges
        .map((e) => ChallengeModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    final proofs = rawProofs
        .map((e) => ProofModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    final transactions = rawTransactions
        .map((e) =>
            FundTransactionModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    final db = await database;
    return await db.transaction((txn) async {
      if (clearExisting) {
        await txn.delete(tableFundTransactions);
        await txn.delete(tableProofs);
        await txn.delete(tableChallenges);
      }

      for (final ch in challenges) {
        await txn.insert(
          tableChallenges,
          ch.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final proof in proofs) {
        await txn.insert(
          tableProofs,
          proof.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final tx in transactions) {
        await txn.insert(
          tableFundTransactions,
          tx.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      return {
        tableChallenges: challenges.length,
        tableProofs: proofs.length,
        tableFundTransactions: transactions.length,
      };
    });
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
