import 'package:azkaar/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Arabic fonts are bundled, selectable and restored on restart', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final font in AzkarFont.values) {
      final name = font.family.replaceAll(' ', '');
      final loader = FontLoader(font.family)
        ..addFont(rootBundle.load('assets/fonts/$name/$name.ttf'));
      await loader.load();
    }

    Future<void> start() async {
      await tester.pumpWidget(const ScrollAzkaarApp());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    void checkReadingStyle(AzkarFont font) {
      final card = tester.widget<AzkarCard>(find.byType(AzkarCard).first);
      final text = tester.widget<Text>(find.text(card.zikr.text).first);
      expect(text.style!.fontFamily, font.family);
      expect(text.style!.height, font.lineHeight);
      expect(text.style!.height, greaterThan(1.6));
    }

    await start();
    checkReadingStyle(AzkarFont.naskh);
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('الإعدادات'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final option = find.text(AzkarFont.kufi.family);
    await tester.ensureVisible(option);
    await tester.pump();
    await tester.tap(option);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    checkReadingStyle(AzkarFont.kufi);

    await tester.pumpWidget(const SizedBox.shrink());
    await start();
    checkReadingStyle(AzkarFont.kufi);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
