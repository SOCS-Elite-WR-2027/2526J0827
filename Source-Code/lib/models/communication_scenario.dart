import 'package:wordiva/models/word_entry.dart';

/// Communication register options shown in the Tone Studio.
enum ToneRegister {
  casual('Casual', 'Warm, relaxed, and conversational'),
  professional('Professional', 'Clear, structured, and workplace-ready'),
  diplomatic('Diplomatic', 'Tactful, calm, and consensus-building');

  const ToneRegister(this.label, this.tagline);

  final String label;
  final String tagline;
}

/// Topical domains for real-life communication practice.
enum ScenarioCategory {
  meetings('Meetings & Alignment'),
  feedback('Feedback & Diplomacy'),
  networking('Small Talk & Rapport'),
  storytelling('Interviews & Impact'),
  everyday('Everyday Boundaries');

  const ScenarioCategory(this.label);

  final String label;
}

/// A single turn in a realistic conversation script.
class DialogueTurn {
  const DialogueTurn({
    required this.speaker,
    required this.line,
    required this.isUserSide,
    this.highlightedWordIds = const [],
  });

  final String speaker;
  final String line;
  final bool isUserSide;
  final List<String> highlightedWordIds;
}

/// Register-specific phrasing comparison for the same communicative goal.
class ToneVariant {
  const ToneVariant({
    required this.register,
    required this.phrase,
    required this.whyItWorks,
    required this.warmthLevel,
    required this.directnessLevel,
  });

  final ToneRegister register;
  final String phrase;
  final String whyItWorks;
  final int warmthLevel;
  final int directnessLevel;
}

/// Interactive response option in a scenario's turning-point challenge.
class ResponseOption {
  const ResponseOption({
    required this.label,
    required this.text,
    required this.feedback,
    required this.isRecommended,
  });

  final String label;
  final String text;
  final String feedback;
  final bool isRecommended;
}

/// Real-world communication scenario combining dialogue, tone shifts, and coaching.
class CommunicationScenario {
  const CommunicationScenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.cefr,
    required this.estimatedMinutes,
    required this.situationBrief,
    required this.coachPrinciple,
    required this.dialogue,
    required this.toneVariants,
    required this.challengePrompt,
    required this.responseOptions,
    required this.speakingChecklist,
  });

  final String id;
  final String title;
  final String subtitle;
  final ScenarioCategory category;
  final CefrLevel cefr;
  final int estimatedMinutes;
  final String situationBrief;
  final String coachPrinciple;
  final List<DialogueTurn> dialogue;
  final List<ToneVariant> toneVariants;
  final String challengePrompt;
  final List<ResponseOption> responseOptions;
  final List<String> speakingChecklist;
}
