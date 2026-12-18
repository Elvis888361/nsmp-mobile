import 'package:flutter_test/flutter_test.dart';
import 'package:nsmp_pharmacy/format.dart';

void main() {
  test('money and temperature formatting', () {
    expect(kes(150000), 'KES 1,500');
    expect(temp(4.64), '4.6 °C');
    expect(temp(null), '–');
  });
  test('since() reads naturally', () {
    expect(since(DateTime.now().subtract(const Duration(minutes: 35))), '35 min');
    expect(since(DateTime.now().subtract(const Duration(minutes: 135))), '2 h 15 min');
  });
}
