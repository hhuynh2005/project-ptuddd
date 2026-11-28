import 'package:intl/intl.dart';

/// Bộ tiện ích định dạng dữ liệu chuẩn mực (Formatters) cho GoodDeeds Fund
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _currencyFormatter =
      NumberFormat.decimalPattern('vi_VN');

  static final DateFormat _dateFormatter = DateFormat('dd/MM/yyyy');
  static final DateFormat _dateTimeFormatter = DateFormat('HH:mm - dd/MM/yyyy');

  /// Định dạng tiền tệ phân cách hàng nghìn chuẩn Việt Nam
  /// Ví dụ: `50000` -> `50.000 đ`, `1250000` -> `1.250.000 đ`
  static String formatCurrency(
    num amount, {
    bool showSymbol = true,
    bool withSign = false,
    bool isIncome = true,
  }) {
    final formatted = _currencyFormatter.format(amount.round());
    final symbol = showSymbol ? ' đ' : '';

    if (withSign) {
      final prefix = isIncome ? '+' : '-';
      return '$prefix$formatted$symbol';
    }

    return '$formatted$symbol';
  }

  /// Định dạng số tiền rút gọn cho biểu đồ hoặc thẻ nhỏ
  /// Ví dụ: `1500000` -> `1.5M`, `25000` -> `25K`
  static String formatCompact(num amount) {
    if (amount >= 1000000) {
      final m = amount / 1000000;
      return '${m.toStringAsFixed(m.truncateToDouble() == m ? 0 : 1)}M';
    }
    if (amount >= 1000) {
      final k = amount / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}K';
    }
    return amount.toString();
  }

  /// Định dạng ngày tháng: `dd/MM/yyyy`
  static String formatDate(DateTime dateTime) {
    return _dateFormatter.format(dateTime);
  }

  /// Định dạng ngày giờ: `HH:mm - dd/MM/yyyy`
  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormatter.format(dateTime);
  }

  /// Chuyển đổi chuỗi nhập liệu tiền tệ thành số thực (double)
  /// Tự động loại bỏ dấu chấm, dấu phẩy, ký tự đ...
  static double? parseCurrency(String input) {
    final cleanDigits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanDigits.isEmpty) return null;
    return double.tryParse(cleanDigits);
  }
}
