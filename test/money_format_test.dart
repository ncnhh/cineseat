import 'package:cineseat/utils/money_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatVnd', () {
    expect(formatVnd(0), '0đ');
    expect(formatVnd(500), '500đ');
    expect(formatVnd(80000), '80.000đ');
    expect(formatVnd(540000), '540.000đ');
    expect(formatVnd(1234567), '1.234.567đ');
  });
}
