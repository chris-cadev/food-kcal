import 'package:flutter_test/flutter_test.dart';

import 'package:food_kcal_mobile/features/log/log_queue.dart';

void main() {
  test('surplus over 209 meta', () {
    expect(calcSurplus(0), 0);
    expect(calcSurplus(209), 0);
    expect(calcSurplus(295), 86);
  });
}
