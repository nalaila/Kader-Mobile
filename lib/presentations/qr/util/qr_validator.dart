class QrValidator {
  static bool isWebUrl(String text) {
    final lower = text.trim().toLowerCase();
    if (lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('ftp://') ||
        lower.startsWith('www.')) {
      return true;
    }
    final uri = Uri.tryParse(text.trim());
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      return true;
    }
    return false;
  }

  static bool isQrisOrPaymentCode(String text) {
    final clean = text.trim();
    final upper = clean.toUpperCase();

    if (clean.startsWith('000201')) {
      return true;
    }

    if (upper.contains('ID.CO.QRIS') ||
        upper.contains('ID.LINKAJA') ||
        upper.contains('ID.GOPAY') ||
        upper.contains('ID.SHOPEEPAY') ||
        upper.contains('ID.DANA') ||
        upper.contains('ID.BCA') ||
        upper.contains('ID.OVO') ||
        upper.contains('A000000602') ||
        upper.contains('QRIS')) {
      return true;
    }

    return false;
  }

  static bool isNonPosyanduPayload(String text) {
    final clean = text.trim();
    final upper = clean.toUpperCase();

    if (isWebUrl(clean)) {
      return true;
    }

    if (isQrisOrPaymentCode(clean)) {
      return true;
    }

    if (upper.startsWith('WIFI:') ||
        upper.startsWith('BEGIN:VCARD') ||
        upper.startsWith('MECARD:') ||
        upper.startsWith('MATMSG:') ||
        upper.startsWith('TEL:') ||
        upper.startsWith('SMSTO:') ||
        upper.startsWith('MAILTO:') ||
        upper.startsWith('GEO:')) {
      return true;
    }

    if (RegExp(r'^\d{8}$|^\d{12}$|^\d{13}$|^\d{14}$').hasMatch(clean)) {
      return true;
    }

    return false;
  }

  static bool isValidPosyanduFormat(String text) {
    final clean = text.trim();

    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (uuidRegex.hasMatch(clean)) {
      return true;
    }

    final uuidNoHyphenRegex = RegExp(r'^[0-9a-fA-F]{32}$');
    if (uuidNoHyphenRegex.hasMatch(clean)) {
      return true;
    }

    final nikRegex = RegExp(r'^\d{16}$');
    if (nikRegex.hasMatch(clean)) {
      return true;
    }

    final lower = clean.toLowerCase();
    if (lower.startsWith('posyandu-') ||
        lower.startsWith('uuid-posyandu-') ||
        lower.startsWith('kia-') ||
        lower.startsWith('kdr-') ||
        lower.startsWith('pasien-')) {
      return true;
    }

    if (RegExp(r'^\d{1,7}$').hasMatch(clean)) {
      return true;
    }

    return false;
  }
}

