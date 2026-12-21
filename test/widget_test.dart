// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:azkaar/data/azkar_data.dart';

void main() {
  test('Azkar content is populated and valid', () {
    expect(azkarList, isNotEmpty);
    expect(azkarList.every((zikr) => zikr.text.trim().isNotEmpty), isTrue);
    expect(azkarList.every((zikr) => zikr.count > 0), isTrue);
  });
}
