import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The text field whose label is [label]: the first one below the label,
/// under its start. Two fields side by side share one label row, so the
/// label isn't always in the field's own widget.
Finder labeledField(WidgetTester tester, String label) {
  final labelRect = tester.getRect(find.text(label).first);
  Element? best;
  double? bestTop;
  for (final element in find.byType(TextFormField).evaluate()) {
    final rect = tester.getRect(find.byElementPredicate((e) => e == element));
    final below = rect.top >= labelRect.bottom - 1;
    final under =
        rect.left <= labelRect.left + 1 && rect.right > labelRect.left;
    if (below && under && (bestTop == null || rect.top < bestTop)) {
      best = element;
      bestTop = rect.top;
    }
  }
  expect(best, isNotNull, reason: 'No field under "$label"');
  return find.byElementPredicate((e) => e == best);
}
