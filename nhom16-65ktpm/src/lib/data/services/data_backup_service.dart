import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../datasources/database_helper.dart';

/// Kết quả trả về sau khi xuất tệp sao lưu JSON Sổ Quỹ.
class BackupFileResult {
  const BackupFileResult({
    required this.fileName,
    required this.jsonContent,
    required this.challengesCount,
    required this.proofsCount,
    required this.transactionsCount,
    required this.exportedAt,
    this.savedPath,
    this.fileSizeBytes = 0,
  });

  final String fileName;
  final String jsonContent;
  final int challengesCount;
  final int proofsCount;
  final int transactionsCount;
  final DateTime exportedAt;

  /// Đường dẫn tệp `.json` đã lưu cục bộ (`null` nếu chạy trên Web).
  final String? savedPath;
  final int fileSizeBytes;

  int get totalRecords => challengesCount + proofsCount + transactionsCount;
}

/// Kết quả trả về sau khi khôi phục (Import) dữ liệu từ bản sao lưu JSON.
class BackupRestoreResult {
  const BackupRestoreResult({
    required this.success,
    required this.message,
    required this.restoredAt,
    this.challengesRestored = 0,
    this.proofsRestored = 0,
    this.transactionsRestored = 0,
  });

  final bool success;
  final String message;
  final DateTime restoredAt;
  final int challengesRestored;
  final int proofsRestored;
  final int transactionsRestored;

  int get totalRestored =>
      challengesRestored + proofsRestored + transactionsRestored;
}

/// Dịch vụ Sao lưu & Khôi phục dữ liệu SQLite ra định dạng tệp JSON (Backup / Restore).
/// Hỗ trợ đa nền tảng: Android, iOS, Windows Desktop và Web (xuất chuỗi JSON).
class DataBackupService {
  DataBackupService({DatabaseHelper? dbHelper})
      : _db = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  static const String _backupFolderName = 'fund_backups';

  /// Lấy (hoặc tạo mới) thư mục lưu trữ tệp sao lưu JSON cục bộ.
  Future<Directory> getBackupDirectory({String? customDirectoryPath}) async {
    if (customDirectoryPath != null && customDirectoryPath.trim().isNotEmpty) {
      final customDir = Directory(customDirectoryPath);
      if (!await customDir.exists()) {
        await customDir.create(recursive: true);
      }
      return customDir;
    }

    String baseDirPath;
    try {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final dbPath = await getDatabasesPath();
        baseDirPath = p.dirname(dbPath);
      } else {
        baseDirPath = Directory.systemTemp.path;
      }
    } catch (_) {
      baseDirPath = Directory.systemTemp.path;
    }

    final backupDir = Directory(p.join(baseDirPath, _backupFolderName));
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }

  /// Xuất toàn bộ dữ liệu 3 bảng nghiệp vụ thành chuỗi JSON định dạng đẹp.
  Future<String> exportToJsonString() async {
    final map = await _db.exportToJsonMap();
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Xuất toàn bộ dữ liệu Sổ Quỹ ra tệp `.json` cục bộ (trên Web trả về chuỗi JSON).
  Future<BackupFileResult> exportToJsonFile({
    String? customDirectoryPath,
  }) async {
    final now = DateTime.now();
    final map = await _db.exportToJsonMap();
    final summary = map['summary'] as Map<String, dynamic>;
    final jsonContent = const JsonEncoder.withIndent('  ').convert(map);
    final fileName = 'gooddeeds_backup_${now.millisecondsSinceEpoch}.json';

    final challengesCount = (summary['challengesCount'] as num?)?.toInt() ?? 0;
    final proofsCount = (summary['proofsCount'] as num?)?.toInt() ?? 0;
    final transactionsCount =
        (summary['transactionsCount'] as num?)?.toInt() ?? 0;

    if (kIsWeb) {
      return BackupFileResult(
        fileName: fileName,
        jsonContent: jsonContent,
        challengesCount: challengesCount,
        proofsCount: proofsCount,
        transactionsCount: transactionsCount,
        exportedAt: now,
        fileSizeBytes: utf8.encode(jsonContent).length,
      );
    }

    final backupDir =
        await getBackupDirectory(customDirectoryPath: customDirectoryPath);
    final file = File(p.join(backupDir.path, fileName));
    await file.writeAsString(jsonContent, encoding: utf8, flush: true);
    final fileSize = await file.length();

    return BackupFileResult(
      fileName: fileName,
      jsonContent: jsonContent,
      challengesCount: challengesCount,
      proofsCount: proofsCount,
      transactionsCount: transactionsCount,
      exportedAt: now,
      savedPath: file.path,
      fileSizeBytes: fileSize,
    );
  }

  /// Khôi phục (Import) dữ liệu Sổ Quỹ từ chuỗi JSON vào SQLite.
  Future<BackupRestoreResult> importFromJsonString(
    String jsonContent, {
    bool clearExisting = false,
  }) async {
    final now = DateTime.now();
    if (jsonContent.trim().isEmpty) {
      return BackupRestoreResult(
        success: false,
        message: 'Nội dung JSON sao lưu đang trống.',
        restoredAt: now,
      );
    }

    try {
      final decoded = jsonDecode(jsonContent);
      if (decoded is! Map<String, dynamic>) {
        return BackupRestoreResult(
          success: false,
          message: 'Cấu trúc JSON không hợp lệ (phải là đối tượng JSON Object).',
          restoredAt: now,
        );
      }

      final counts = await _db.importFromJsonMap(
        decoded,
        clearExisting: clearExisting,
      );

      final challengesCount = counts[DatabaseHelper.tableChallenges] ?? 0;
      final proofsCount = counts[DatabaseHelper.tableProofs] ?? 0;
      final transactionsCount =
          counts[DatabaseHelper.tableFundTransactions] ?? 0;

      return BackupRestoreResult(
        success: true,
        message:
            'Khôi phục thành công $challengesCount thử thách, $proofsCount minh chứng và $transactionsCount giao dịch quỹ.',
        restoredAt: DateTime.now(),
        challengesRestored: challengesCount,
        proofsRestored: proofsCount,
        transactionsRestored: transactionsCount,
      );
    } on FormatException catch (e) {
      return BackupRestoreResult(
        success: false,
        message: 'Lỗi định dạng JSON sao lưu: ${e.message}',
        restoredAt: DateTime.now(),
      );
    } catch (e) {
      return BackupRestoreResult(
        success: false,
        message: 'Không thể khôi phục dữ liệu sao lưu: $e',
        restoredAt: DateTime.now(),
      );
    }
  }

  /// Đọc tệp `.json` sao lưu từ bộ nhớ máy và khôi phục vào SQLite.
  Future<BackupRestoreResult> importFromJsonFile(
    String filePath, {
    bool clearExisting = false,
  }) async {
    final now = DateTime.now();
    if (kIsWeb) {
      return BackupRestoreResult(
        success: false,
        message:
            'Trên nền tảng Web vui lòng sử dụng importFromJsonString() để khôi phục.',
        restoredAt: now,
      );
    }

    final file = File(filePath);
    if (!await file.exists()) {
      return BackupRestoreResult(
        success: false,
        message: 'Không tìm thấy tệp sao lưu tại: $filePath',
        restoredAt: now,
      );
    }

    final content = await file.readAsString(encoding: utf8);
    return importFromJsonString(content, clearExisting: clearExisting);
  }
}
