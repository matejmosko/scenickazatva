import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scenickazatva_app/widgets/GameBottomBar.dart';

/// Edge-to-edge (Android 15+, targetSdk 35+) draws the system gesture bar
/// over the app. [GameBottomBar] hosts the quiz "submit" and live "odoslať"
/// buttons, so its content must be inset clear of the gesture area while its
/// background still paints behind it.
void main() {
  const inset = 48.0;
  const screenHeight = 800.0;

  Future<void> pumpBar(WidgetTester tester, {required double bottomInset}) async {
    tester.view.physicalSize = const Size(400, screenHeight);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(400, screenHeight),
          padding: EdgeInsets.only(bottom: bottomInset),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Theme(
            data: ThemeData(),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: GameBottomBar(
                child: const SizedBox(
                  width: 100,
                  height: 40,
                  key: Key('bar-content'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('content stays above the gesture inset', (tester) async {
    await pumpBar(tester, bottomInset: inset);

    final content = tester.getRect(find.byKey(const Key('bar-content')));
    final gestureTop = screenHeight - inset;

    expect(
      content.bottom,
      lessThanOrEqualTo(gestureTop),
      reason: 'bottom bar content is covered by the system gesture bar',
    );
    // Still anchored to the bottom of the screen, just padded above the inset.
    expect(content.bottom, greaterThan(gestureTop - 200));
  });

  testWidgets('background still reaches the screen bottom (edge-to-edge)',
      (tester) async {
    await pumpBar(tester, bottomInset: inset);

    final bar = tester.getRect(find.byType(GameBottomBar));

    expect(bar.bottom, screenHeight,
        reason: 'bar background must paint behind the gesture bar');
  });

  testWidgets('unchanged when there is no inset', (tester) async {
    await pumpBar(tester, bottomInset: 0);

    final content = tester.getRect(find.byKey(const Key('bar-content')));
    final bar = tester.getRect(find.byType(GameBottomBar));

    // 16px container padding on each side of the 40px child.
    expect(bar.bottom - content.bottom, 16);
    expect(content.bottom, screenHeight - 16);
  });
}
