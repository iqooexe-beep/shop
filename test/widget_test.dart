import 'package:flutter_test/flutter_test.dart';
import 'package:dokaner_hisab/src/formatters.dart';

void main() {
  test('বাংলা সংখ্যা রূপান্তর', () {
    expect(bnNumber(2027), '২০২৭');
  });
  test('টাকা ফরম্যাট', () {
    expect(taka(1200), '৳1,200');
  });
}
