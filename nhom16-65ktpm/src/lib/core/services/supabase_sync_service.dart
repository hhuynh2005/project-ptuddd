import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../data/datasources/database_helper.dart';
import '../../data/models/challenge_model.dart';
import '../../data/models/fund_transaction_model.dart';
import '../../data/models/proof_model.dart';

/// Cấu hình kết nối tới dự án Supabase (PostgreSQL + Storage Buckets).
class SupabaseConfig {
  const SupabaseConfig({
    this.projectUrl = '',
    this.anonKey = '',
  });

  /// URL & Anon Key mặc định của dự án GoodDeeds Nhóm 16 trên Supabase Cloud
  static const String defaultProjectUrl =
      'https://ygkebxhqogkwxbzkvarh.supabase.co';
  static const String defaultAnonKey =
      'sb_publishable_aNtE5SDPQ_DBGl7lpCdPdg_x_C0YokN';

  /// Đọc cấu hình từ biến môi trường (--dart-define) khi build hoặc chạy app,
  /// tự động dự phòng sang thông tin Supabase Cloud chuẩn của nhóm nếu chưa khai báo.
  factory SupabaseConfig.fromEnvironment() {
    return const SupabaseConfig(
      projectUrl: String.fromEnvironment(
        'SUPABASE_URL',
        defaultValue: defaultProjectUrl,
      ),
      anonKey: String.fromEnvironment(
        'SUPABASE_ANON_KEY',
        defaultValue: defaultAnonKey,
      ),
    );
  }

  /// Khởi tạo cấu hình từ Map nạp từ tệp .env
  factory SupabaseConfig.fromEnvMap(Map<String, String> env) {
    return SupabaseConfig(
      projectUrl: env['SUPABASE_URL'] ?? '',
      anonKey: env['SUPABASE_ANON_KEY'] ?? '',
    );
  }

  final String projectUrl;
  final String anonKey;

  /// Tên 2 Storage Buckets chuẩn trên Supabase Storage
  static const String receiptsBucket = 'disbursement_receipts';
  static const String proofsBucket = 'proof_images';

  /// Tên 4 bảng PostgreSQL tương ứng trên Supabase
  static const String tableUsers = 'users';
  static const String tableChallenges = 'challenges';
  static const String tableProofs = 'proofs';
  static const String tableFundTransactions = 'fund_transactions';

  /// Chỉ sẵn sàng đồng bộ Cloud khi đã cung cấp đầy đủ URL & Anon Key hợp lệ.
  bool get isConfigured {
    final url = projectUrl.trim();
    final key = anonKey.trim();
    return url.startsWith('https://') && key.isNotEmpty;
  }

  /// Chuẩn hoá đường dẫn tệp trong Supabase Storage Bucket theo năm/tháng.
  String buildStorageObjectPath({
    required String bucket,
    required String fileName,
    DateTime? timestamp,
  }) {
    final now = timestamp ?? DateTime.now();
    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final cleanName = fileName.trim().replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    return '$bucket/$year/$month/$cleanName';
  }

  /// Tạo Public URL truy cập tệp ảnh chứng từ trên Supabase Storage.
  String buildPublicStorageUrl({
    required String bucket,
    required String objectPath,
  }) {
    final base = projectUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final normalizedPath = objectPath.startsWith('$bucket/')
        ? objectPath.substring(bucket.length + 1)
        : objectPath;
    return '$base/storage/v1/object/public/$bucket/$normalizedPath';
  }
}

/// Trạng thái kết quả của một phiên đồng bộ Offline-First với Supabase.
enum CloudSyncStatus {
  /// Đồng bộ dữ liệu hai chiều thành công.
  synced,

  /// Mất mạng hoặc không thể kết nối Cloud — ứng dụng tiếp tục chạy SQLite offline.
  offlineFallback,

  /// Chưa cấu hình Supabase URL / Anon Key — giữ nguyên chế độ Offline-First.
  notConfigured,

  /// Lỗi ngoại lệ trong quá trình đồng bộ.
  failed,
}

/// Đối tượng trả về chi tiết sau khi chạy đồng bộ dữ liệu Sổ Quỹ.
class SyncResult {
  const SyncResult({
    required this.success,
    required this.status,
    required this.message,
    required this.syncedAt,
    this.pushedChallenges = 0,
    this.pushedProofs = 0,
    this.pushedTransactions = 0,
  });

  final bool success;
  final CloudSyncStatus status;
  final String message;
  final DateTime syncedAt;
  final int pushedChallenges;
  final int pushedProofs;
  final int pushedTransactions;

  int get totalPushed => pushedChallenges + pushedProofs + pushedTransactions;
}

/// Giao diện chuẩn cho tầng đồng bộ đám mây (Client - Server Sync Adapter).
abstract class ICloudSyncAdapter {
  Future<SyncResult> pushLocalChanges();
  Future<SyncResult> syncAll();
}

/// Lớp ánh xạ hai chiều giữa Model SQLite (camelCase) và bản ghi PostgreSQL Supabase (snake_case).
class SupabaseRecordMapper {
  const SupabaseRecordMapper._();

  static Map<String, dynamic> challengeToRow(ChallengeModel c) {
    return {
      'id': c.id,
      'title': c.title,
      'description': c.description,
      'reward_amount': c.rewardAmount,
      'category': c.category,
      'icon': c.icon,
      'is_active': c.isActive,
    };
  }

  static ChallengeModel challengeFromRow(Map<String, dynamic> row) {
    return ChallengeModel(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      rewardAmount: (row['reward_amount'] as num).toDouble(),
      category: row['category'] as String,
      icon: row['icon'] as String,
      isActive: row['is_active'] == true || row['is_active'] == 1,
    );
  }

  static Map<String, dynamic> proofToRow(ProofModel p) {
    return {
      'id': p.id,
      'challenge_id': p.challengeId,
      'challenge_title': p.challengeTitle,
      'member_name': p.memberName,
      'image_path': p.imagePath,
      'ocr_extracted_text': p.ocrExtractedText,
      'detected_time': p.detectedTime,
      'submitted_at': p.submittedAt.toUtc().toIso8601String(),
      'status': p.status.name,
      'reward_amount': p.rewardAmount,
      'note': p.note,
      'admin_feedback': p.adminFeedback,
    };
  }

  static ProofModel proofFromRow(Map<String, dynamic> row) {
    return ProofModel(
      id: row['id'] as String,
      challengeId: row['challenge_id'] as String,
      challengeTitle: row['challenge_title'] as String,
      memberName: row['member_name'] as String,
      imagePath: row['image_path'] as String,
      ocrExtractedText: row['ocr_extracted_text'] as String? ?? '',
      detectedTime: row['detected_time'] as String?,
      submittedAt: DateTime.parse(row['submitted_at'] as String).toLocal(),
      status: ProofStatus.values.firstWhere(
        (e) => e.name == row['status'],
        orElse: () => ProofStatus.pending,
      ),
      rewardAmount: (row['reward_amount'] as num).toDouble(),
      note: row['note'] as String? ?? '',
      adminFeedback: row['admin_feedback'] as String?,
    );
  }

  static Map<String, dynamic> transactionToRow(FundTransactionModel tx) {
    return {
      'id': tx.id,
      'proof_id': tx.proofId,
      'type': tx.type.name,
      'amount': tx.amount,
      'title': tx.title,
      'category': tx.category,
      'proof_image_path': tx.proofImagePath,
      'note': tx.note,
      'recipient_or_sponsor': tx.recipientOrSponsor,
      'created_at': tx.createdAt.toUtc().toIso8601String(),
    };
  }

  static FundTransactionModel transactionFromRow(Map<String, dynamic> row) {
    return FundTransactionModel(
      id: row['id'] as String,
      proofId: row['proof_id'] as String?,
      type: TransactionType.values.firstWhere(
        (e) => e.name == row['type'],
        orElse: () => TransactionType.thu,
      ),
      amount: (row['amount'] as num).toDouble(),
      title: row['title'] as String,
      category: row['category'] as String? ?? 'Khác',
      proofImagePath: row['proof_image_path'] as String?,
      note: row['note'] as String? ?? '',
      recipientOrSponsor: row['recipient_or_sponsor'] as String? ?? 'Quỹ chung',
      createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
    );
  }
}

/// Callback thực thi upsert lên Supabase PostgREST / `supabase_flutter` client.
typedef SupabaseRemoteUpsertHandler = Future<void> Function(
  String tableName,
  List<Map<String, dynamic>> rows,
);

/// Dịch vụ đồng bộ Offline-First giữa SQLite cục bộ và Cloud Supabase.
/// - Ưu tiên lưu trữ cục bộ SQLite (không chặn người dùng khi mất mạng).
/// - Khi có cấu hình Supabase & kết nối mạng, đẩy dữ liệu theo đúng thứ tự
///   khóa ngoại: `challenges` -> `proofs` -> `fund_transactions`.
class SupabaseSyncService implements ICloudSyncAdapter {
  SupabaseSyncService({
    SupabaseConfig? config,
    DatabaseHelper? dbHelper,
    SupabaseRemoteUpsertHandler? remoteUpsertHandler,
  })  : config = config ?? const SupabaseConfig(),
        _db = dbHelper ?? DatabaseHelper.instance,
        _remoteUpsertHandler = remoteUpsertHandler;

  final SupabaseConfig config;
  final DatabaseHelper _db;
  final SupabaseRemoteUpsertHandler? _remoteUpsertHandler;

  /// Đẩy toàn bộ bản ghi từ SQLite cục bộ lên Supabase PostgreSQL theo thứ tự khóa ngoại.
  @override
  Future<SyncResult> pushLocalChanges() async {
    final now = DateTime.now();

    if (!config.isConfigured) {
      return SyncResult(
        success: false,
        status: CloudSyncStatus.notConfigured,
        message:
            'Chưa cấu hình Supabase URL / Anon Key. Ứng dụng đang chạy an toàn ở chế độ Offline SQLite.',
        syncedAt: now,
      );
    }

    try {
      final challenges = await _db.getAllChallenges();
      final proofs = await _db.getAllProofs();
      final transactions = await _db.getAllTransactions();

      final challengeRows =
          challenges.map(SupabaseRecordMapper.challengeToRow).toList();
      final proofRows = proofs.map(SupabaseRecordMapper.proofToRow).toList();
      final transactionRows =
          transactions.map(SupabaseRecordMapper.transactionToRow).toList();

      final handler = _remoteUpsertHandler ?? _defaultRemoteUpsert;

      // Đẩy tuần tự theo đúng thứ tự ràng buộc khóa ngoại PostgreSQL
      if (challengeRows.isNotEmpty) {
        await handler(
          SupabaseConfig.tableChallenges,
          challengeRows,
        );
      }
      if (proofRows.isNotEmpty) {
        await handler(SupabaseConfig.tableProofs, proofRows);
      }
      if (transactionRows.isNotEmpty) {
        await handler(
          SupabaseConfig.tableFundTransactions,
          transactionRows,
        );
      }

      return SyncResult(
        success: true,
        status: CloudSyncStatus.synced,
        message:
            'Đã đồng bộ thành công ${challengeRows.length} thử thách, ${proofRows.length} minh chứng và ${transactionRows.length} giao dịch lên Supabase.',
        syncedAt: DateTime.now(),
        pushedChallenges: challengeRows.length,
        pushedProofs: proofRows.length,
        pushedTransactions: transactionRows.length,
      );
    } catch (e) {
      String userMessage =
          'Không thể kết nối Supabase ($e). Đã tự động chuyển về chế độ Offline SQLite.';
      if (e.toString().contains('42501') ||
          e.toString().contains('row-level security')) {
        userMessage =
            'Supabase đang chặn do chính sách RLS. Vui lòng chạy lệnh tắt RLS hoặc mở quyền Anon trên Supabase SQL Editor.';
      }
      return SyncResult(
        success: false,
        status: CloudSyncStatus.offlineFallback,
        message: userMessage,
        syncedAt: DateTime.now(),
      );
    }
  }

  Future<void> _defaultRemoteUpsert(
    String tableName,
    List<Map<String, dynamic>> rows,
  ) async {
    final baseUrl = config.projectUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$baseUrl/rest/v1/$tableName');
    final response = await http.post(
      uri,
      headers: {
        'apikey': config.anonKey,
        'Authorization': 'Bearer ${config.anonKey}',
        'Content-Type': 'application/json',
        'Prefer': 'resolution=merge-duplicates',
      },
      body: jsonEncode(rows),
    );

    if (response.statusCode >= 400) {
      throw Exception(
          'Supabase REST (${response.statusCode}): ${response.body}');
    }
  }

  /// Chạy chu trình đồng bộ tổng hợp (hiện thực Push trước, sẵn sàng mở rộng Pull).
  @override
  Future<SyncResult> syncAll() => pushLocalChanges();
}
