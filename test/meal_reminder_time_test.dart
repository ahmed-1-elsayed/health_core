import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/core/helper/meal_reminder_service.dart';

void main() {
  group('MealReminderTime', () {
    test('returns the next same-day occurrence when it is still ahead', () {
      final now = DateTime(2026, 12, 27, 7, 45);
      final next = MealReminderTime.nextOccurrence(
        now,
        const MealReminderTime(8, 0),
      );

      expect(next, DateTime(2026, 12, 27, 8));
    });

    test('moves a passed time to tomorrow, including an equal minute', () {
      final now = DateTime(2026, 12, 27, 13);

      expect(
        MealReminderTime.nextOccurrence(now, const MealReminderTime(13, 0)),
        DateTime(2026, 12, 28, 13),
      );
    });

    test('parses valid persisted values and falls back for invalid values', () {
      expect(
        MealReminderTime.parse('18:35', const MealReminderTime(8, 0)).hour,
        18,
      );
      expect(
        MealReminderTime.parse('99:99', const MealReminderTime(8, 0)).minute,
        0,
      );
    });
  });
}
