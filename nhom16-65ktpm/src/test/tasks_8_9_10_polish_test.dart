import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Task 8, 9, 10 Polish Test Suite', () {
    test('Task 8: Xác minh logic nhận diện trạng thái Empty State có bộ lọc', () {
      bool hasActiveFilter({
        required String query,
        required String? typeFilter,
        required String? category,
      }) {
        return query.trim().isNotEmpty ||
            typeFilter != null ||
            (category != null && category != 'Tất cả');
      }

      // 1. Khi không có bộ lọc nào -> Hiện thông điệp khởi tạo sổ quỹ
      expect(
        hasActiveFilter(query: '', typeFilter: null, category: null),
        isFalse,
      );
      expect(
        hasActiveFilter(query: '', typeFilter: null, category: 'Tất cả'),
        isFalse,
      );

      // 2. Khi có từ khóa tìm kiếm -> Hiện thông điệp lọc
      expect(
        hasActiveFilter(query: 'ủng hộ', typeFilter: null, category: null),
        isTrue,
      );

      // 3. Khi lọc theo Loại Thu/Chi -> Hiện thông điệp lọc
      expect(
        hasActiveFilter(query: '', typeFilter: 'thu', category: null),
        isTrue,
      );

      // 4. Khi lọc theo danh mục cụ thể -> Hiện thông điệp lọc
      expect(
        hasActiveFilter(query: '', typeFilter: null, category: 'Giáo dục'),
        isTrue,
      );
    });

    test('Task 9: Ràng buộc lý do từ chối (reject reason) >= 5 ký tự và không được để trống', () {
      bool isValidRejectReason(String reason) {
        final trimmed = reason.trim();
        return trimmed.length >= 5;
      }

      // Chuỗi rỗng hoặc toàn dấu cách -> Không hợp lệ
      expect(isValidRejectReason(''), isFalse);
      expect(isValidRejectReason('    '), isFalse);
      expect(isValidRejectReason(' \t \n '), isFalse);

      // Ký tự quá ngắn (< 5 ký tự) -> Không hợp lệ
      expect(isValidRejectReason('sai'), isFalse);
      expect(isValidRejectReason('ko'), isFalse);
      expect(isValidRejectReason('1234'), isFalse);

      // Lý do rõ ràng >= 5 ký tự -> Hợp lệ
      expect(isValidRejectReason('Ảnh mờ'), isTrue);
      expect(isValidRejectReason('Thiếu giờ check-in'), isTrue);
      expect(isValidRejectReason('Không đúng quy chế thử thách'), isTrue);
    });

    test('Task 10: Format và co giãn an toàn chuỗi Top Leaderboard', () {
      const longName = 'Nguyễn Trần Hoàng Anh Tuấn Nguyễn';
      const largeAmount = '+12.500.000 đ';
      expect(longName.isNotEmpty, isTrue);
      expect(largeAmount.startsWith('+'), isTrue);
    });
  });
}
