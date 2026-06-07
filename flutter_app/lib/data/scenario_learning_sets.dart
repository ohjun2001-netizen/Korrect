class ScenarioLearningSet {
  final String scenarioId;
  final String title;
  final List<String> verbs;
  final List<String> nouns;
  final List<String> sentences;
  final List<String> pronunciationPoints;
  // "명사|동사" 형태의 유효한 조합 목록. 비어있으면 검증 안 함.
  final Set<String> validCombinations;

  const ScenarioLearningSet({
    required this.scenarioId,
    required this.title,
    required this.verbs,
    required this.nouns,
    required this.sentences,
    required this.pronunciationPoints,
    this.validCombinations = const {},
  });

  // 자동사(목적어 없이 쓰이는 동사)는 어떤 명사와도 유효로 처리.
  static const _intransitiveVerbs = {'열이 나요', '기침해요'};

  bool isValidCombination(String noun, String verb) {
    if (validCombinations.isEmpty) return true;
    if (_intransitiveVerbs.contains(verb)) return true;
    return validCombinations.contains('$noun|$verb');
  }
}

const scenarioLearningSets = <String, ScenarioLearningSet>{
  'hospital': ScenarioLearningSet(
    scenarioId: 'hospital',
    title: '병원에서 말하기 준비',
    verbs: ['아파요', '예약했어요', '주세요', '열이 나요', '기침해요'],
    nouns: ['머리', '배', '목', '약', '진료', '검사'],
    sentences: [
      '머리가 아파요.',
      '배가 아파요.',
      '목이 아파요.',
      '약 주세요.',
      '진료 예약했어요.',
    ],
    pronunciationPoints: [
      'ㅓ/ㅗ: 머리, 목, 병원처럼 입모양을 구분해요.',
      'ㄱ/ㅋ/ㄲ: 기침, 검사, 괜찮아요의 첫소리를 또렷하게 말해요.',
      '문장 끝 억양: “아파요”는 끝을 자연스럽게 내려요.',
    ],
    validCombinations: {
      '머리|아파요', '배|아파요', '목|아파요',
      '약|주세요',
      '진료|예약했어요', '검사|예약했어요',
    },
  ),
  'bank': ScenarioLearningSet(
    scenarioId: 'bank',
    title: '은행에서 말하기 준비',
    verbs: ['바꾸고 싶어요', '만들고 싶어요', '보내고 싶어요', '필요해요'],
    nouns: ['돈', '계좌', '카드', '신분증', '원화', '환전'],
    sentences: [
      '돈을 바꾸고 싶어요.',
      '계좌를 만들고 싶어요.',
      '카드가 필요해요.',
      '신분증 있어요.',
      '원화로 바꿔 주세요.',
    ],
    pronunciationPoints: [
      'ㄱ/ㅋ/ㄲ: 계좌, 카드, 바꿔의 첫소리를 구분해요.',
      'ㅓ/ㅗ: 돈, 원화, 보내다의 모음을 구분해요.',
      '받침: 돈, 신분증처럼 끝소리를 너무 길게 끌지 않아요.',
    ],
    validCombinations: {
      '돈|바꾸고 싶어요', '계좌|바꾸고 싶어요', '카드|바꾸고 싶어요', '원화|바꾸고 싶어요',
      '계좌|만들고 싶어요', '카드|만들고 싶어요',
      '돈|보내고 싶어요', '원화|보내고 싶어요',
      '돈|필요해요', '계좌|필요해요', '카드|필요해요', '신분증|필요해요', '원화|필요해요', '환전|필요해요',
    },
  ),
  'immigration': ScenarioLearningSet(
    scenarioId: 'immigration',
    title: '출입국에서 말하기 준비',
    verbs: ['연장하고 싶어요', '신청해요', '필요해요', '예약했어요'],
    nouns: ['비자', '여권', '서류', '예약', '체류', '신청서'],
    sentences: [
      '비자를 연장하고 싶어요.',
      '어떤 서류가 필요해요?',
      '예약했어요.',
      '여권 여기 있어요.',
      '신청서를 주세요.',
    ],
    pronunciationPoints: [
      'ㅓ/ㅗ: 서류, 여권, 필요해요의 모음을 구분해요.',
      'ㅈ/ㅊ/ㅉ: 비자, 체류, 신청서의 첫소리를 구분해요.',
      '긴 단어: 연장하고 싶어요는 천천히 끊어서 말해요.',
    ],
    validCombinations: {
      '비자|연장하고 싶어요', '여권|연장하고 싶어요', '서류|연장하고 싶어요', '체류|연장하고 싶어요', '신청서|연장하고 싶어요',
      '비자|신청해요', '여권|신청해요', '서류|신청해요', '예약|신청해요',
      '비자|필요해요', '여권|필요해요', '서류|필요해요', '예약|필요해요', '신청서|필요해요',
      '서류|예약했어요', '신청서|예약했어요',
    },
  ),
};

ScenarioLearningSet learningSetForScenario(String scenarioId, String fallbackTitle) {
  return scenarioLearningSets[scenarioId] ??
      ScenarioLearningSet(
        scenarioId: scenarioId,
        title: '$fallbackTitle 말하기 준비',
        verbs: const ['말해요', '주세요', '있어요'],
        nouns: const ['한국어', '도움', '연습'],
        sentences: const ['도와주세요.', '한국어를 연습해요.', '천천히 말할게요.'],
        pronunciationPoints: const [
          'ㅓ/ㅗ, ㅡ/ㅜ처럼 입모양이 다른 모음을 구분해요.',
          'ㄱ/ㅋ/ㄲ처럼 세기가 다른 자음을 또렷하게 말해요.',
        ],
      );
}
