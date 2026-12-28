import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zenit/shared/global_widgets/loading_switch.dart';
import 'package:zenit/shared/global_widgets/shimmer.dart';

void main() {
  Widget page({required bool isLoading}) => MaterialApp(
    home: LoadingSwitch(
      isLoading: isLoading,
      skeleton: const SizedBox(),
      builder: (_) => const Text('ready'),
    ),
  );

  testWidgets('shows the shimmer while loading and the content afterwards', (
    tester,
  ) async {
    await tester.pumpWidget(page(isLoading: true));
    expect(find.byType(Shimmer), findsOneWidget);
    expect(find.text('ready'), findsNothing);

    await tester.pumpWidget(page(isLoading: false));
    await tester.pumpAndSettle();
    expect(find.byType(Shimmer), findsNothing);
    expect(find.text('ready'), findsOneWidget);
  });

  testWidgets('keeps the shimmer still when animations are disabled', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(page(isLoading: true));
    await tester.pumpAndSettle();
    expect(find.byType(Shimmer), findsOneWidget);
  });
}
