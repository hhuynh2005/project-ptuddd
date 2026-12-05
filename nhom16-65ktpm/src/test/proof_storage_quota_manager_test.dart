import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gooddeeds_fund/features/proof_submission/models/image_compression_config.dart';
import 'package:gooddeeds_fund/features/proof_submission/services/proof_image_storage_service.dart';
import 'package:gooddeeds_fund/features/proof_submission/services/proof_storage_quota_manager.dart';
import 'package:path/path.dart' as p;

void main() {
  group('ProofStorageQuotaManager & ImageCompressionConfig Tests (Sprint 4 - Stage 4)', () {
    const quotaManager = ProofStorageQuotaManager(
      maxBudgetBytes: 10 * 1024 * 1024, // 10 MB cho test
    );

    test('ImageCompressionConfig cung cấp đúng 3 cấu hình nén ảnh thích ứng', () {
      expect(ImageCompressionConfig.presets.length, 3);
      expect(
        ImageCompressionConfig.fromPreset(ImageCompressionPreset.dataSaver).imageQuality,
        70,
      );
      expect(
        ImageCompressionConfig.fromPreset(ImageCompressionPreset.balanced).maxWidth,
        1280,
      );
      expect(
        ImageCompressionConfig.fromPreset(ImageCompressionPreset.ocrSharp).maxWidth,
        1920,
      );
    });

    test('ProofStorageQuotaManager đánh giá đúng tỷ lệ hạn mức và cảnh báo tràn', () {
      final normal = quotaManager.evaluateQuota(
        currentTotalBytes: 3 * 1024 * 1024,
        fileCount: 5,
      );
      expect(normal.isNearLimit, isFalse);
      expect(normal.isOverLimit, isFalse);

      final nearLimit = quotaManager.evaluateQuota(
        currentTotalBytes: 9 * 1024 * 1024,
        fileCount: 15,
      );
      expect(nearLimit.isNearLimit, isTrue);
      expect(nearLimit.isOverLimit, isFalse);

      final overLimit = quotaManager.evaluateQuota(
        currentTotalBytes: 11 * 1024 * 1024,
        fileCount: 20,
      );
      expect(overLimit.isOverLimit, isTrue);
      expect(overLimit.remainingBytes, 0);
    });

    test('cleanupOrphanedImages xóa đúng ảnh mồ côi và giữ lại ảnh đã nộp / ảnh nháp hiện tại', () async {
      final tempDir = await Directory.systemTemp.createTemp('proof_quota_test_');
      const storageService = ProofImageStorageService();

      try {
        final srcFile = File(p.join(tempDir.path, 'camera_raw.jpg'));
        await srcFile.writeAsBytes(List<int>.filled(4096, 42));

        final submittedImg = await storageService.saveImageToLocalStorage(
          srcFile.path,
          challengeId: 'ch_01',
          overrideBasePath: tempDir.path,
        );
        await Future<void>.delayed(const Duration(milliseconds: 5));
        final activeDraftImg = await storageService.saveImageToLocalStorage(
          srcFile.path,
          challengeId: 'ch_02',
          overrideBasePath: tempDir.path,
        );
        await Future<void>.delayed(const Duration(milliseconds: 5));
        final orphanImg = await storageService.saveImageToLocalStorage(
          srcFile.path,
          challengeId: 'ch_03',
          overrideBasePath: tempDir.path,
        );

        final cleanup = await storageService.cleanupOrphanedImages(
          referencedProofPaths: [submittedImg.savedPath],
          activeDraftPath: activeDraftImg.savedPath,
          overrideBasePath: tempDir.path,
        );

        expect(cleanup.deletedFilesCount, 1);
        expect(cleanup.freedBytes, 4096);
        expect(File(submittedImg.savedPath).existsSync(), isTrue);
        expect(File(activeDraftImg.savedPath).existsSync(), isTrue);
        expect(File(orphanImg.savedPath).existsSync(), isFalse);
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });
}
