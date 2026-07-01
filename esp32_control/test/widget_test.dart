import 'package:flutter_test/flutter_test.dart';

import 'package:esp32_voice_control/main.dart';

void main() {
  group('firebaseIntValue', () {
    test('reads Firebase numeric values safely', () {
      expect(firebaseIntValue(25), 25);
      expect(firebaseIntValue(25.4), 25);
      expect(firebaseIntValue('25'), 25);
      expect(firebaseIntValue(null), 0);
      expect(firebaseIntValue('bad-data'), 0);
    });
  });
}
