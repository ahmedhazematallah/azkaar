import 'package:azkaar/data/azkar_data.dart' as data;
import 'package:azkaar/main.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    for (final font in AzkarFont.values) {
      final name = font.family.replaceAll(' ', '');
      await (FontLoader(font.family)
            ..addFont(rootBundle.load('assets/fonts/$name/$name.ttf')))
          .load();
    }
  });

  final evening = DateTime(2026, 12, 25, 20);

  Future<void> start(
    WidgetTester tester, {
    DateTime Function()? now,
    Size size = const Size(411, 914),
    EdgeInsets insets = EdgeInsets.zero,
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.padding = FakeViewPadding(
      left: insets.left,
      top: insets.top,
      right: insets.right,
      bottom: insets.bottom,
    );
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(ScrollAzkaarApp(now: now ?? () => evening));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  PageController controller(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).controller!;

  Future<void> goTo(WidgetTester tester, int page) async {
    controller(tester).jumpToPage(page);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  AzkarCard card(WidgetTester tester) =>
      tester.widget<AzkarCard>(find.byType(AzkarCard));

  Finder counter(WidgetTester tester) => find.text('/ ${card(tester).zikr.count}');

  Future<void> tapCounter(WidgetTester tester) async {
    await tester.tap(counter(tester));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('counts survive swiping away', (tester) async {
    SharedPreferences.setMockInitialValues({'show_counter': true});
    await start(tester);
    await goTo(tester, 4);
    await tapCounter(tester);
    await tapCounter(tester);
    expect(card(tester).count, 2);
    await goTo(tester, 10);
    await goTo(tester, 4);
    expect(card(tester).count, 2);
    // Extra taps never exceed the target.
    await tapCounter(tester);
    await tapCounter(tester);
    expect(card(tester).count, 3);
    await close(tester);
  });

  testWidgets('progress survives a restart until the period changes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'show_counter': true});
    var now = evening;
    await start(tester, now: () => now);
    await goTo(tester, 4);
    await tapCounter(tester);

    now = DateTime(2026, 12, 25, 23, 59);
    await start(tester, now: () => now);
    expect(card(tester).index, 5);
    expect(card(tester).count, 1);

    now = DateTime(2026, 12, 26, 0, 1);
    await start(tester, now: () => now);
    expect(card(tester).categoryLabel, 'أذكار الصباح');
    expect(card(tester).index, 1);
    await goTo(tester, 4);
    expect(card(tester).count, 0);
    await close(tester);
  });

  testWidgets('returning to the app in a new period starts fresh', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'show_counter': true});
    var now = DateTime(2026, 12, 25, 11, 59);
    await start(tester, now: () => now);
    await goTo(tester, 4);
    await tapCounter(tester);

    Future<void> leaveAndReturn() async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
    }

    await leaveAndReturn();
    expect(card(tester).count, 1);
    now = DateTime(2026, 12, 25, 12);
    await leaveAndReturn();
    expect(card(tester).categoryLabel, 'أذكار المساء');
    expect(card(tester).index, 1);
    await goTo(tester, 4);
    expect(card(tester).count, 0);
    await close(tester);
  });

  testWidgets('switching lists by hand keeps each list\'s counts', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'show_counter': true});
    await start(tester);
    await tapCounter(tester);
    await tester.tap(find.byIcon(Icons.nightlight_round));
    await tester.pump(const Duration(seconds: 2));
    expect(card(tester).count, 0);
    await tester.tap(find.byIcon(Icons.wb_sunny_rounded));
    await tester.pump(const Duration(seconds: 2));
    expect(card(tester).count, 1);
    await close(tester);
  });

  testWidgets('back to start clears progress', (tester) async {
    SharedPreferences.setMockInitialValues({'show_counter': true});
    await start(tester);
    await tapCounter(tester);
    await goTo(tester, card(tester).total - 1);
    await tester.pump(const Duration(seconds: 2)); // Let the message close.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.keyboard_double_arrow_up));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(card(tester).index, 1);
    expect(card(tester).count, 0);
    await close(tester);
  });

  testWidgets('text size buttons open, stop at the limits and close', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'font_size': 38.0});
    await start(tester);
    final toggle = find.byTooltip('حجم الخط');
    final smaller = find.byTooltip('تصغير الخط');
    final larger = find.byTooltip('تكبير الخط');
    expect(larger, findsNothing);
    await tester.pump(const Duration(seconds: 2)); // Finish sliding in.

    await tester.tap(toggle);
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await tester.tap(larger);
      await tester.pump();
    }
    expect(card(tester).fontSize, 40);
    for (var i = 0; i < 15; i++) {
      await tester.tap(smaller);
      await tester.pump();
    }
    expect(card(tester).fontSize, 18);

    await goTo(tester, 1);
    expect(smaller, findsNothing);
    await tester.tap(toggle);
    await tester.pump();
    expect(smaller, findsOneWidget);
    await tester.tap(toggle);
    await tester.pump();
    expect(smaller, findsNothing);
    await start(tester);
    expect(card(tester).fontSize, 18);
    await close(tester);
  });

  testWidgets('unreadable saved progress is ignored', (tester) async {
    SharedPreferences.setMockInitialValues({'progress': '{"period":'});
    await start(tester);
    expect(card(tester).index, 1);
    await close(tester);
  });

  const screens = {
    'small phone': (Size(320, 533), EdgeInsets.only(top: 24)),
    'phone': (Size(411, 914), EdgeInsets.only(top: 50, bottom: 48)),
    'phone sideways': (Size(914, 411), EdgeInsets.only(top: 24, right: 48)),
    'small phone sideways': (Size(533, 320), EdgeInsets.only(top: 24)),
    'tablet': (Size(1280, 800), EdgeInsets.only(top: 24, bottom: 56)),
    'tablet upright': (Size(800, 1280), EdgeInsets.only(top: 24, bottom: 56)),
  };
  screens.forEach((name, screen) {
    for (final fontSize in [26.0, 40.0]) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('$name fits at font $fontSize, text scale $textScale', (
          tester,
        ) async {
          SharedPreferences.setMockInitialValues({
            'show_counter': true,
            'font_size': fontSize,
          });
          final (size, insets) = screen;
          await start(tester, size: size, insets: insets, textScale: textScale);
          final safe = insets.deflateRect(Offset.zero & size);

          for (final page in [0, 4, card(tester).total - 1]) {
            await goTo(tester, page);
            final cardBox = tester.getRect(
              find.descendant(
                of: find.byType(AzkarCard),
                matching: find.byType(ClipRRect),
              ),
            );
            await tester.tap(find.byTooltip('حجم الخط'));
            await tester.pump(const Duration(seconds: 1));
            for (final control in [
              find.byIcon(Icons.menu_rounded),
              find.byIcon(Icons.nightlight_round),
              find.byType(PieChart),
              find.byTooltip('حجم الخط'),
              find.byTooltip('تصغير الخط'),
              find.byTooltip('تكبير الخط'),
            ]) {
              final box = tester.getRect(control);
              expect(safe.expandToInclude(box), safe, reason: '$control');
              expect(box.overlaps(cardBox), isFalse, reason: '$control');
            }
            expect(
              tester
                  .getRect(find.byTooltip('تصغير الخط'))
                  .overlaps(tester.getRect(find.byType(PieChart))),
              isFalse,
            );
            final title = tester.getRect(find.text('Scroll Azkaar'));
            expect(title.overlaps(cardBox), isFalse);

            final count = tester.getRect(counter(tester));
            expect(cardBox.expandToInclude(count), cardBox);
            // Either all of the text is visible or a useful part of it.
            final scrollView = find.descendant(
              of: find.byType(AzkarCard),
              matching: find.byType(SingleChildScrollView),
            );
            final hidden = Scrollable.of(
              tester.element(find.text(card(tester).zikr.text)),
            ).position.maxScrollExtent;
            if (hidden > 0) {
              expect(
                tester.getSize(scrollView).height,
                greaterThan(60),
                reason: 'page $page',
              );
            }
            if (size.shortestSide >= 600) {
              expect(cardBox.width, lessThanOrEqualTo(640));
            }
          }
          expect(tester.takeException(), isNull);
          await close(tester);
        });
      }
    }
  });

  test('no list repeats a zikr', () {
    for (final time in [data.TimeOfDay.morning, data.TimeOfDay.evening]) {
      final texts = data.azkarList
          .where((z) => z.timeOfDay == time || z.timeOfDay == data.TimeOfDay.both)
          .map((z) => z.text);
      expect(texts.toSet().length, texts.length);
    }
  });
}
