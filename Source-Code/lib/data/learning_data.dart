import 'package:material_ui/material_ui.dart';

class VocabularyTopic {
  const VocabularyTopic({
    required this.name,
    required this.icon,
    required this.description,
    required this.words,
  });

  final String name;
  final IconData icon;
  final String description;
  final List<TopicWord> words;
}

class TopicWord {
  const TopicWord({
    required this.word,
    required this.meaning,
    required this.tamilMeaning,
    required this.example,
    required this.usage,
  });
  final String word;
  final String meaning;
  final String tamilMeaning;
  final String example;
  final String usage;
}

class CommunicationLesson {
  const CommunicationLesson({
    required this.title,
    required this.icon,
    required this.prompt,
    required this.example,
    required this.tamilMeaning,
    required this.tips,
  });
  final String title;
  final IconData icon;
  final String prompt;
  final String example;
  final String tamilMeaning;
  final List<String> tips;
}

const kTopics = <VocabularyTopic>[
  VocabularyTopic(
    name: 'Daily Life',
    icon: Icons.wb_sunny_outlined,
    description: 'Words for everyday conversations and routines.',
    words: [
      TopicWord(
        word: 'routine',
        meaning: 'A regular way of doing things.',
        tamilMeaning: 'தினசரி பழக்கம்',
        example: 'My morning routine includes reading.',
        usage: 'Use when talking about daily habits.',
      ),
      TopicWord(
        word: 'errand',
        meaning: 'A short trip to do a task.',
        tamilMeaning: 'சிறு வேலைப் பயணம்',
        example: 'I ran an errand to the post office.',
        usage: 'Use for small outside tasks.',
      ),
      TopicWord(
        word: 'convenient',
        meaning: 'Easy and suitable for your needs.',
        tamilMeaning: 'வசதியான',
        example: 'Online payments are convenient.',
        usage: 'Use when something saves effort.',
      ),
      TopicWord(
        word: 'commute',
        meaning: 'Travel regularly between home and work/school.',
        tamilMeaning: 'தினசரி பயணம்',
        example: 'My commute takes 30 minutes.',
        usage: 'Use for daily travel.',
      ),
      TopicWord(
        word: 'appointment',
        meaning: 'An arranged meeting at a time.',
        tamilMeaning: 'நியமனம்',
        example: 'I have a doctor appointment.',
        usage: 'Use for scheduled meetings.',
      ),
      TopicWord(
        word: 'purchase',
        meaning: 'To buy something.',
        tamilMeaning: 'வாங்குதல்',
        example: 'She made a purchase online.',
        usage: 'Use in shopping contexts.',
      ),
    ],
  ),
  VocabularyTopic(
    name: 'Education',
    icon: Icons.school_outlined,
    description: 'Build the language of learning and discovery.',
    words: [
      TopicWord(
        word: 'curriculum',
        meaning: 'Subjects taught in a course.',
        tamilMeaning: 'பாடத்திட்டம்',
        example: 'The curriculum includes communication skills.',
        usage: 'Use when discussing studies.',
      ),
      TopicWord(
        word: 'assignment',
        meaning: 'Work given to a student.',
        tamilMeaning: 'பணி / ஒப்படைப்பு',
        example: 'I submitted my assignment on time.',
        usage: 'Use for homework/tasks.',
      ),
      TopicWord(
        word: 'comprehend',
        meaning: 'To understand fully.',
        tamilMeaning: 'முழுமையாக புரிந்துகொள்',
        example: 'Read slowly to comprehend the passage.',
        usage: 'Use for deep understanding.',
      ),
      TopicWord(
        word: 'lecture',
        meaning: 'An educational talk.',
        tamilMeaning: 'விரிவுரை',
        example: 'The lecture was very informative.',
        usage: 'Use in college contexts.',
      ),
      TopicWord(
        word: 'scholarship',
        meaning: 'Financial support for studies.',
        tamilMeaning: 'உதவித்தொகை',
        example: 'She won a scholarship.',
        usage: 'Use for education funding.',
      ),
      TopicWord(
        word: 'research',
        meaning: 'Careful study to discover facts.',
        tamilMeaning: 'ஆராய்ச்சி',
        example: 'His research improved the project.',
        usage: 'Use for investigation/study.',
      ),
    ],
  ),
  VocabularyTopic(
    name: 'Technology',
    icon: Icons.memory_outlined,
    description: 'Explore words shaping our digital world.',
    words: [
      TopicWord(
        word: 'algorithm',
        meaning: 'A set of steps to solve a problem.',
        tamilMeaning: 'அல்காரிதம் / படிநிலை முறை',
        example: 'The algorithm sorts data quickly.',
        usage: 'Use in programming/problem solving.',
      ),
      TopicWord(
        word: 'interface',
        meaning: 'A point where users interact with a system.',
        tamilMeaning: 'இடைமுகம்',
        example: 'The app interface is simple.',
        usage: 'Use for UI/design.',
      ),
      TopicWord(
        word: 'encryption',
        meaning: 'Converting data into a secure form.',
        tamilMeaning: 'குறியாக்கம்',
        example: 'Encryption protects passwords.',
        usage: 'Use for security topics.',
      ),
      TopicWord(
        word: 'database',
        meaning: 'An organized collection of data.',
        tamilMeaning: 'தரவுத்தளம்',
        example: 'The database stores user profiles.',
        usage: 'Use for data storage.',
      ),
      TopicWord(
        word: 'software',
        meaning: 'Programs used by a computer or phone.',
        tamilMeaning: 'மென்பொருள்',
        example: 'Update the software regularly.',
        usage: 'Use for apps/programs.',
      ),
      TopicWord(
        word: 'automation',
        meaning: 'Using technology to do work automatically.',
        tamilMeaning: 'தானியக்கம்',
        example: 'Automation saves time.',
        usage: 'Use for automatic processes.',
      ),
    ],
  ),
  VocabularyTopic(
    name: 'Business',
    icon: Icons.business_center_outlined,
    description: 'Communicate clearly in the world of business.',
    words: [
      TopicWord(
        word: 'revenue',
        meaning: 'Income earned by a business.',
        tamilMeaning: 'வருவாய்',
        example: 'Revenue increased this quarter.',
        usage: 'Use in finance/business reports.',
      ),
      TopicWord(
        word: 'negotiate',
        meaning: 'To discuss to reach an agreement.',
        tamilMeaning: 'பேச்சுவார்த்தை செய்',
        example: 'We negotiated the price.',
        usage: 'Use in deals/agreements.',
      ),
      TopicWord(
        word: 'stakeholder',
        meaning: 'A person affected by a decision.',
        tamilMeaning: 'பங்குதாரர் / தொடர்புடையவர்',
        example: 'Stakeholders approved the plan.',
        usage: 'Use in projects/business.',
      ),
      TopicWord(
        word: 'strategy',
        meaning: 'A plan to achieve a goal.',
        tamilMeaning: 'திட்டம் / உத்தி',
        example: 'Our strategy focuses on quality.',
        usage: 'Use for planning.',
      ),
      TopicWord(
        word: 'deadline',
        meaning: 'The latest time to finish something.',
        tamilMeaning: 'கடைசி காலக்கெடு',
        example: 'Meet the deadline.',
        usage: 'Use for time limits.',
      ),
      TopicWord(
        word: 'invoice',
        meaning: 'A bill for goods or services.',
        tamilMeaning: 'விலைப்பட்டியல்',
        example: 'Please send the invoice.',
        usage: 'Use in payments/billing.',
      ),
    ],
  ),
  VocabularyTopic(
    name: 'Communication',
    icon: Icons.forum_outlined,
    description: 'Choose the right words to connect with others.',
    words: [
      TopicWord(
        word: 'articulate',
        meaning: 'Express clearly.',
        tamilMeaning: 'தெளிவாக வெளிப்படுத்து',
        example: 'She articulated her ideas well.',
        usage: 'Use for clear speaking.',
      ),
      TopicWord(
        word: 'clarify',
        meaning: 'Make something easier to understand.',
        tamilMeaning: 'தெளிவுபடுத்து',
        example: 'Could you clarify the question?',
        usage: 'Use when confused.',
      ),
      TopicWord(
        word: 'concise',
        meaning: 'Short and clear.',
        tamilMeaning: 'சுருக்கமான',
        example: 'Keep your answer concise.',
        usage: 'Use for brief communication.',
      ),
      TopicWord(
        word: 'empathy',
        meaning: 'Understanding others\' feelings.',
        tamilMeaning: 'பிறர் உணர்வை புரிதல்',
        example: 'Empathy builds trust.',
        usage: 'Use in relationships/teamwork.',
      ),
      TopicWord(
        word: 'persuade',
        meaning: 'Convince someone.',
        tamilMeaning: 'ஈர்த்து சம்மதிக்க வை',
        example: 'He persuaded the team.',
        usage: 'Use for influence.',
      ),
      TopicWord(
        word: 'feedback',
        meaning: 'Comments to improve performance.',
        tamilMeaning: 'கருத்து / பின்னூட்டம்',
        example: 'I appreciate your feedback.',
        usage: 'Use at work/college.',
      ),
    ],
  ),
  VocabularyTopic(
    name: 'Travel',
    icon: Icons.travel_explore_outlined,
    description: 'Feel at home wherever your journey takes you.',
    words: [
      TopicWord(
        word: 'itinerary',
        meaning: 'A planned route or schedule of travel.',
        tamilMeaning: 'பயண திட்டம்',
        example: 'Our itinerary includes three cities.',
        usage: 'Use for trip planning.',
      ),
      TopicWord(
        word: 'destination',
        meaning: 'The place you are going to.',
        tamilMeaning: 'சேருமிடம்',
        example: 'Paris is our destination.',
        usage: 'Use for travel goals.',
      ),
      TopicWord(
        word: 'reservation',
        meaning: 'An arrangement to keep something for you.',
        tamilMeaning: 'முன்பதிவு',
        example: 'I have a hotel reservation.',
        usage: 'Use for bookings.',
      ),
      TopicWord(
        word: 'departure',
        meaning: 'The act of leaving.',
        tamilMeaning: 'புறப்பாடு',
        example: 'Departure is at 8 AM.',
        usage: 'Use for travel times.',
      ),
      TopicWord(
        word: 'accommodation',
        meaning: 'A place to stay.',
        tamilMeaning: 'தங்குமிடம்',
        example: 'We found affordable accommodation.',
        usage: 'Use for lodging.',
      ),
      TopicWord(
        word: 'luggage',
        meaning: 'Bags carried while traveling.',
        tamilMeaning: 'பயணப்பெட்டி',
        example: 'Keep your luggage close.',
        usage: 'Use at airports/stations.',
      ),
    ],
  ),
  VocabularyTopic(
    name: 'Emotions',
    icon: Icons.favorite_border,
    description: 'Put feelings and experiences into words.',
    words: [
      TopicWord(
        word: 'resilient',
        meaning: 'Able to recover quickly from difficulty.',
        tamilMeaning: 'மீண்டு வரும் திறன் கொண்ட',
        example: 'She stayed resilient after failure.',
        usage: 'Use for strength in hardship.',
      ),
      TopicWord(
        word: 'gratitude',
        meaning: 'A feeling of thankfulness.',
        tamilMeaning: 'நன்றியுணர்வு',
        example: 'Express gratitude daily.',
        usage: 'Use for thanks/appreciation.',
      ),
      TopicWord(
        word: 'anxious',
        meaning: 'Worried or nervous.',
        tamilMeaning: 'கவலையான',
        example: 'He felt anxious before the interview.',
        usage: 'Use for worry.',
      ),
      TopicWord(
        word: 'serene',
        meaning: 'Calm and peaceful.',
        tamilMeaning: 'அமைதியான',
        example: 'The lake looked serene.',
        usage: 'Use for calm scenes/feelings.',
      ),
      TopicWord(
        word: 'confident',
        meaning: 'Sure of yourself.',
        tamilMeaning: 'தன்னம்பிக்கையான',
        example: 'She gave a confident answer.',
        usage: 'Use for self-belief.',
      ),
      TopicWord(
        word: 'frustrated',
        meaning: 'Annoyed because something is difficult.',
        tamilMeaning: 'ஏமாற்றமடைந்த',
        example: 'I felt frustrated by the delay.',
        usage: 'Use when blocked/stuck.',
      ),
    ],
  ),
  VocabularyTopic(
    name: 'Professional English',
    icon: Icons.work_outline,
    description: 'Make a confident impression at work.',
    words: [
      TopicWord(
        word: 'collaborate',
        meaning: 'Work together with others.',
        tamilMeaning: 'ஒத்துழைத்து வேலை செய்',
        example: 'We collaborate on projects.',
        usage: 'Use in teamwork.',
      ),
      TopicWord(
        word: 'proactive',
        meaning: 'Acting before problems happen.',
        tamilMeaning: 'முன்னெச்சரிக்கையான',
        example: 'Be proactive about deadlines.',
        usage: 'Use for initiative.',
      ),
      TopicWord(
        word: 'delegate',
        meaning: 'Give a task to someone else.',
        tamilMeaning: 'பணியை ஒப்படை',
        example: 'A good leader can delegate.',
        usage: 'Use in management.',
      ),
      TopicWord(
        word: 'efficient',
        meaning: 'Working well without waste.',
        tamilMeaning: 'திறமையான',
        example: 'This is an efficient process.',
        usage: 'Use for productivity.',
      ),
      TopicWord(
        word: 'expertise',
        meaning: 'Special skill or knowledge.',
        tamilMeaning: 'நிபுணத்துவம்',
        example: 'Her expertise helped the team.',
        usage: 'Use for skills.',
      ),
      TopicWord(
        word: 'professional',
        meaning: 'Showing good standards at work.',
        tamilMeaning: 'தொழில்முறை',
        example: 'Keep a professional tone in emails.',
        usage: 'Use for workplace behavior.',
      ),
    ],
  ),
];

const kCommunicationLessons = <CommunicationLesson>[
  CommunicationLesson(
    title: 'Self Introduction',
    icon: Icons.person_outline,
    prompt: 'Introduce yourself in a college or interview setting.',
    example: 'Hello, my name is Priya. I am a computer science student, and I enjoy building useful apps.',
    tamilMeaning: 'வணக்கம், என் பெயர் பிரியா. நான் கணினி அறிவியல் மாணவி, பயனுள்ள செயலிகளை உருவாக்குவது எனக்கு பிடிக்கும்.',
    tips: [
      'Start with greeting',
      'Say name and role',
      'Add one strength or interest',
    ],
  ),
  CommunicationLesson(
    title: 'Interview English',
    icon: Icons.badge_outlined,
    prompt: 'Answer: "Tell me about your strengths."',
    example: 'One of my strengths is that I am proactive and willing to learn new skills quickly.',
    tamilMeaning: 'என் பலங்களில் ஒன்று நான் முன்னெச்சரிக்கையாக இருப்பதும் புதிய திறன்களை விரைவாக கற்றுக்கொள்வதும் ஆகும்.',
    tips: ['Be specific', 'Give an example', 'Keep tone confident'],
  ),
  CommunicationLesson(
    title: 'College Communication',
    icon: Icons.school_outlined,
    prompt: 'Ask your teacher for clarification politely.',
    example:
        'Excuse me, could you please clarify the last point of the assignment?',
    tamilMeaning:
        'மன்னிக்கவும், பணியின் கடைசி பகுதியை தயவுசெய்து தெளிவுபடுத்த முடியுமா?',
    tips: ['Use polite words', 'Be clear', 'Thank the person'],
  ),
  CommunicationLesson(
    title: 'Workplace Communication',
    icon: Icons.work_outline,
    prompt: 'Give a project update to your team.',
    example: 'The login feature is complete, and I am currently testing the dashboard.',
    tamilMeaning: 'உள்நுழைவு அம்சம் முடிந்துவிட்டது, தற்போது நான் டாஷ்போர்டை சோதித்து கொண்டிருக்கிறேன்.',
    tips: ['State progress', 'Mention next step', 'Be concise'],
  ),
  CommunicationLesson(
    title: 'Asking Politely',
    icon: Icons.volunteer_activism_outlined,
    prompt: 'Ask for help without sounding rude.',
    example: 'Would you mind helping me with this task when you have a moment?',
    tamilMeaning:
        'உங்களுக்கு நேரம் கிடைத்தால் இந்த பணியில் எனக்கு உதவ முடியுமா?',
    tips: ['Use would/could', 'Respect time', 'Show appreciation'],
  ),
  CommunicationLesson(
    title: 'Group Discussion',
    icon: Icons.groups_outlined,
    prompt: 'Share an idea and build on another speaker’s point.',
    example: 'I agree with your point about teamwork. I would also add that clear communication helps the whole group reach its goal.',
    tamilMeaning: 'குழு பணியைப் பற்றிய உங்கள் கருத்துடன் நான் ஒத்துக்கொள்கிறேன். தெளிவான தொடர்பு குழுவின் இலக்கை அடைய உதவும் என்பதையும் சேர்த்துச் சொல்கிறேன்.',
    tips: [
      'Listen before responding',
      'Connect your point to the discussion',
      'Invite others to share their views',
    ],
  ),
  CommunicationLesson(
    title: 'Professional Email',
    icon: Icons.email_outlined,
    prompt: 'Write a short professional request by email.',
    example: 'Subject: Request for Meeting\n\nDear Sir/Madam,\nI would like to request a short meeting to discuss the project updates.\n\nSincerely,\nAnita',
    tamilMeaning: 'பொருள்: சந்திப்பு கோரிக்கை\n\nஅன்புள்ள ஐயா/அம்மா,\nதிட்டப் புதுப்பிப்புகளைப் பற்றி விவாதிக்க ஒரு சிறிய சந்திப்பைக் கோர விரும்புகிறேன்.\n\nஅன்புடன்,\nஅனிதா',
    tips: ['Clear subject', 'Polite greeting', 'Short request and closing'],
  ),
];

const List<(String, String)> kCommonSentences = [
  ('Could you please help me?', 'தயவுசெய்து எனக்கு உதவ முடியுமா?'),
  (
    'I would like to share my opinion.',
    'என் கருத்தை பகிர விரும்புகிறேன்.',
  ),
  (
    'Thank you for your time and support.',
    'உங்கள் நேரத்திற்கும் ஆதரவிற்கும் நன்றி.',
  ),
  (
    'Could you repeat that, please?',
    'தயவுசெய்து அதை மீண்டும் சொல்ல முடியுமா?',
  ),
  (
    'I am looking forward to working with you.',
    'உங்களுடன் பணியாற்ற ஆவலாக இருக்கிறேன்.',
  ),
  ('Let me check and get back to you.', 'நான் சரிபார்த்து பின்னர் தெரிவிப்பேன்.'),
  ('Could you speak a little slower?', 'தயவுசெய்து சற்று மெதுவாகப் பேச முடியுமா?'),
  ('I appreciate your feedback.', 'உங்கள் கருத்துக்கு நன்றி.'),
  ('What do you think about this idea?', 'இந்த யோசனை பற்றி உங்கள் கருத்து என்ன?'),
  ('Excuse me, could I ask a question?', 'மன்னிக்கவும், ஒரு கேள்வி கேட்கலாமா?'),
];
