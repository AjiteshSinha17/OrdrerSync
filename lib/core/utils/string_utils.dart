import 'package:test_app/core/constants/app_constants.dart';

/// String and value formatting utilities.
class StringUtils {
  StringUtils._();

  /// Formats double value to Indian currency format: e.g. "₹4,250.00"
  static String formatCurrency(double amount) {
    // Basic formatting helper for Indian formatting style
    final absoluteAmount = amount.abs();
    final parts = absoluteAmount.toStringAsFixed(2).split('.');
    var integerPart = parts[0];
    final decimalPart = parts[1];

    if (integerPart.length > 3) {
      final lastThree = integerPart.substring(integerPart.length - 3);
      final other = integerPart.substring(0, integerPart.length - 3);
      final otherFormatted = other.replaceAllMapped(
        RegExp(r'(\d)(?=(\d{2})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
      integerPart = '$otherFormatted,$lastThree';
    }

    final sign = amount < 0 ? '-' : '';
    return '$sign${AppConstants.currencySymbol}$integerPart.$decimalPart';
  }

  /// Capitalizes status names or formats them: e.g. "out_for_delivery" -> "Out for Delivery"
  static String formatStatus(String status) {
    if (status.isEmpty) return '';

    // Convert snake_case or kebab-case to capital words
    final words = status.replaceAll(RegExp('[-_]'), ' ').split(' ');

    return words
        .map((word) {
          if (word.isEmpty) return '';
          return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  /// Abbreviates location or addresses for preview.
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}
