/// Pemformat tanggal dan waktu berbahasa Indonesia (kompatibel Android & Web,
/// tanpa ketergantungan dart:io atau locale sistem).
class DateFormatter {
  DateFormatter._();

  static const List<String> _dayNames = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _monthNames = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _shortMonthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Contoh: "Sabtu, 5 Desember 2026"
  static String formatFullDate(DateTime date) {
    final local = date.toLocal();
    final dayName = _dayNames[local.weekday - 1];
    final monthName = _monthNames[local.month - 1];
    return '$dayName, ${local.day} $monthName ${local.year}';
  }

  /// Contoh: "5 Des 2026"
  static String formatShortDate(DateTime date) {
    final local = date.toLocal();
    final monthShort = _shortMonthNames[local.month - 1];
    return '${local.day} $monthShort ${local.year}';
  }

  /// Contoh: "5 Des"
  static String formatDayMonth(DateTime date) {
    final local = date.toLocal();
    final monthShort = _shortMonthNames[local.month - 1];
    return '${local.day} $monthShort';
  }

  /// Contoh: "17:30"
  static String formatTime(DateTime date) {
    final local = date.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Contoh: "5 Des 2026, 17:30"
  static String formatDateTime(DateTime date) {
    return '${formatShortDate(date)}, ${formatTime(date)}';
  }

  /// Mengembalikan "Hari ini", "Kemarin", atau tanggal singkat.
  static String formatRelativeDay(DateTime date, {DateTime? now}) {
    final reference = (now ?? DateTime.now()).toLocal();
    final target = date.toLocal();

    final refDay = DateTime(reference.year, reference.month, reference.day);
    final targetDay = DateTime(target.year, target.month, target.day);
    final difference = refDay.difference(targetDay).inDays;

    if (difference == 0) return 'Hari ini';
    if (difference == 1) return 'Kemarin';
    if (difference == -1) return 'Besok';
    return formatShortDate(target);
  }

  /// Sapaan dinamis berdasarkan jam lokal.
  static String greeting({DateTime? now}) {
    final hour = (now ?? DateTime.now()).toLocal().hour;
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  /// Mengecek apakah dua tanggal berada pada hari kalender yang sama.
  static bool isSameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }
}
