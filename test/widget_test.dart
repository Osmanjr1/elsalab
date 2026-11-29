import 'package:elsalab/main.dart';
import 'package:elsalab/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('السبلاش بيظهر اسم الصيدلية', (tester) async {
    await tester.pumpWidget(ElsalabApp(state: AppState()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('صيدلية السلاب'), findsOneWidget);

    // نقفل الشجرة قبل ما السبلاش ينقل لشاشة الدخول
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('السلة بتحسب الإجمالي والتوصيل صح', () {
    final s = AppState();
    s.add(1); // 35
    s.add(1); // 70
    expect(s.cartCount, 2);
    expect(s.subtotal, 70);
    expect(s.delivery, AppState.deliveryFee);
    s.add(4); // +950
    expect(s.delivery, 0);
    s.checkout();
    expect(s.cartCount, 0);
    expect(s.placed, isTrue);
  });
}
