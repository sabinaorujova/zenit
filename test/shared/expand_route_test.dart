import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zenit/shared/global_widgets/expand_route.dart';

void main() {
  const origin = Rect.fromLTWH(20, 300, 360, 80);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                ExpandRoute<void>(
                  origin: origin,
                  builder: (_) => const Scaffold(body: Text('detail')),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('grows from the tapped row to the full screen', (tester) async {
    await open(tester);
    final clip = find
        .ancestor(of: find.text('detail'), matching: find.byType(ClipRRect))
        .last;
    Rect visible() =>
        tester.widget<ClipRRect>(clip).clipper!.getClip(Size.zero).outerRect;

    expect(visible(), origin);
    await tester.pumpAndSettle();
    expect(visible(), Offset.zero & const Size(800, 600));
  });

  testWidgets('still closes with the edge swipe', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(5, 300), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
