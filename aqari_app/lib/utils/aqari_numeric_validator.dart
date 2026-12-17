import '../state/aqari_app_state.dart';

/// Shared strict numeric validation helpers across Buyer, Owner & Investor screens.
class AqariNumericValidator {
  AqariNumericValidator._();

  static String normalizeDigits(String raw) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    final buf = StringBuffer();
    for (final ch in raw.split('')) {
      final arIdx = ar.indexOf(ch);
      if (arIdx >= 0) {
        buf.write(arIdx);
        continue;
      }
      final faIdx = fa.indexOf(ch);
      if (faIdx >= 0) {
        buf.write(faIdx);
        continue;
      }
      if (ch == '٫') {
        buf.write('.');
      } else if (ch == '٬') {
        buf.write(',');
      } else {
        buf.write(ch);
      }
    }
    return buf.toString();
  }

  /// True ONLY when [raw] contains valid digits (and at most one decimal dot if [allowDecimal])
  /// with optional thousands commas, and NO letters or invalid symbols.
  static bool isStrictNumeric(
    String raw, {
    bool allowDecimal = true,
    bool allowEmpty = false,
  }) {
    final normalized = normalizeDigits(raw).replaceAll(',', '').trim();
    if (normalized.isEmpty) return allowEmpty;
    final re = allowDecimal ? RegExp(r'^\d+(?:\.\d+)?$') : RegExp(r'^\d+$');
    return re.hasMatch(normalized);
  }

  static double? parseStrictDouble(String raw) {
    if (!isStrictNumeric(raw, allowDecimal: true, allowEmpty: false)) {
      return null;
    }
    return double.tryParse(normalizeDigits(raw).replaceAll(',', '').trim());
  }

  static int? parseStrictInt(String raw) {
    if (!isStrictNumeric(raw, allowDecimal: false, allowEmpty: false)) {
      return null;
    }
    return int.tryParse(normalizeDigits(raw).replaceAll(',', '').trim());
  }

  static String? validateNumberText(
    String raw, {
    bool allowDecimal = true,
    bool required = true,
    double? min,
    double? max,
  }) {
    final normalized = normalizeDigits(raw).replaceAll(',', '').trim();
    if (normalized.isEmpty) {
      if (!required) return null;
      return tr('Required — numbers only.', 'مطلوب — أرقام فقط.');
    }
    if (!isStrictNumeric(normalized, allowDecimal: allowDecimal)) {
      return tr(
        'Numbers only — letters are not allowed.',
        'أرقام فقط — لا يمكن إدخال حروف.',
      );
    }
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      return tr('Enter a valid number.', 'أدخل رقمًا صحيحًا.');
    }
    if (min != null && parsed < min) {
      final minStr = min == min.roundToDouble() ? '${min.round()}' : '$min';
      return tr('Minimum value is $minStr.', 'الحد الأدنى هو $minStr.');
    }
    if (max != null && parsed > max) {
      final maxStr = max == max.roundToDouble() ? '${max.round()}' : '$max';
      return tr('Maximum value is $maxStr.', 'الحد الأقصى هو $maxStr.');
    }
    return null;
  }

  /// Validates phone numbers so letters / non-phone characters are rejected cleanly.
  static String? validatePhoneText(String raw, {bool required = true}) {
    final normalized = normalizeDigits(raw).trim();
    if (normalized.isEmpty) {
      if (!required) return null;
      return tr('Phone number is required.', 'رقم الهاتف مطلوب.');
    }
    if (!RegExp(r'^\+?[\d\s\-]{7,18}$').hasMatch(normalized)) {
      return tr(
        'Phone must contain numbers only — letters are not allowed.',
        'رقم الهاتف يجب أن يحتوي على أرقام فقط — لا يمكن إدخال حروف.',
      );
    }
    return null;
  }
}
