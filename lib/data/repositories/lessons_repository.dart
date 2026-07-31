import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/language/languages.dart';
import '../../core/supabase/supabase_init.dart';
import '../models/models.dart';
import '../static/curriculum_data.dart';

class LessonsRepository {
  Future<List<Lesson>> fetchLessons(String targetLangCode) async {
    final langFullId = codeToFullId(targetLangCode);
    try {
      final data = await supabase
          .from('lessons')
          .select('*, vocabulary(count)')
          .eq('language_id', langFullId)
          .order('sequence_order', ascending: true);
      final lessons = (data as List)
          .map((e) => Lesson.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (lessons.isNotEmpty) return lessons;
    } catch (_) {}

    final staticLessons = staticCurriculum[langFullId] ?? [];
    return staticLessons
        .asMap()
        .entries
        .map((e) => Lesson(
              id: e.value.id,
              title: e.value.title,
              languageId: langFullId,
              sequenceOrder: e.key + 1,
              icon: e.value.icon,
              phraseCount: e.value.phrases.length,
              phrases: e.value.phrases,
              isStatic: true,
            ))
        .toList();
  }

  Future<List<Phrase>> fetchVocabulary(Lesson lesson, String targetLangCode) async {
    if (lesson.isStatic && lesson.phrases != null) {
      return lesson.phrases!;
    }
    try {
      final data = await supabase
          .from('vocabulary')
          .select()
          .eq('lesson_id', lesson.id)
          .order('id');
      final list = (data as List)
          .map((e) => Phrase.fromVocabularyJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (list.isNotEmpty) return list;
    } catch (_) {}

    final langFullId = codeToFullId(targetLangCode);
    final staticLesson = (staticCurriculum[langFullId] ?? [])
        .where((l) => l.id == lesson.id)
        .firstOrNull;
    return staticLesson?.phrases ?? [];
  }
}

final lessonsRepositoryProvider = Provider((ref) => LessonsRepository());

