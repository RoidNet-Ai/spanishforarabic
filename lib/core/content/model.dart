/// Content model for the Spanish-for-Arabic-speakers pack.
///
/// Everything a learner reads comes from these classes: sound topics, words,
/// phrases, dialogues, short lessons and the practice bank. The Arabic side is
/// simple Modern Standard Arabic written as original copy, never a literal
/// translation of the English line.
library;

/// One sound of Spanish with the closest Arabic sound and real examples.
class SoundTopic {
  const SoundTopic({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.tipEn,
    required this.tipAr,
    required this.examples,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String tipEn;
  final String tipAr;
  final List<Example> examples;
}

/// A Spanish word or phrase with its Arabic and English meaning.
class Example {
  const Example(this.es, this.ar, this.en);
  final String es;
  final String ar;
  final String en;
}

/// A vocabulary item. [topic] is a key of [wordTopics].
class Word {
  const Word(this.es, this.ar, this.en, this.topic, {this.hintAr = ''});

  final String es;
  final String ar;
  final String en;
  final String topic;

  /// Optional note in Arabic, for a word whose use differs from its meaning.
  final String hintAr;
}

/// A ready-to-use sentence, grouped by situation.
class Phrase {
  const Phrase(this.es, this.ar, this.en, this.topic);
  final String es;
  final String ar;
  final String en;
  final String topic;
}

/// A short conversation. Each line is [Spanish, Arabic, English].
class Conversation {
  const Conversation({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.lines,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final List<Example> lines;
}

/// One step of a lesson: a short explanation in Arabic with examples.
class LessonStep {
  const LessonStep({
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.examples,
  });

  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final List<Example> examples;
}

/// A short lesson: a few steps, then a check question from [quiz].
class Lesson {
  const Lesson({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.summaryAr,
    required this.steps,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String summaryAr;
  final List<LessonStep> steps;
}

/// A practice question. Options are Spanish forms; [answer] indexes them.
class QuizItem {
  const QuizItem({
    required this.id,
    required this.stemAr,
    required this.stemEn,
    required this.options,
    required this.answer,
    required this.whyAr,
    required this.whyEn,
  });

  final String id;
  final String stemAr;
  final String stemEn;
  final List<String> options;
  final int answer;
  final String whyAr;
  final String whyEn;
}

/// The five content sections the app offers.
enum Section { sounds, words, phrases, dialogs, lessons }
