import 'dart:math';

import 'package:wordiva/data/vocabulary_bank.dart';
import 'package:wordiva/models/quiz_question.dart';
import 'package:wordiva/models/word_entry.dart';

/// Builds varied, self-contained quiz sessions from curated prompts and
/// Wordiva's vocabulary curriculum.
class QuizGenerator {
  static List<QuizQuestion> generate(QuizMode mode, {int? seed}) {
    final random = seed == null ? Random() : Random(seed);

    final clozePool = _buildClozeQuestions(random);
    final nuancePool = _buildNuanceQuestions(random);
    final tonePool = _buildToneUpgradeQuestions();

    final selected = switch (mode) {
      QuizMode.challenge8 => _buildEightQuestionChallenge(
        clozePool,
        nuancePool,
        tonePool,
        random,
      ),
      QuizMode.contextCloze => clozePool,
      QuizMode.nuanceMatch => nuancePool,
      QuizMode.toneUpgrade => tonePool,
      QuizMode.dailyMix => [
          ...clozePool.take(2),
          ...nuancePool.take(2),
          ...tonePool.take(2),
        ],
    };

    final copy = List<QuizQuestion>.from(selected)..shuffle(random);
    return copy.take(mode.defaultQuestionCount).toList();
  }

  static List<QuizQuestion> _buildEightQuestionChallenge(
    List<QuizQuestion> clozePool,
    List<QuizQuestion> nuancePool,
    List<QuizQuestion> tonePool,
    Random random,
  ) {
    final cloze = List<QuizQuestion>.from(clozePool)..shuffle(random);
    final nuance = List<QuizQuestion>.from(nuancePool)..shuffle(random);
    final tone = List<QuizQuestion>.from(tonePool)..shuffle(random);

    final selected = <QuizQuestion>[
      ...cloze.take(3),
      ...nuance.take(3),
      ...tone.take(2),
    ];

    final seen = selected.map((q) => q.id).toSet();
    for (final pool in [cloze, nuance, tone]) {
      for (final question in pool) {
        if (selected.length >= 8) break;
        if (seen.add(question.id)) selected.add(question);
      }
      if (selected.length >= 8) break;
    }
    return selected.take(8).toList();
  }

  static List<QuizQuestion> _buildClozeQuestions(Random random) {
    final entries = List<WordEntry>.from(VocabularyBank.entries)..shuffle(random);
    final questions = <QuizQuestion>[];

    for (final entry in entries.take(8)) {
      if (entry.examples.isEmpty) continue;
      final sentence = entry.examples.first.sentence;
      final masked = _maskWord(sentence, entry.word);
      if (masked == sentence) continue;

      final distractors = VocabularyBank.entries
          .where((other) => other.id != entry.id)
          .toList()
        ..shuffle(random);

      final options = <String>[
        entry.word,
        ...distractors.take(3).map((d) => d.word),
      ]..shuffle(random);

      final correctIndex = options.indexOf(entry.word);
      questions.add(
        QuizQuestion(
          id: 'cloze_${entry.id}',
          mode: QuizMode.contextCloze,
          prompt: 'Which expression fits most naturally in the blank?',
          contextQuote: masked,
          options: options,
          correctIndex: correctIndex,
          explanation:
              '"${entry.word}" means: ${entry.plainEnglish} (${entry.nuanceTip})',
          relatedWordId: entry.id,
        ),
      );
    }

    if (questions.length >= 5) return questions;

    // Fallback curated cloze items if needed.
    return [
      ...questions,
      const QuizQuestion(
        id: 'cloze_fallback_articulate',
        mode: QuizMode.contextCloze,
        prompt: 'Which verb completes the sentence cleanly?',
        contextQuote:
            'Strong leaders ____ expectations early so teams stay aligned.',
        options: ['articulate', 'mitigate', 'extrapolate', 'foster'],
        correctIndex: 0,
        explanation:
            '"Articulate" means expressing ideas or expectations clearly and precisely.',
        relatedWordId: 'articulate',
      ),
    ];
  }

  static List<QuizQuestion> _buildNuanceQuestions(Random random) {
    final entries = List<WordEntry>.from(VocabularyBank.entries)..shuffle(random);
    final questions = <QuizQuestion>[];

    for (final entry in entries.take(6)) {
      final distractors = VocabularyBank.entries
          .where((other) => other.id != entry.id)
          .toList()
        ..shuffle(random);

      final options = <String>[
        entry.plainEnglish,
        ...distractors.take(3).map((d) => d.plainEnglish),
      ]..shuffle(random);

      questions.add(
        QuizQuestion(
          id: 'nuance_${entry.id}',
          mode: QuizMode.nuanceMatch,
          prompt: 'What does "${entry.word}" (${entry.phonetic}) best mean?',
          contextQuote: entry.upgradeTo,
          options: options,
          correctIndex: options.indexOf(entry.plainEnglish),
          explanation: '${entry.definition} — ${entry.nuanceTip}',
          relatedWordId: entry.id,
        ),
      );
    }
    return questions;
  }

  static List<QuizQuestion> _buildToneUpgradeQuestions() {
    return const [
      QuizQuestion(
        id: 'tone_pushback',
        mode: QuizMode.toneUpgrade,
        prompt: 'Choose the most diplomatic way to push back on late scope:',
        contextQuote: 'Original: "No way, we do not have time for your dashboard."',
        options: [
          'I see why visibility matters; let us keep Friday’s core stable and circle back Monday with a lightweight export.',
          'You always ask too late in the sprint, so it cannot happen.',
          'Fine, I will guess how it should work and rush it out tonight.',
          'Maybe someday if everyone stops adding work.',
        ],
        correctIndex: 0,
        explanation:
            'Validating intent before setting a clear boundary and offering a concrete Monday alternative protects both trust and quality.',
        relatedWordId: 'circle_back',
      ),
      QuizQuestion(
        id: 'tone_clarity',
        mode: QuizMode.toneUpgrade,
        prompt: 'Upgrade this vague message into concise professional English:',
        contextQuote: 'Original: "Your email was kind of confusing about when we finish."',
        options: [
          'You clearly did not think through the schedule when writing this.',
          'The handoff criteria feel slightly ambiguous—could we confirm what "done" looks like by Thursday?',
          'Everything here makes no sense at all.',
          'Whatever works for you is totally fine with me.',
        ],
        correctIndex: 1,
        explanation:
            'Describing wording as "ambiguous" and proposing a specific clarification invites alignment without sounding accusatory.',
        relatedWordId: 'ambiguous',
      ),
      QuizQuestion(
        id: 'tone_feedback',
        mode: QuizMode.toneUpgrade,
        prompt: 'How can you make peer slide feedback motivating and clear?',
        contextQuote: 'Original: "Slide two and three are way too wordy."',
        options: [
          'Delete slides two and three immediately.',
          'Your customer quotes bolster the point—synthesizing slides two and three into one concise opener will hook executives faster.',
          'I do not like reading slides, make them shorter.',
          'Looks fine to me, change nothing.',
        ],
        correctIndex: 1,
        explanation:
            'Pairing genuine praise ("bolster the point") with an audience-focused benefit ("hook executives faster") makes feedback easy to act on.',
        relatedWordId: 'synthesize',
      ),
      QuizQuestion(
        id: 'tone_evidence',
        mode: QuizMode.toneUpgrade,
        prompt: 'Which phrasing strengthens a proposal with balanced credibility?',
        contextQuote: 'Original: "Two users liked it, so everyone in the country will buy it."',
        options: [
          'These two interviews prove guaranteed market dominance.',
          'These early interviews are encouraging, with the caveat that we should avoid extrapolating across the full market yet.',
          'Data never matters when you trust your gut.',
          'Let us spend the whole yearly budget tomorrow.',
        ],
        correctIndex: 1,
        explanation:
            'Naming a smart caveat shows critical thinking and builds credibility with thoughtful stakeholders.',
        relatedWordId: 'caveat',
      ),
      QuizQuestion(
        id: 'tone_resilience',
        mode: QuizMode.toneUpgrade,
        prompt: 'Upgrade this update after a missed deadline:',
        contextQuote: 'Original: "Everything broke and I am really stressed."',
        options: [
          'Not my fault, the server acted weird again.',
          'To be candid, we hit an unexpected regression; we have isolated the cause and mitigated impact with a staged fix.',
          'Ignore yesterday completely and check back next month.',
          'I do not know when it will ever work.',
        ],
        correctIndex: 1,
        explanation:
            'Candid ownership paired with concrete mitigation ("isolated... mitigated impact") inspires confidence under pressure.',
        relatedWordId: 'mitigate',
      ),
    ];
  }

  static String _maskWord(String sentence, String word) {
    final pattern = RegExp(
      r'\b' + RegExp.escape(word) + r'(s|ed|ing|d)?\b',
      caseSensitive: false,
    );
    return sentence.replaceFirst(pattern, '____');
  }
}
