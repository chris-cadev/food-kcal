import 'package:flutter_test/flutter_test.dart';
import 'package:food_kcal_mobile/core/theme/terminal_tokens.dart';
import 'package:food_kcal_mobile/core/widgets/term_widgets.dart';
import 'package:flutter/material.dart';

void main() {
  test('calcHp 4/6 rule', () {
    expect(
        calcHp(mealsOnTarget: 2, waterOk: true, kcalInRange: true), 4);
    expect(calcHp(mealsOnTarget: 0, waterOk: false, kcalInRange: false),
        0);
    expect(calcHp(mealsOnTarget: 4, waterOk: true, kcalInRange: true), 6);
  });

  testWidgets('HpBlocks 4/6 shows label', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: HpBlocks(value: 4))));
    expect(find.text('HP 4/6'), findsOneWidget);
  });

  testWidgets('HpBlocks 0/6 empty', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: HpBlocks(value: 0))));
    expect(find.text('HP 0/6'), findsOneWidget);
  });
}
