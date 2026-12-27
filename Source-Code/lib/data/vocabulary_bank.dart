import 'package:wordiva/models/word_entry.dart';

/// Curated offline English vocabulary and expression curriculum for Wordiva.
class VocabularyBank {
  static const List<WordEntry> entries = [
    // WORKPLACE
    WordEntry(
      id: 'articulate',
      word: 'articulate',
      phonetic: '/ɑːrˈtɪk.jə.leɪt/',
      syllables: ['ar', 'tic', 'u', 'late'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'verb / adjective',
      cefr: CefrLevel.b2,
      category: WordCategory.workplace,
      definition: 'To express complex thoughts or feelings clearly and effectively.',
      plainEnglish: 'Put tricky ideas into crisp words anyone can follow.',
      upgradeFrom: 'She explained the problem really well.',
      upgradeTo: 'She articulated the root cause with remarkable clarity.',
      collocations: [
        'articulate a vision',
        'clearly articulated',
        'articulate concerns',
      ],
      examples: [
        WordExample(
          contextLabel: 'Meeting',
          sentence:
              'Before we vote, let me articulate the main trade-off for the launch.',
        ),
        WordExample(
          contextLabel: 'Interview',
          sentence:
              'Strong leaders articulate expectations early so teams stay aligned.',
        ),
      ],
      nuanceTip:
          'Unlike "fluent" (smooth flow), "articulate" highlights precision and well-structured ideas.',
      synonyms: ['express clearly', 'crystallize', 'frame'],
    ),
    WordEntry(
      id: 'pragmatic',
      word: 'pragmatic',
      phonetic: '/præɡˈmæt.ɪk/',
      syllables: ['prag', 'mat', 'ic'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.c1,
      category: WordCategory.workplace,
      definition:
          'Dealing with things sensibly and realistically in a way based on practical results.',
      plainEnglish: 'Focused on what actually works in the real world.',
      upgradeFrom: 'Let us pick a realistic and simple plan.',
      upgradeTo: 'Let us take a pragmatic approach that ships this week.',
      collocations: [
        'pragmatic approach',
        'pragmatic compromise',
        'remain pragmatic',
      ],
      examples: [
        WordExample(
          contextLabel: 'Planning',
          sentence:
              'Given the two-week deadline, cutting non-essential charts is the pragmatic call.',
        ),
        WordExample(
          contextLabel: 'Daily',
          sentence:
              'She is optimistic about the goal yet pragmatic about the daily effort required.',
        ),
      ],
      nuanceTip:
          'Carries a positive tone of grounded wisdom—contrast with "cynical" or "rigid".',
      synonyms: ['practical', 'grounded', 'realistic'],
    ),
    WordEntry(
      id: 'streamline',
      word: 'streamline',
      phonetic: '/ˈstriːm.laɪn/',
      syllables: ['stream', 'line'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'verb',
      cefr: CefrLevel.b2,
      category: WordCategory.workplace,
      definition:
          'To make a system or process simpler, faster, and more efficient by removing extra steps.',
      plainEnglish: 'Trim wasted steps so work flows smoothly.',
      upgradeFrom: 'We made the onboarding steps easier and faster.',
      upgradeTo: 'We streamlined onboarding from six steps down to two.',
      collocations: [
        'streamline workflows',
        'streamline approvals',
        'streamlined experience',
      ],
      examples: [
        WordExample(
          contextLabel: 'Operations',
          sentence:
              'Automating invoice checks helped us streamline our weekly close.',
        ),
        WordExample(
          contextLabel: 'Product',
          sentence:
              'A streamlined checkout reduces drop-offs on mobile devices.',
        ),
      ],
      nuanceTip:
          'Great action verb for resumes and status updates because it implies measurable simplification.',
      synonyms: ['simplify', 'optimize', 'declutter'],
    ),
    WordEntry(
      id: 'corroborate',
      word: 'corroborate',
      phonetic: '/kəˈrɒb.ə.reɪt/',
      syllables: ['cor', 'rob', 'o', 'rate'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'verb',
      cefr: CefrLevel.c1,
      category: WordCategory.workplace,
      definition:
          'To confirm or give independent support to a statement, theory, or finding.',
      plainEnglish: 'Back up a claim with second-source proof.',
      upgradeFrom: 'The survey data also shows that my point is true.',
      upgradeTo: 'Recent customer interviews corroborate what the analytics show.',
      collocations: [
        'corroborate a claim',
        'corroborate findings',
        'independent evidence',
      ],
      examples: [
        WordExample(
          contextLabel: 'Research',
          sentence:
              'Three separate usability tests corroborated the navigation issue.',
        ),
        WordExample(
          contextLabel: 'Review',
          sentence:
              'Do we have support tickets that corroborate this latency spike?',
        ),
      ],
      nuanceTip:
          'Stronger than "agree with"—it implies bringing fresh evidence that confirms the same conclusion.',
      synonyms: ['substantiate', 'verify', 'confirm'],
    ),
    WordEntry(
      id: 'mitigate',
      word: 'mitigate',
      phonetic: '/ˈmɪt.ɪ.ɡeɪt/',
      syllables: ['mit', 'i', 'gate'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'verb',
      cefr: CefrLevel.c1,
      category: WordCategory.workplace,
      definition: 'To make something harmful, unpleasant, or risky less severe.',
      plainEnglish: 'Reduce the impact or risk of a problem.',
      upgradeFrom: 'We can lower the bad effects of a server outage.',
      upgradeTo: 'Staged rollouts help mitigate the risk of a widespread outage.',
      collocations: [
        'mitigate risk',
        'mitigate the impact',
        'mitigation plan',
      ],
      examples: [
        WordExample(
          contextLabel: 'Project',
          sentence:
              'Adding a backup speaker mitigated the risk of a last-minute cancellation.',
        ),
        WordExample(
          contextLabel: 'Communication',
          sentence:
              'Early transparency mitigates frustration when schedules slip.',
        ),
      ],
      nuanceTip:
          'You mitigate a *risk* or *negative impact*, not a positive goal—never say "mitigate success".',
      synonyms: ['alleviate', 'cushion', 'lessen'],
    ),
    WordEntry(
      id: 'leverage',
      word: 'leverage',
      phonetic: '/ˈlev.ər.ɪdʒ/',
      syllables: ['lev', 'er', 'age'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'verb / noun',
      cefr: CefrLevel.b2,
      category: WordCategory.workplace,
      definition:
          'To use an existing strength, tool, or advantage to achieve maximum effect.',
      plainEnglish: 'Put what you already have to smart work.',
      upgradeFrom: 'We should use our existing templates to go faster.',
      upgradeTo: 'We can leverage our existing templates to cut prep time in half.',
      collocations: [
        'leverage strengths',
        'leverage existing tools',
        'gain leverage',
      ],
      examples: [
        WordExample(
          contextLabel: 'Strategy',
          sentence:
              'Our small team leveraged community feedback to prioritize the top three fixes.',
        ),
        WordExample(
          contextLabel: 'Career',
          sentence:
              'Highlight how you leveraged cross-team skills in your last role.',
        ),
      ],
      nuanceTip:
          'Avoid overusing "leverage" as a buzzword for simple "use"—save it when an existing asset multiplies results.',
      synonyms: ['harness', 'capitalize on', 'build on'],
    ),

    // EVERYDAY
    WordEntry(
      id: 'candid',
      word: 'candid',
      phonetic: '/ˈkæn.dɪd/',
      syllables: ['can', 'did'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.b2,
      category: WordCategory.everyday,
      definition: 'Truthful and straightforward; frank without being harsh.',
      plainEnglish: 'Honest, open, and direct in a refreshing way.',
      upgradeFrom: 'To be totally honest with you, I felt overwhelmed.',
      upgradeTo: 'To be candid, the pace this month felt unsustainable.',
      collocations: [
        'candid feedback',
        'a candid conversation',
        'to be candid',
      ],
      examples: [
        WordExample(
          contextLabel: '1-on-1',
          sentence:
              'Thank you for being candid about the workload—it helps us rebalance.',
        ),
        WordExample(
          contextLabel: 'Daily',
          sentence:
              'I appreciate friends who give candid advice instead of empty praise.',
        ),
      ],
      nuanceTip:
          'Unlike "blunt" (which can feel sharp), "candid" implies respectful, constructive honesty.',
      synonyms: ['frank', 'forthright', 'straightforward'],
    ),
    WordEntry(
      id: 'empathy',
      word: 'empathy',
      phonetic: '/ˈem.pə.θi/',
      syllables: ['em', 'pa', 'thy'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'noun',
      cefr: CefrLevel.b1,
      category: WordCategory.everyday,
      definition:
          'The ability to understand and share the feelings and perspective of another person.',
      plainEnglish: 'Truly stepping into someone else’s shoes.',
      upgradeFrom: 'Good support agents care about how customers feel.',
      upgradeTo: 'Leading with empathy turns tense support calls into trust.',
      collocations: [
        'lead with empathy',
        'deep empathy',
        'show empathy toward',
      ],
      examples: [
        WordExample(
          contextLabel: 'Social',
          sentence:
              'Listening without interrupting is the simplest way to show empathy.',
        ),
        WordExample(
          contextLabel: 'Design',
          sentence:
              'User research builds empathy for people navigating unfamiliar tools.',
        ),
      ],
      nuanceTip:
          'Empathy means feeling *with* someone; sympathy often implies feeling sorry *for* them from a distance.',
      synonyms: ['compassion', 'understanding', 'attunement'],
    ),
    WordEntry(
      id: 'resilient',
      word: 'resilient',
      phonetic: '/rɪˈzɪl.i.ənt/',
      syllables: ['re', 'sil', 'ient'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.b2,
      category: WordCategory.everyday,
      definition:
          'Able to recover quickly from difficulties, setbacks, or sudden change.',
      plainEnglish: 'Bouncing back steadily when things go wrong.',
      upgradeFrom: 'Our team recovered fast after the failed demo.',
      upgradeTo: 'The team stayed resilient and shipped a clean patch within hours.',
      collocations: [
        'resilient mindset',
        'resilient under pressure',
        'build resilience',
      ],
      examples: [
        WordExample(
          contextLabel: 'Personal',
          sentence:
              'Consistent small habits make learners far more resilient after a missed day.',
        ),
        WordExample(
          contextLabel: 'Engineering',
          sentence:
              'Offline caching makes mobile apps resilient on shaky connections.',
        ),
      ],
      nuanceTip:
          'Applies naturally to people, teams, habits, and technical systems alike.',
      synonyms: ['adaptable', 'bounce-back', 'steady'],
    ),
    WordEntry(
      id: 'serendipity',
      word: 'serendipity',
      phonetic: '/ˌser.ənˈdɪp.ə.ti/',
      syllables: ['ser', 'en', 'dip', 'i', 'ty'],
      stressedSyllableIndex: 2,
      partOfSpeech: 'noun',
      cefr: CefrLevel.c2,
      category: WordCategory.everyday,
      definition:
          'The occurrence of valuable or pleasant discoveries happening by happy chance.',
      plainEnglish: 'A lucky, unexpected discovery that turns out great.',
      upgradeFrom: 'Meeting my future co-founder on that delayed train was pure luck.',
      upgradeTo:
          'Meeting my co-founder on that delayed train felt like pure serendipity.',
      collocations: [
        'pure serendipity',
        'moment of serendipity',
        'spark serendipity',
      ],
      examples: [
        WordExample(
          contextLabel: 'Storytelling',
          sentence:
              'The best cafe conversations often begin with a little serendipity.',
        ),
        WordExample(
          contextLabel: 'Culture',
          sentence:
              'Shared hallways create room for serendipity between different teams.',
        ),
      ],
      nuanceTip:
          'Always positive—never use "serendipity" for an unfortunate accident.',
      synonyms: ['happy accident', 'fortuity', 'lucky twist'],
    ),
    WordEntry(
      id: 'tactful',
      word: 'tactful',
      phonetic: '/ˈtækt.fəl/',
      syllables: ['tact', 'ful'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.b2,
      category: WordCategory.everyday,
      definition:
          'Showing skill and sensitivity in dealing with people or difficult topics.',
      plainEnglish: 'Saying hard things gently without hurting pride.',
      upgradeFrom: 'She told him the draft was weak in a polite way.',
      upgradeTo: 'She offered a tactful critique that left him energized to revise.',
      collocations: [
        'tactful reminder',
        'tactful phrasing',
        'handle tactfully',
      ],
      examples: [
        WordExample(
          contextLabel: 'Daily',
          sentence:
              'A tactful host changes the subject when a dinner conversation turns awkward.',
        ),
        WordExample(
          contextLabel: 'Workplace',
          sentence:
              'Framing edits as questions is a tactful way to review someone’s writing.',
        ),
      ],
      nuanceTip:
          'Tactfulness pairs honesty with timing and tone—it is never fake flattery.',
      synonyms: ['considerate', 'gracious', 'sensitive'],
    ),
    WordEntry(
      id: 'resonate',
      word: 'resonate',
      phonetic: '/ˈrez.ə.neɪt/',
      syllables: ['res', 'o', 'nate'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'verb',
      cefr: CefrLevel.b2,
      category: WordCategory.everyday,
      definition:
          'To evoke a deep feeling of shared meaning, agreement, or emotional connection.',
      plainEnglish: 'Hit home and truly connect with someone.',
      upgradeFrom: 'Your story really meant a lot to the audience.',
      upgradeTo: 'Your opening story really resonated with everyone in the room.',
      collocations: [
        'resonate deeply',
        'resonate with listeners',
        'strike a chord',
      ],
      examples: [
        WordExample(
          contextLabel: 'Speaking',
          sentence:
              'Concrete examples almost always resonate more than abstract slogans.',
        ),
        WordExample(
          contextLabel: 'Daily',
          sentence:
              'That advice about pacing yourself really resonated with me.',
        ),
      ],
      nuanceTip:
          'Pair with "with" when referring to people: "This message resonates *with* new learners."',
      synonyms: ['connect deeply', 'ring true', 'strike a chord'],
    ),

    // PERSUASION & COMMUNICATION
    WordEntry(
      id: 'nuanced',
      word: 'nuanced',
      phonetic: '/ˈnjuː.ɑːnst/',
      syllables: ['nu', 'anced'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.c1,
      category: WordCategory.persuasion,
      definition:
          'Characterized by subtle shades of meaning, balance, or thoughtful distinction.',
      plainEnglish: 'Rich with subtle detail rather than black-and-white.',
      upgradeFrom: 'The debate is more complicated than just yes or no.',
      upgradeTo: 'This topic deserves a more nuanced perspective than a quick poll.',
      collocations: [
        'nuanced view',
        'nuanced discussion',
        'capture the nuance',
      ],
      examples: [
        WordExample(
          contextLabel: 'Discussion',
          sentence:
              'Good communicators give nuanced answers when simple labels mislead.',
        ),
        WordExample(
          contextLabel: 'Writing',
          sentence:
              'Her essay offered a nuanced comparison of remote and hybrid mentorship.',
        ),
      ],
      nuanceTip:
          'Great word to invite deeper thinking without sounding dismissive of the other person.',
      synonyms: ['subtle', 'layered', 'balanced'],
    ),
    WordEntry(
      id: 'pivotal',
      word: 'pivotal',
      phonetic: '/ˈpɪv.ə.təl/',
      syllables: ['piv', 'o', 'tal'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.c1,
      category: WordCategory.persuasion,
      definition: 'Of crucial importance in shaping the outcome or direction of something.',
      plainEnglish: 'A turning-point moment or factor everything hinges on.',
      upgradeFrom: 'That single customer call was very important for our pivot.',
      upgradeTo: 'That customer call proved pivotal in reshaping our roadmap.',
      collocations: [
        'pivotal moment',
        'play a pivotal role',
        'pivotal decision',
      ],
      examples: [
        WordExample(
          contextLabel: 'Storytelling',
          sentence:
              'Learning to ask open questions was a pivotal shift in my communication.',
        ),
        WordExample(
          contextLabel: 'Strategy',
          sentence:
              'Q3 onboarding will be pivotal for long-term retention.',
        ),
      ],
      nuanceTip:
          'Save "pivotal" for true turning points rather than routine tasks so it keeps its impact.',
      synonyms: ['decisive', 'critical', 'defining'],
    ),
    WordEntry(
      id: 'concise',
      word: 'concise',
      phonetic: '/kənˈsaɪs/',
      syllables: ['con', 'cise'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.b1,
      category: WordCategory.persuasion,
      definition:
          'Giving a lot of clear information in few words; brief yet complete.',
      plainEnglish: 'Short, crisp, and zero fluff.',
      upgradeFrom: 'Try to make your update shorter so busy people read it.',
      upgradeTo: 'Keep your executive summary concise—three bullets max.',
      collocations: [
        'concise summary',
        'clear and concise',
        'concise explanation',
      ],
      examples: [
        WordExample(
          contextLabel: 'Email',
          sentence:
              'A concise subject line doubles the chance of a timely reply.',
        ),
        WordExample(
          contextLabel: 'Speaking',
          sentence:
              'Practicing out loud helps you turn rambling thoughts into concise answers.',
        ),
      ],
      nuanceTip:
          '"Brief" only means short; "concise" means short *while still delivering full value*.',
      synonyms: ['succinct', 'crisp', 'to the point'],
    ),
    WordEntry(
      id: 'foster',
      word: 'foster',
      phonetic: '/ˈfɒs.tər/',
      syllables: ['fos', 'ter'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'verb',
      cefr: CefrLevel.b2,
      category: WordCategory.persuasion,
      definition: 'To encourage the steady growth or development of an idea, habit, or culture.',
      plainEnglish: 'Nurture an environment where good things grow.',
      upgradeFrom: 'Weekly demos help create better trust across teams.',
      upgradeTo: 'Weekly demos foster curiosity and trust across teams.',
      collocations: [
        'foster trust',
        'foster collaboration',
        'foster a culture of',
      ],
      examples: [
        WordExample(
          contextLabel: 'Leadership',
          sentence:
              'Admitting mistakes openly fosters psychological safety.',
        ),
        WordExample(
          contextLabel: 'Learning',
          sentence:
              'Daily low-stakes conversations foster real speaking confidence.',
        ),
      ],
      nuanceTip:
          'Use for gradual, cultural, or relational qualities (trust, innovation, dialogue) rather than physical objects.',
      synonyms: ['cultivate', 'encourage', 'nurture'],
    ),
    WordEntry(
      id: 'compelling',
      word: 'compelling',
      phonetic: '/kəmˈpel.ɪŋ/',
      syllables: ['com', 'pel', 'ling'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.b2,
      category: WordCategory.persuasion,
      definition:
          'Evoking strong interest, attention, or conviction in a powerful, irresistible way.',
      plainEnglish: 'So clear and persuasive it wins attention naturally.',
      upgradeFrom: 'She gave a very good reason to invest in accessibility.',
      upgradeTo: 'She made a compelling case for prioritizing accessibility now.',
      collocations: [
        'compelling case',
        'compelling narrative',
        'compelling reason',
      ],
      examples: [
        WordExample(
          contextLabel: 'Pitch',
          sentence:
              'Real customer quotes make any product pitch twice as compelling.',
        ),
        WordExample(
          contextLabel: 'Writing',
          sentence:
              'Start with a compelling question rather than background history.',
        ),
      ],
      nuanceTip:
          'Implies persuasive magnetism through logic or story—not forcefulness.',
      synonyms: ['persuasive', 'captivating', 'convincing'],
    ),
    WordEntry(
      id: 'diplomatic',
      word: 'diplomatic',
      phonetic: '/ˌdɪp.ləˈmæt.ɪk/',
      syllables: ['dip', 'lo', 'mat', 'ic'],
      stressedSyllableIndex: 2,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.b2,
      category: WordCategory.persuasion,
      definition:
          'Skilled at managing sensitive conversations and disagreements without creating hostility.',
      plainEnglish: 'Firm on boundaries yet gracious with people.',
      upgradeFrom: 'He found a polite way to say no to the extra scope.',
      upgradeTo:
          'He gave a diplomatic decline that protected the sprint and the relationship.',
      collocations: [
        'diplomatic response',
        'diplomatic tone',
        'handle diplomatically',
      ],
      examples: [
        WordExample(
          contextLabel: 'Negotiation',
          sentence:
              'A diplomatic pause lets you choose thoughtful words instead of reacting.',
        ),
        WordExample(
          contextLabel: 'Email',
          sentence:
              'Thank you for the diplomatic wording on that client update.',
        ),
      ],
      nuanceTip:
          'In communication coaching, "diplomatic" means preserving alignment while still naming the truth.',
      synonyms: ['tactful', 'measured', 'gracious'],
    ),

    // IDIOMS & PHRASAL EXPRESSIONS
    WordEntry(
      id: 'read_the_room',
      word: 'read the room',
      phonetic: '/riːd ðə ruːm/',
      syllables: ['read', 'the', 'room'],
      stressedSyllableIndex: 2,
      partOfSpeech: 'idiom',
      cefr: CefrLevel.b2,
      category: WordCategory.idioms,
      definition:
          'To sense the unspoken mood, energy, and attitudes of the people present.',
      plainEnglish: 'Notice how others feel before deciding what to say next.',
      upgradeFrom: 'He noticed everyone looked tired and skipped the long slides.',
      upgradeTo:
          'He read the room, saw everyone was drained, and jumped to the key decision.',
      collocations: [
        'ability to read the room',
        'read the room quickly',
        'fail to read the room',
      ],
      examples: [
        WordExample(
          contextLabel: 'Leadership',
          sentence:
              'Great presenters read the room and pause when they spot puzzled faces.',
        ),
        WordExample(
          contextLabel: 'Social',
          sentence:
              'Reading the room helps you know when to crack a joke and when to listen.',
        ),
      ],
      nuanceTip:
          'Very natural in spoken English and leadership coaching; avoid in formal legal contracts.',
      synonyms: ['sense the mood', 'gauge the atmosphere', 'tune in'],
    ),
    WordEntry(
      id: 'on_the_same_page',
      word: 'on the same page',
      phonetic: '/ɒn ðə seɪm peɪdʒ/',
      syllables: ['on', 'the', 'same', 'page'],
      stressedSyllableIndex: 2,
      partOfSpeech: 'idiom',
      cefr: CefrLevel.b1,
      category: WordCategory.idioms,
      definition: 'Sharing the exact same understanding or agreement about a plan.',
      plainEnglish: 'Everyone agrees on what is happening and what comes next.',
      upgradeFrom: 'Let us confirm that we all understand the launch date.',
      upgradeTo: 'Before we wrap up, let us make sure we are on the same page.',
      collocations: [
        'get on the same page',
        'stay on the same page',
        'ensure everyone is on the same page',
      ],
      examples: [
        WordExample(
          contextLabel: 'Meeting',
          sentence:
              'A two-line recap email keeps design and engineering on the same page.',
        ),
        WordExample(
          contextLabel: 'Daily',
          sentence:
              'Let us check dates early so we stay on the same page for the trip.',
        ),
      ],
      nuanceTip:
          'Always use "on" (never "in") the same page.',
      synonyms: ['aligned', 'in agreement', 'seeing eye to eye'],
    ),
    WordEntry(
      id: 'circle_back',
      word: 'circle back',
      phonetic: '/ˈsɜːr.kəl bæk/',
      syllables: ['cir', 'cle', 'back'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'phrasal verb',
      cefr: CefrLevel.b1,
      category: WordCategory.idioms,
      definition:
          'To return to a topic, question, or person later after gathering more context.',
      plainEnglish: 'Come back to a point at a better moment.',
      upgradeFrom: 'I will ask finance and message you later today.',
      upgradeTo: 'Let me check with finance and circle back by 3 PM.',
      collocations: [
        'circle back later',
        'circle back with updates',
        'circle back to that point',
      ],
      examples: [
        WordExample(
          contextLabel: 'Meeting',
          sentence:
              'Great question—let us park that for five minutes and circle back after the demo.',
        ),
        WordExample(
          contextLabel: 'Follow-up',
          sentence:
              'Circling back on yesterday’s note in case it slipped down your inbox.',
        ),
      ],
      nuanceTip:
          'Pairs best with a concrete time ("circle back Thursday") so it feels dependable, not vague.',
      synonyms: ['follow up', 'revisit', 'touch base'],
    ),
    WordEntry(
      id: 'break_the_ice',
      word: 'break the ice',
      phonetic: '/breɪk ði aɪs/',
      syllables: ['break', 'the', 'ice'],
      stressedSyllableIndex: 2,
      partOfSpeech: 'idiom',
      cefr: CefrLevel.b1,
      category: WordCategory.idioms,
      definition:
          'To ease initial tension or awkward silence when people first meet or start talking.',
      plainEnglish: 'Warm up the conversation so people feel comfortable.',
      upgradeFrom: 'Her friendly question helped everyone relax at the start.',
      upgradeTo:
          'Her playful opener broke the ice and got the whole table talking.',
      collocations: [
        'break the ice with',
        'icebreaker question',
        'help break the ice',
      ],
      examples: [
        WordExample(
          contextLabel: 'Networking',
          sentence:
              'Asking what brought someone to the event is an easy way to break the ice.',
        ),
        WordExample(
          contextLabel: 'Workshop',
          sentence:
              'A two-minute warm-up prompt breaks the ice in cross-regional calls.',
        ),
      ],
      nuanceTip:
          'Notice "the" changes to /ði/ before the vowel sound of "ice".',
      synonyms: ['warm up the room', 'ease tension', 'open up'],
    ),
    WordEntry(
      id: 'silver_lining',
      word: 'silver lining',
      phonetic: '/ˌsɪl.vər ˈlaɪ.nɪŋ/',
      syllables: ['sil', 'ver', 'li', 'ning'],
      stressedSyllableIndex: 2,
      partOfSpeech: 'idiom',
      cefr: CefrLevel.b2,
      category: WordCategory.idioms,
      definition:
          'A hopeful or positive aspect hidden inside an otherwise disappointing situation.',
      plainEnglish: 'The unexpected good side of a tough moment.',
      upgradeFrom: 'The good thing about the delay is that we caught a bug.',
      upgradeTo:
          'The silver lining of the delay is that we caught a critical edge case.',
      collocations: [
        'find the silver lining',
        'the silver lining is',
        'unexpected silver lining',
      ],
      examples: [
        WordExample(
          contextLabel: 'Daily',
          sentence:
              'Missing the express train had a silver lining—I finished reading the article.',
        ),
        WordExample(
          contextLabel: 'Retrospective',
          sentence:
              'Even tough launches reveal a silver lining when teams learn faster.',
        ),
      ],
      nuanceTip:
          'Acknowledge the difficulty first before naming the silver lining so you stay empathetic.',
      synonyms: ['bright side', 'upside', 'redeeming feature'],
    ),
    WordEntry(
      id: 'ballpark',
      word: 'ballpark figure',
      phonetic: '/ˈbɔːl.pɑːrk ˈfɪɡ.jər/',
      syllables: ['ball', 'park', 'fig', 'ure'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'idiom / noun',
      cefr: CefrLevel.b2,
      category: WordCategory.idioms,
      definition: 'A rough, reasonable estimate when exact numbers are not yet known.',
      plainEnglish: 'An approximate range to guide early planning.',
      upgradeFrom: 'Can you give me a rough guess of the budget needed?',
      upgradeTo: 'Could you share a ballpark figure before we draft the proposal?',
      collocations: [
        'ballpark estimate',
        'in the ballpark of',
        'give a ballpark figure',
      ],
      examples: [
        WordExample(
          contextLabel: 'Planning',
          sentence:
              'Even a ballpark timeline helps partners schedule their design sprint.',
        ),
        WordExample(
          contextLabel: 'Everyday',
          sentence:
              'Repairs should be in the ballpark of two hundred dollars.',
        ),
      ],
      nuanceTip:
          'Great for conversational alignment; switch to "preliminary estimate" in formal contracts.',
      synonyms: ['rough estimate', 'approximate range', 'order of magnitude'],
    ),

    // ACADEMIC & PRECISION
    WordEntry(
      id: 'synthesize',
      word: 'synthesize',
      phonetic: '/ˈsɪn.θə.saɪz/',
      syllables: ['syn', 'the', 'size'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'verb',
      cefr: CefrLevel.c1,
      category: WordCategory.academic,
      definition:
          'To combine separate ideas, facts, or sources into one coherent whole.',
      plainEnglish: 'Connect scattered dots into one clear takeaway.',
      upgradeFrom: 'She put all five user reports together into one brief.',
      upgradeTo:
          'She synthesized five customer interviews into three clear themes.',
      collocations: [
        'synthesize findings',
        'synthesize feedback',
        'synthesis of ideas',
      ],
      examples: [
        WordExample(
          contextLabel: 'Research',
          sentence:
              'Great moderators synthesize competing opinions before proposing a vote.',
        ),
        WordExample(
          contextLabel: 'Study',
          sentence:
              'Writing flashcards in your own words forces you to synthesize concepts.',
        ),
      ],
      nuanceTip:
          '"Summarize" shortens one source; "synthesize" weaves multiple sources into fresh insight.',
      synonyms: ['integrate', 'distill', 'unify'],
    ),
    WordEntry(
      id: 'ambiguous',
      word: 'ambiguous',
      phonetic: '/æmˈbɪɡ.ju.əs/',
      syllables: ['am', 'big', 'u', 'ous'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.b2,
      category: WordCategory.academic,
      definition: 'Open to more than one interpretation; unclear or inexact.',
      plainEnglish: 'Leaving room for different guesses about what is meant.',
      upgradeFrom: 'The deadline sentence in your message is not clear.',
      upgradeTo:
          'The handoff criteria feel slightly ambiguous—could we define done?',
      collocations: [
        'ambiguous wording',
        'leave it ambiguous',
        'clarify ambiguity',
      ],
      examples: [
        WordExample(
          contextLabel: 'Writing',
          sentence:
              'Pronouns without clear nouns often make technical instructions ambiguous.',
        ),
        WordExample(
          contextLabel: 'Leadership',
          sentence:
              'Naming ambiguous ownership early prevents silent delays later.',
        ),
      ],
      nuanceTip:
          'Use "ambiguous" neutrally to invite clarity without blaming the speaker.',
      synonyms: ['unclear', 'open-ended', 'vague'],
    ),
    WordEntry(
      id: 'bolster',
      word: 'bolster',
      phonetic: '/ˈboʊl.stər/',
      syllables: ['bol', 'ster'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'verb',
      cefr: CefrLevel.c1,
      category: WordCategory.academic,
      definition: 'To strengthen, support, or reinforce an argument, mood, or system.',
      plainEnglish: 'Give extra backing so something stands stronger.',
      upgradeFrom: 'Adding two case studies will make our pitch stronger.',
      upgradeTo: 'Adding two customer case studies will bolster our proposal.',
      collocations: [
        'bolster an argument',
        'bolster confidence',
        'bolster support',
      ],
      examples: [
        WordExample(
          contextLabel: 'Persuasion',
          sentence:
              'Concrete before-and-after metrics bolster credibility immediately.',
        ),
        WordExample(
          contextLabel: 'Learning',
          sentence:
              'Daily speaking drills bolster confidence far faster than passive reading.',
        ),
      ],
      nuanceTip:
          'Works equally well for logical arguments ("bolster a claim") and morale ("bolster confidence").',
      synonyms: ['reinforce', 'fortify', 'strengthen'],
    ),
    WordEntry(
      id: 'caveat',
      word: 'caveat',
      phonetic: '/ˈkæv.i.æt/',
      syllables: ['cav', 'e', 'at'],
      stressedSyllableIndex: 0,
      partOfSpeech: 'noun',
      cefr: CefrLevel.c1,
      category: WordCategory.academic,
      definition:
          'A warning, condition, or limitation attached to an otherwise positive statement.',
      plainEnglish: 'An important "yes, with one thing to keep in mind".',
      upgradeFrom: 'I agree with the plan, except for one small warning.',
      upgradeTo: 'I support this direction, with one important caveat on staffing.',
      collocations: [
        'important caveat',
        'add a caveat',
        'with the caveat that',
      ],
      examples: [
        WordExample(
          contextLabel: 'Analysis',
          sentence:
              'Conversion rose 18%, with the caveat that holiday traffic skewed higher.',
        ),
        WordExample(
          contextLabel: 'Decision',
          sentence:
              'Let us approve the pilot with one caveat: we review metrics on Friday.',
        ),
      ],
      nuanceTip:
          'Great for balanced communication—shows critical thinking while still moving forward.',
      synonyms: ['proviso', 'condition', 'qualification'],
    ),
    WordEntry(
      id: 'ubiquitous',
      word: 'ubiquitous',
      phonetic: '/juːˈbɪk.wɪ.təs/',
      syllables: ['u', 'biq', 'ui', 'tous'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'adjective',
      cefr: CefrLevel.c2,
      category: WordCategory.academic,
      definition: 'Present, appearing, or found everywhere at the same time.',
      plainEnglish: 'So common it feels like it is everywhere.',
      upgradeFrom: 'QR codes are now in every single cafe and menu.',
      upgradeTo: 'Contactless QR menus have become ubiquitous across city cafes.',
      collocations: [
        'become ubiquitous',
        'ubiquitous presence',
        'nearly ubiquitous',
      ],
      examples: [
        WordExample(
          contextLabel: 'Technology',
          sentence:
              'Dark mode has become ubiquitous across modern mobile applications.',
        ),
        WordExample(
          contextLabel: 'Culture',
          sentence:
              'Short voice notes are now a ubiquitous part of group chats.',
        ),
      ],
      nuanceTip:
          'Watch the pronunciation: starts with a "yoo" sound (/juː/), not "oo".',
      synonyms: ['omnipresent', 'pervasive', 'everywhere'],
    ),
    WordEntry(
      id: 'extrapolate',
      word: 'extrapolate',
      phonetic: '/ɪkˈstræp.ə.leɪt/',
      syllables: ['ex', 'trap', 'o', 'late'],
      stressedSyllableIndex: 1,
      partOfSpeech: 'verb',
      cefr: CefrLevel.c2,
      category: WordCategory.academic,
      definition:
          'To estimate or infer future trends or unknown facts from existing data.',
      plainEnglish: 'Project a broader pattern from the sample you have.',
      upgradeFrom: 'We should not guess next year’s demand from just two days.',
      upgradeTo:
          'Be cautious about extrapolating annual demand from a two-day spike.',
      collocations: [
        'extrapolate from data',
        'extrapolate trends',
        'careful not to extrapolate',
      ],
      examples: [
        WordExample(
          contextLabel: 'Analytics',
          sentence:
              'From these five pilot teams, we can extrapolate realistic training hours.',
        ),
        WordExample(
          contextLabel: 'Critical Thinking',
          sentence:
              'Small samples make it risky to extrapolate across an entire market.',
        ),
      ],
      nuanceTip:
          'Often used constructively to warn against over-generalizing from small samples.',
      synonyms: ['project', 'infer', 'generalize'],
    ),
  ];
}
