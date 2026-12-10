import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_app/core/utils/widgets/animation_helpers.dart';
import 'package:get/get.dart';

void main() {
  setUp(() => Get.testMode = false);

  final animations = <String, Widget Function()>{
    'fade': () => const FadeInAnimation(
        delay: Duration(seconds: 10), child: Text('Content')),
    'slide': () => const SlideInAnimation(
        delay: Duration(seconds: 10), child: Text('Content')),
    'scale': () => const ScaleInAnimation(
        delay: Duration(seconds: 10), child: Text('Content')),
  };

  for (final entry in animations.entries) {
    testWidgets('${entry.key} cancels delayed work when removed',
        (tester) async {
      await tester.pumpWidget(MaterialApp(home: entry.value()));
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
      // testWidgets also checks that no timers remain after teardown.
    });
  }

  testWidgets('late list items become visible without a long index-based delay',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: StaggeredAnimation(index: 100, child: Text('Last item')),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final fade = tester.widget<FadeTransition>(find.descendant(
        of: find.byType(StaggeredAnimation),
        matching: find.byType(FadeTransition)));
    expect(fade.opacity.value, 1);
  });
}
