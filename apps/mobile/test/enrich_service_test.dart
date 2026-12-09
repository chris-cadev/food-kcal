import 'package:flutter_test/flutter_test.dart';

import 'package:food_kcal_mobile/core/sync/enrich_service.dart';

void main() {
  test('mode falls back to mock without env', () {
    expect(
        EnrichService.modeFromEnv(lmUrl: '', apiUrl: ''), EnrichMode.mock);
  });

  test('lm url wins over api url', () {
    expect(
        EnrichService.modeFromEnv(
            lmUrl: 'http://x:1234/v1', apiUrl: 'http://y'),
        EnrichMode.lmStudio);
  });

  test('mock enrich is deterministic', () {
    const s = EnrichService();
    final m = s.mockEnrich('arroz con pollo');
    expect(m.kcal, 150);
  });
}
