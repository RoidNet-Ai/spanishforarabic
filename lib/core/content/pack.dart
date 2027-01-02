import '../config/app_config.dart';
import 'es_dialogs.dart' as conv;
import 'es_lessons.dart' as lsn;
import 'es_phrases.dart';
import 'es_quiz.dart';
import 'es_sounds.dart';
import 'es_words.dart';
import 'model.dart';

/// The Spanish pack: every section's content plus the free-tier arithmetic.
class EsPack {
  EsPack._();

  static const List<SoundTopic> sounds = soundTopics;
  static const List<Word> wordList = words;
  static const List<Phrase> phraseList = phrases;
  static const List<Conversation> dialogList = conv.dialogs;
  static const List<Lesson> lessonList = lsn.lessons;

  // Short aliases used by the screens.
  static List<Conversation> get dialogs => dialogList;
  static List<Lesson> get lessons => lessonList;
  static const List<QuizItem> quizList = quiz;

  static int total(Section s) => switch (s) {
    Section.sounds => sounds.length,
    Section.words => wordList.length,
    Section.phrases => phraseList.length,
    Section.dialogs => dialogList.length,
    Section.lessons => lessonList.length,
  };

  /// Items a free user may open in [s]: 35% of the section, never more than
  /// 100, plus what rewarded ads have unlocked.
  static int openFor(Section s, int rewards) {
    final share = (total(s) * AppConfig.freeShare).ceil();
    final base = share > AppConfig.freeCap ? AppConfig.freeCap : share;
    final bonus = s == Section.lessons
        ? rewards * AppConfig.rewardLessons
        : rewards * AppConfig.rewardItems;
    final open = base + bonus;
    return open > total(s) ? total(s) : open;
  }

  /// True when a rewarded ad can still add anything to [s].
  static bool canReward(Section s, int rewards) => openFor(s, rewards) < total(s);

  static List<Word> wordsOf(String topic) =>
      [for (final w in wordList) if (w.topic == topic) w];

  static List<Phrase> phrasesOf(String topic) =>
      [for (final p in phraseList) if (p.topic == topic) p];

  /// Word topics in the order they appear in the pack.
  static List<String> get wordTopicOrder {
    final out = <String>[];
    for (final w in wordList) {
      if (!out.contains(w.topic)) out.add(w.topic);
    }
    return out;
  }

  static List<String> get phraseTopicOrder {
    final out = <String>[];
    for (final p in phraseList) {
      if (!out.contains(p.topic)) out.add(p.topic);
    }
    return out;
  }
}
