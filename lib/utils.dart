/// Fungsi murni (tanpa Flutter) agar mudah diuji.
const maxRentalDays = 30;
const serviceFee = 2000;

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String rupiah(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}Rp$buffer';
}

DateTime today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String toKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime fromKey(String key) => DateTime.parse(key);

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// Selisih hari kalender (b - a).
int daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;

/// Durasi sewa: tanggal mulai dan tanggal selesai sama-sama dihitung.
int rentalDays(DateTime start, DateTime end) => daysBetween(start, end) + 1;

int rentalPrice(int pricePerDay, int qty, DateTime start, DateTime end) =>
    pricePerDay * qty * rentalDays(start, end);
