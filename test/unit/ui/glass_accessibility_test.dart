import 'package:chaaya/ui/theme/chhaya_theme.dart';
import 'package:chaaya/ui/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'glass preserves content and opaque accessibility fallback in dark=$dark',
      (tester) async {
        for (final highContrast in [false, true]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: dark
                  ? ChhayaTheme.materialDark
                  : ChhayaTheme.materialLight,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  highContrast: highContrast,
                  accessibleNavigation: false,
                  disableAnimations: false,
                ),
                child: child!,
              ),
              home: Scaffold(
                body: Center(
                  child: GlassContainer(
                    withShadow: false,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('Profile'),
                    ),
                  ),
                ),
              ),
            ),
          );
          final glass = find.byType(GlassContainer);
          expect(
            find.descendant(of: glass, matching: find.byType(BackdropFilter)),
            highContrast ? findsNothing : findsOneWidget,
          );
          final surface = tester
              .widgetList<Container>(
                find.descendant(of: glass, matching: find.byType(Container)),
              )
              .firstWhere((widget) => widget.decoration is BoxDecoration);
          final decoration = surface.decoration! as BoxDecoration;
          expect(decoration.color!.a, highContrast ? 1.0 : closeTo(0.88, 0.01));
          await tester.tap(find.text('Profile'));
          expect(tester.takeException(), isNull);
        }
      },
    );
  }
}
