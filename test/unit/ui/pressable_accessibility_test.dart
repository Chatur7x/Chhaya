import 'package:chaaya/ui/widgets/pressable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final accessibleNavigation in [false, true]) {
    testWidgets(
      'press feedback respects accessibleNavigation=$accessibleNavigation and still activates',
      (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                accessibleNavigation: accessibleNavigation,
                disableAnimations: false,
              ),
              child: child!,
            ),
            home: Scaffold(
              body: Center(
                child: PressableScale(
                  haptic: false,
                  onTap: () => taps++,
                  child: const SizedBox(
                    width: 160,
                    height: 64,
                    child: Text('Activate'),
                  ),
                ),
              ),
            ),
          ),
        );
        final target = find.byType(PressableScale);
        final gesture = await tester.startGesture(tester.getCenter(target));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        final transform = tester.widget<Transform>(
          find.descendant(of: target, matching: find.byType(Transform)),
        );
        final scale = transform.transform.entry(0, 0);
        if (accessibleNavigation) {
          expect(scale, 1.0);
        } else {
          expect(scale, lessThan(1.0));
        }
        await gesture.up();
        await tester.pumpAndSettle();
        expect(taps, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
