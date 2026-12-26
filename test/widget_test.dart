import 'package:flutter_test/flutter_test.dart';
import 'package:pinjamku/models.dart';
import 'package:pinjamku/utils.dart';

void main() {
  test('format rupiah', () {
    expect(rupiah(0), 'Rp0');
    expect(rupiah(2000), 'Rp2.000');
    expect(rupiah(1250000), 'Rp1.250.000');
  });

  test('durasi dan harga sewa', () {
    final start = DateTime(2026, 12, 30);
    expect(rentalDays(start, start), 1);
    expect(rentalDays(start, DateTime(2027, 1, 2)), 4);
    expect(rentalPrice(5000, 2, start, DateTime(2027, 1, 1)), 30000);
  });

  test('pesanan selesai tidak bisa diubah', () {
    expect(OrderStatus.next[OrderStatus.selesai], isEmpty);
  });
}
