import 'package:flutter_test/flutter_test.dart';
import 'package:speaknative/data/models/models.dart';

void main() {
  test('UserProgress copyWith preserves fields', () {
    const base = UserProgress(xp: 50, streak: 2, completedLessons: ['a']);
    final next = base.copyWith(xp: 100);
    expect(next.xp, 100);
    expect(next.streak, 2);
    expect(next.completedLessons, ['a']);
  });

  test('UserProgress json roundtrip', () {
    const original = UserProgress(
      xp: 120,
      streak: 3,
      completedLessons: ['l1', 'l2'],
      totalGamesPlayed: 4,
    );
    final restored = UserProgress.fromJson(original.toJson());
    expect(restored.xp, 120);
    expect(restored.streak, 3);
    expect(restored.completedLessons, ['l1', 'l2']);
    expect(restored.totalGamesPlayed, 4);
  });
}
