import 'package:wordiva/models/communication_scenario.dart';
import 'package:wordiva/models/word_entry.dart';

/// Curated real-world communication scenarios with tone comparisons and coaching.
class ScenarioBank {
  static const List<CommunicationScenario> scenarios = [
    CommunicationScenario(
      id: 'push_back_politely',
      title: 'Pushing Back Without Friction',
      subtitle: 'Protect scope in a planning sync while staying collaborative',
      category: ScenarioCategory.feedback,
      cefr: CefrLevel.b2,
      estimatedMinutes: 3,
      situationBrief:
          'A teammate asks to add an unscheduled analytics dashboard two days before release. You need to protect quality while keeping trust high.',
      coachPrinciple:
          'Validate the intent first, anchor on shared goals, then offer a concrete alternative.',
      dialogue: [
        DialogueTurn(
          speaker: 'Maya (PM)',
          line:
              'Could we squeeze the export dashboard into Friday’s build? Leadership asked about it.',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'I see why visibility matters for Friday. To be candid, adding it now risks breaking core tests.',
          isUserSide: true,
          highlightedWordIds: ['candid'],
        ),
        DialogueTurn(
          speaker: 'Maya (PM)',
          line:
              'Fair point—we definitely cannot afford a shaky release.',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'The pragmatic move is shipping stable checkout Friday, then I will circle back Monday with a lightweight export.',
          isUserSide: true,
          highlightedWordIds: ['pragmatic', 'circle_back'],
        ),
      ],
      toneVariants: [
        ToneVariant(
          register: ToneRegister.casual,
          phrase:
              'Love the idea, though Friday is super tight—can we ship core first and tack that on Monday?',
          whyItWorks:
              'Warm and approachable with close peers; keeps momentum light without sounding rigid.',
          warmthLevel: 5,
          directnessLevel: 3,
        ),
        ToneVariant(
          register: ToneRegister.professional,
          phrase:
              'Adding the export dashboard now introduces testing risk for Friday. I recommend keeping this sprint focused and scheduling it for Monday.',
          whyItWorks:
              'Crisp, objective, and focused on measurable impact rather than personal stress.',
          warmthLevel: 3,
          directnessLevel: 5,
        ),
        ToneVariant(
          register: ToneRegister.diplomatic,
          phrase:
              'I appreciate why leadership wants that visibility. With one caveat on QA capacity, let us protect Friday’s stability and deliver the export first thing Monday.',
          whyItWorks:
              'Honors stakeholder intent while drawing a clear boundary backed by shared quality goals.',
          warmthLevel: 4,
          directnessLevel: 4,
        ),
      ],
      challengePrompt:
          'Maya replies: "Leadership really wants *some* numbers by Friday afternoon." How do you respond?',
      responseOptions: [
        ResponseOption(
          label: 'Blunt refusal',
          text: 'That is impossible. They will just have to wait until next week.',
          feedback:
              'Too abrupt—it shuts down collaboration and offers no bridge to meet the underlying need.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Over-promising',
          text: 'Okay, I will stay up late tonight and try to cram the whole dashboard in.',
          feedback:
              'Sacrifices quality and sets an unsustainable precedent when a lighter option exists.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Pragmatic bridge',
          text:
              'Let us mitigate that gap with a concise three-bullet metric snapshot Friday morning, then build the full view Monday.',
          feedback:
              'Excellent! You addressed the real need (visibility) with a concise, low-risk compromise.',
          isRecommended: true,
        ),
      ],
      speakingChecklist: [
        'Acknowledge the other person’s goal before saying no',
        'Name the concrete trade-off instead of sounding personal',
        'Propose a clear "when" or alternative next step',
      ],
    ),
    CommunicationScenario(
      id: 'constructive_peer_feedback',
      title: 'Giving Constructive Peer Feedback',
      subtitle: 'Turn vague critique into actionable, motivating coaching',
      category: ScenarioCategory.feedback,
      cefr: CefrLevel.c1,
      estimatedMinutes: 4,
      situationBrief:
          'A colleague’s slide deck has great research, but the core recommendation is buried under too much text before an important pitch.',
      coachPrinciple:
          'Lead with what already works, then focus feedback on the listener’s experience.',
      dialogue: [
        DialogueTurn(
          speaker: 'Alex',
          line: 'Hey, did you get a chance to skim my pitch deck?',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'Yes! Your customer quotes really bolster the argument—especially slide four.',
          isUserSide: true,
          highlightedWordIds: ['bolster'],
        ),
        DialogueTurn(
          speaker: 'Alex',
          line: 'Thanks! Anything feel off before tomorrow?',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'If we synthesize slides two and three into one concise opener, executives will catch your big insight right away.',
          isUserSide: true,
          highlightedWordIds: ['synthesize', 'concise'],
        ),
      ],
      toneVariants: [
        ToneVariant(
          register: ToneRegister.casual,
          phrase:
              'The data is awesome! The intro feels a tiny bit dense—maybe lead with your punchline on slide one?',
          whyItWorks:
              'Friendly, encouraging, and frames the tweak as a quick win.',
          warmthLevel: 5,
          directnessLevel: 3,
        ),
        ToneVariant(
          register: ToneRegister.professional,
          phrase:
              'The research base is solid. Condensing the opening two slides into an executive takeaway will make the pitch much more compelling.',
          whyItWorks:
              'Evaluates the artifact objectively and links the change directly to audience persuasion.',
          warmthLevel: 3,
          directnessLevel: 5,
        ),
        ToneVariant(
          register: ToneRegister.diplomatic,
          phrase:
              'You clearly put thoughtful depth into this. To make sure busy stakeholders absorb your best point, what if we surface the recommendation up front?',
          whyItWorks:
              'Invites co-ownership with a collaborative question instead of issuing commands.',
          warmthLevel: 5,
          directnessLevel: 4,
        ),
      ],
      challengePrompt:
          'Alex says: "I worried that cutting details would make it look like I didn’t do enough work." Best response?',
      responseOptions: [
        ResponseOption(
          label: 'Dismissive',
          text: 'Nobody cares about the details, just delete half the slides.',
          feedback:
              'Invalidates Alex’s effort and sounds careless about depth.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Nuanced reframe',
          text:
              'Keep the depth in an appendix! A concise front story signals confidence and keeps the room engaged.',
          feedback:
              'Spot on—validates the rigor while explaining how clarity amplifies credibility.',
          isRecommended: true,
        ),
        ResponseOption(
          label: 'Passive',
          text: 'Oh, in that case just leave it how it is, it is probably fine.',
          feedback:
              'Withholds helpful coaching when Alex specifically asked how to improve.',
          isRecommended: false,
        ),
      ],
      speakingChecklist: [
        'Cite one specific strength before suggesting a change',
        'Frame edits around audience clarity, not personal taste',
        'Offer a concrete suggestion ("what if we...")',
      ],
    ),
    CommunicationScenario(
      id: 'breaking_the_ice',
      title: 'Breaking the Ice & Active Follow-Up',
      subtitle: 'Move past awkward small talk into natural, memorable rapport',
      category: ScenarioCategory.networking,
      cefr: CefrLevel.b1,
      estimatedMinutes: 3,
      situationBrief:
          'You join a mixer or cross-team lunch where you know almost no one and want to spark a genuine conversation.',
      coachPrinciple:
          'Replace generic "What do you do?" questions with curiosity-sparking open prompts.',
      dialogue: [
        DialogueTurn(
          speaker: 'You',
          line:
              'Mind if I join this table? To break the ice—what has been the highlight of your week so far?',
          isUserSide: true,
          highlightedWordIds: ['break_the_ice'],
        ),
        DialogueTurn(
          speaker: 'Jordan',
          line:
              'Haha, honestly wrapping up a marathon workshop on customer onboarding!',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'That sounds intense—did anything surprise you or resonate with the group?',
          isUserSide: true,
          highlightedWordIds: ['resonate'],
        ),
        DialogueTurn(
          speaker: 'Jordan',
          line:
              'Yes! People wanted simpler templates more than new features.',
          isUserSide: false,
        ),
      ],
      toneVariants: [
        ToneVariant(
          register: ToneRegister.casual,
          phrase:
              'Hey! First time at one of these—what got you curious enough to come today?',
          whyItWorks:
              'Relaxed, genuine, and easy for anyone to answer without rehearsed jargon.',
          warmthLevel: 5,
          directnessLevel: 3,
        ),
        ToneVariant(
          register: ToneRegister.professional,
          phrase:
              'Hi, I am Sam from the mobile group. What kind of projects has your team been focusing on this quarter?',
          whyItWorks:
              'Polished and structured, ideal for conferences or partner introductions.',
          warmthLevel: 4,
          directnessLevel: 4,
        ),
        ToneVariant(
          register: ToneRegister.diplomatic,
          phrase:
              'It looks like everyone here just wrapped a busy morning—how has the session been landing for you so far?',
          whyItWorks:
              'Reads the room gracefully and invites reflection at the other person’s pace.',
          warmthLevel: 5,
          directnessLevel: 3,
        ),
      ],
      challengePrompt:
          'Jordan shares a quick story and pauses. How do you deepen rapport naturally?',
      responseOptions: [
        ResponseOption(
          label: 'Topic hijack',
          text: 'Nice. Anyway, let me tell you about my new app idea for five minutes.',
          feedback:
              'Shifts the spotlight too abruptly before showing genuine listening.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Dead-end reply',
          text: 'Oh, cool. Good for you.',
          feedback:
              'Ends the conversational thread and forces the other person to carry all the work.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Reflective follow-up',
          text:
              'That resonates—we noticed the same pattern when we streamlined our onboarding last month. How are you rolling that out?',
          feedback:
              'Connects briefly with shared empathy and hands the microphone back with an open question.',
          isRecommended: true,
        ),
      ],
      speakingChecklist: [
        'Use an open-ended starter ("what" or "how")',
        'Reflect back one detail the speaker mentioned',
        'Ask a natural follow-up before pivoting to yourself',
      ],
    ),
    CommunicationScenario(
      id: 'clarifying_expectations',
      title: 'Clarifying Ambiguous Expectations',
      subtitle: 'Turn fuzzy instructions into crisp, shared alignment',
      category: ScenarioCategory.meetings,
      cefr: CefrLevel.b2,
      estimatedMinutes: 3,
      situationBrief:
          'Your lead ends a call saying "Just pull together something quick on engagement by Thursday," leaving scope and format unclear.',
      coachPrinciple:
          'Never guess silently—propose a concrete interpretation to confirm alignment effortlessly.',
      dialogue: [
        DialogueTurn(
          speaker: 'Lead',
          line: 'Can you pull together something quick on user engagement by Thursday?',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'Happy to! So we are on the same page, are you picturing a one-page summary or a live walkthrough?',
          isUserSide: true,
          highlightedWordIds: ['on_the_same_page'],
        ),
        DialogueTurn(
          speaker: 'Lead',
          line: 'A one-page summary works great—no slides needed.',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'Got it—that removes any ambiguous scope. I will highlight retention trends and two pragmatic next steps.',
          isUserSide: true,
          highlightedWordIds: ['ambiguous', 'pragmatic'],
        ),
      ],
      toneVariants: [
        ToneVariant(
          register: ToneRegister.casual,
          phrase:
              'Sure thing! Quick check—do you want a short Slack recap or a proper doc?',
          whyItWorks:
              'Fast and frictionless; saves hours of overbuilding.',
          warmthLevel: 4,
          directnessLevel: 4,
        ),
        ToneVariant(
          register: ToneRegister.professional,
          phrase:
              'Happy to own this. To align on scope, I plan to deliver a concise one-page brief covering weekly retention by Thursday at noon—does that match what you need?',
          whyItWorks:
              'Makes it effortless for a busy manager to simply reply "Yes, perfect."',
          warmthLevel: 3,
          directnessLevel: 5,
        ),
        ToneVariant(
          register: ToneRegister.diplomatic,
          phrase:
              'I want to make sure this hits the mark for Thursday’s discussion. Would a tight bulleted brief be most helpful, or would supporting charts bolster the point?',
          whyItWorks:
              'Frames clarification around serving their meeting rather than questioning their clarity.',
          warmthLevel: 5,
          directnessLevel: 4,
        ),
      ],
      challengePrompt:
          'What is the strongest way to follow up right after a verbal alignment call?',
      responseOptions: [
        ResponseOption(
          label: 'Silent assumption',
          text: 'Start building a 20-slide deck just in case they change their mind.',
          feedback:
              'Wastes energy and misses the whole point of clarifying scope early.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Two-line recap',
          text:
              'Send a concise message confirming format, key metrics, and Thursday delivery time so everyone stays on the same page.',
          feedback:
              'Crisp and reliable—creates a visible record without sounding bureaucratic.',
          isRecommended: true,
        ),
        ResponseOption(
          label: 'Vague ping',
          text: 'Message "Thanks for chatting, talk Thursday!" with no specifics.',
          feedback:
              'Friendly, but doesn’t lock in the expectations you just clarified.',
          isRecommended: false,
        ),
      ],
      speakingChecklist: [
        'Offer two clear options rather than asking "What do you mean?"',
        'Confirm format, audience, and deadline in one breath',
        'Send a brief written recap to prevent drift',
      ],
    ),
    CommunicationScenario(
      id: 'impact_storytelling',
      title: 'Telling a Concise Impact Story',
      subtitle: 'Articulate accomplishments in interviews without rambling',
      category: ScenarioCategory.storytelling,
      cefr: CefrLevel.c1,
      estimatedMinutes: 4,
      situationBrief:
          'An interviewer asks: "Tell me about a time you resolved a messy cross-team problem." You want a punchy, memorable answer.',
      coachPrinciple:
          'Spend 20% on context, 60% on your decisive action, and 20% on measurable outcome.',
      dialogue: [
        DialogueTurn(
          speaker: 'Interviewer',
          line: 'Tell me about a time you untangled a tricky team bottleneck.',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'The pivotal challenge was that support and engineering used different bug labels, causing two-day delays.',
          isUserSide: true,
          highlightedWordIds: ['pivotal'],
        ),
        DialogueTurn(
          speaker: 'Interviewer',
          line: 'How did you approach getting both sides aligned?',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'I synthesized 40 tickets into five shared tags and streamlined handoffs—cutting triage time in half.',
          isUserSide: true,
          highlightedWordIds: ['synthesize', 'streamline'],
        ),
      ],
      toneVariants: [
        ToneVariant(
          register: ToneRegister.casual,
          phrase:
              'Basically, tickets were bouncing back and forth, so I sat down with both teams, simplified our tags, and cut wait times in half.',
          whyItWorks:
              'Conversational and energetic for informal coffee chats.',
          warmthLevel: 5,
          directnessLevel: 4,
        ),
        ToneVariant(
          register: ToneRegister.professional,
          phrase:
              'We reduced triage delays by 50% after I unified support and engineering around five shared severity tags and a daily 10-minute review.',
          whyItWorks:
              'Result-first framing captures executive attention in the first ten seconds.',
          warmthLevel: 3,
          directnessLevel: 5,
        ),
        ToneVariant(
          register: ToneRegister.diplomatic,
          phrase:
              'Both teams cared deeply about speed, just from different angles. By facilitating a joint audit, we co-created a workflow everyone felt proud to adopt.',
          whyItWorks:
              'Highlights emotional intelligence and cross-team empathy alongside results.',
          warmthLevel: 5,
          directnessLevel: 4,
        ),
      ],
      challengePrompt:
          'You notice you have been speaking for 45 seconds and are halfway through background context. Best pivot?',
      responseOptions: [
        ResponseOption(
          label: 'Keep detailing history',
          text: 'Explain every minor email from week one so nothing is left out.',
          feedback:
              'Loses the listener—too much setup buries your personal leadership.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Jump to the pivot',
          text:
              'Say "To get straight to the turning point—here is the change I introduced and the result it drove..."',
          feedback:
              'Masterful recovery! Signals self-awareness and delivers the compelling takeaway cleanly.',
          isRecommended: true,
        ),
        ResponseOption(
          label: 'Abrupt stop',
          text: 'Stop mid-story and ask "Does that make sense?" before sharing the outcome.',
          feedback:
              'Leaves out the result, which is the most valuable part of an impact story.',
          isRecommended: false,
        ),
      ],
      speakingChecklist: [
        'Name the core bottleneck in one crisp sentence',
        'Use strong action verbs ("streamlined", "synthesized", "led")',
        'Close with a concrete result and one lesson learned',
      ],
    ),
    CommunicationScenario(
      id: 'deescalate_misunderstanding',
      title: 'De-escalating a Tense Misunderstanding',
      subtitle: 'Turn defensiveness into calm curiosity and shared problem-solving',
      category: ScenarioCategory.everyday,
      cefr: CefrLevel.b2,
      estimatedMinutes: 3,
      situationBrief:
          'A collaborator sends a frustrated message thinking you changed a shared schedule without telling them.',
      coachPrinciple:
          'Lower the emotional temperature with empathy first, clarify facts neutrally, then reset next steps.',
      dialogue: [
        DialogueTurn(
          speaker: 'Sam',
          line: 'Why was the client call moved without anyone checking with me?!',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'I understand why that looked sudden—getting blindsided on a calendar change is frustrating.',
          isUserSide: true,
          highlightedWordIds: ['empathy'],
        ),
        DialogueTurn(
          speaker: 'Sam',
          line: 'Yeah, I had prepped for the original slot.',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'To be candid, the client requested an earlier window and my invite note slipped. Let us articulate our prep roles now so you feel covered.',
          isUserSide: true,
          highlightedWordIds: ['candid', 'articulate'],
        ),
      ],
      toneVariants: [
        ToneVariant(
          register: ToneRegister.casual,
          phrase:
              'Ugh, totally get why that was annoying—the client moved it last minute and I forgot to ping you directly. Let us sync for two minutes.',
          whyItWorks:
              'Disarms tension immediately through plain ownership and warmth.',
          warmthLevel: 5,
          directnessLevel: 4,
        ),
        ToneVariant(
          register: ToneRegister.professional,
          phrase:
              'I understand the surprise here. The client asked for an earlier slot, and I should have flagged the change separately. Here is the updated agenda.',
          whyItWorks:
              'Accountable, steady, and skips defensive excuses.',
          warmthLevel: 3,
          directnessLevel: 5,
        ),
        ToneVariant(
          register: ToneRegister.diplomatic,
          phrase:
              'You are right to expect a heads-up before a shift like that. Let me walk through what changed and make sure your prep work stays front and center.',
          whyItWorks:
              'Validates their standard and protects their contribution in front of the client.',
          warmthLevel: 5,
          directnessLevel: 4,
        ),
      ],
      challengePrompt:
          'What word choice keeps a heated thread moving toward repair rather than blame?',
      responseOptions: [
        ResponseOption(
          label: 'Defensive counter',
          text: 'Well you should have checked your email earlier, I sent a calendar ping.',
          feedback:
              'Escalates frustration and shifts focus to winning an argument rather than fixing the moment.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Empathetic ownership',
          text:
              'Acknowledge their frustration first, share what happened candidly, and agree on how to handle changes next time.',
          feedback:
              'Calm, tactful, and resilient—builds deeper trust even after a slip-up.',
          isRecommended: true,
        ),
        ResponseOption(
          label: 'Over-apologetic spiral',
          text: 'Say sorry ten times without sharing the new call time or plan.',
          feedback:
              'Keeps focus on guilt instead of giving your partner practical clarity.',
          isRecommended: false,
        ),
      ],
      speakingChecklist: [
        'Validate the emotion without defending yourself first',
        'Own your part cleanly in one sentence',
        'Pivot to how you will prevent the issue next time',
      ],
    ),
    CommunicationScenario(
      id: 'pitching_skeptical_audience',
      title: 'Pitching to Skeptical Stakeholders',
      subtitle: 'Address objections early with nuanced, evidence-backed framing',
      category: ScenarioCategory.meetings,
      cefr: CefrLevel.c1,
      estimatedMinutes: 4,
      situationBrief:
          'You are proposing a four-day pilot for a new workflow to leaders who worry about cost and distraction.',
      coachPrinciple:
          'Name the smartest objection yourself before critics do—it builds instant credibility.',
      dialogue: [
        DialogueTurn(
          speaker: 'You',
          line:
              'I am proposing a pragmatic four-day pilot to test automated onboarding hints.',
          isUserSide: true,
          highlightedWordIds: ['pragmatic'],
        ),
        DialogueTurn(
          speaker: 'Director',
          line: 'Does this pull engineers off our core roadmap?',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'Fair caveat—that is why we leveraged existing components so engineering effort stays under four hours.',
          isUserSide: true,
          highlightedWordIds: ['caveat', 'leverage'],
        ),
        DialogueTurn(
          speaker: 'Director',
          line: 'Under four hours with clear metrics makes this an easy yes.',
          isUserSide: false,
        ),
      ],
      toneVariants: [
        ToneVariant(
          register: ToneRegister.casual,
          phrase:
              'Hear me out—this is super lightweight, uses stuff we already built, and we will know by Friday if it helps.',
          whyItWorks:
              'Lowers perceived risk and feels fast to test.',
          warmthLevel: 4,
          directnessLevel: 4,
        ),
        ToneVariant(
          register: ToneRegister.professional,
          phrase:
              'This pilot requires under four engineering hours and targets a 15% lift in day-one completion, corroborated by last month’s user study.',
          whyItWorks:
              'Pairs tight effort bounds with corroborated upside.',
          warmthLevel: 3,
          directnessLevel: 5,
        ),
        ToneVariant(
          register: ToneRegister.diplomatic,
          phrase:
              'Protecting roadmap focus is our top priority. With a strict four-day timebox, we can validate demand safely before committing deeper resources.',
          whyItWorks:
              'Shows you share the skeptic’s exact values before asking for approval.',
          warmthLevel: 4,
          directnessLevel: 4,
        ),
      ],
      challengePrompt:
          'A stakeholder asks for an exact ROI guarantee before testing. How should you reply?',
      responseOptions: [
        ResponseOption(
          label: 'Wild guess',
          text: 'I guarantee this will double revenue in two weeks.',
          feedback:
              'Overclaiming destroys credibility when a test hasn’t even run yet.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Balanced ballpark',
          text:
              'We should avoid extrapolating exact annual ROI yet, but based on peer benchmarks a ballpark 10–15% lift is realistic to test this week.',
          feedback:
              'Sharp, nuanced, and trustworthy—sets realistic expectations while keeping momentum.',
          isRecommended: true,
        ),
        ResponseOption(
          label: 'Evasive answer',
          text: 'Who knows, you can never really measure onboarding anyway.',
          feedback:
              'Makes the proposal sound unfocused and difficult to evaluate.',
          isRecommended: false,
        ),
      ],
      speakingChecklist: [
        'State the experiment scope and timebox up front',
        'Pre-empt the biggest cost/risk question with a caveat',
        'Offer a realistic ballpark success metric',
      ],
    ),
    CommunicationScenario(
      id: 'warm_boundaries',
      title: 'Setting Warm Personal Boundaries',
      subtitle: 'Decline extra commitments gracefully without guilt or vagueness',
      category: ScenarioCategory.everyday,
      cefr: CefrLevel.b1,
      estimatedMinutes: 3,
      situationBrief:
          'A friend or colleague asks you to take on an extra favor during an already packed week.',
      coachPrinciple:
          'Be warm toward the person, clear about your bandwidth, and skip over-explaining.',
      dialogue: [
        DialogueTurn(
          speaker: 'Nina',
          line: 'Hey, could you review my 30-page report tonight? I know it is super last-minute!',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'I really appreciate you trusting me with it! To be candid, I am at capacity tonight and could not give it the attention it deserves.',
          isUserSide: true,
          highlightedWordIds: ['candid'],
        ),
        DialogueTurn(
          speaker: 'Nina',
          line: 'Ah, totally understand—worth asking!',
          isUserSide: false,
        ),
        DialogueTurn(
          speaker: 'You',
          line:
              'If a quick 10-minute skim of the executive summary tomorrow morning still helps, let me know!',
          isUserSide: true,
        ),
      ],
      toneVariants: [
        ToneVariant(
          register: ToneRegister.casual,
          phrase:
              'Wish I could tonight, my evening is packed! Happy to glance at the intro over coffee tomorrow if that helps.',
          whyItWorks:
              'Breezy, honest, and preserves warmth without feeling apologetic.',
          warmthLevel: 5,
          directnessLevel: 4,
        ),
        ToneVariant(
          register: ToneRegister.professional,
          phrase:
              'Thank you for sending this over. My schedule is full today, so I cannot commit to a thorough review tonight, though I have 15 minutes tomorrow at 9 AM.',
          whyItWorks:
              'Clear, dependable, and respects your own focus.',
          warmthLevel: 3,
          directnessLevel: 5,
        ),
        ToneVariant(
          register: ToneRegister.diplomatic,
          phrase:
              'I want your report to get careful feedback, and tonight I am stretched too thin to give it justice. Would a targeted check of section one tomorrow work?',
          whyItWorks:
              'Reframes your boundary as caring about quality for them.',
          warmthLevel: 5,
          directnessLevel: 4,
        ),
      ],
      challengePrompt:
          'What makes a "no" feel both respectful and unmistakably clear?',
      responseOptions: [
        ResponseOption(
          label: 'Ambiguous maybe',
          text: 'Mmm maybe, I will see how things go, no promises...',
          feedback:
              'Leaves the other person hanging and creates stress for both sides.',
          isRecommended: false,
        ),
        ResponseOption(
          label: 'Tactful clarity',
          text:
              'Give a warm, unambiguous "no" to tonight’s ask, and offer a smaller option only if you genuinely have space.',
          feedback:
              'Perfect balance of tactful empathy and clear personal boundaries.',
          isRecommended: true,
        ),
        ResponseOption(
          label: 'Guilt-filled essay',
          text: 'Write three paragraphs listing every chore you have tonight.',
          feedback:
              'Over-explaining invites negotiation and drains energy unnecessarily.',
          isRecommended: false,
        ),
      ],
      speakingChecklist: [
        'Lead with appreciation without giving a false "maybe"',
        'Keep your reason concise ("at capacity tonight")',
        'Offer a smaller alternative only when genuinely doable',
      ],
    ),
  ];
}
