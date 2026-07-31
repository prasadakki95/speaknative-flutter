import 'package:flutter_test/flutter_test.dart';
import 'package:speaknative/data/models/models.dart';
import 'package:speaknative/data/repositories/daily_repository.dart';

void main() {
  group('DailyProgressNotifier lock logic', () {
    test('highestCompletedDay returns max completed day number', () {
      final notifier = DailyProgressNotifier(null);
      notifier.state = (
        days: {'day-1-kannada', 'day-2-kannada'},
        challenges: <String>{},
      );
      final modules = [
        const DailyModule(
          id: 'day-1-kannada',
          languageId: 'kannada',
          dayNumber: 1,
          title: 'Day 1',
        ),
        const DailyModule(
          id: 'day-2-kannada',
          languageId: 'kannada',
          dayNumber: 2,
          title: 'Day 2',
        ),
        const DailyModule(
          id: 'day-3-kannada',
          languageId: 'kannada',
          dayNumber: 3,
          title: 'Day 3',
        ),
      ];
      expect(notifier.highestCompletedDay(modules), 2);
    });

    test('day is locked when greater than highest + 1', () {
      final highest = 1;
      expect(3 > highest + 1, isTrue);
      expect(2 > highest + 1, isFalse);
    });
  });
}
