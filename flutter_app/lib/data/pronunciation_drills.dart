class DrillSet {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final List<String> words;

  const DrillSet({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.words,
  });
}

DrillSet? drillSetForPhoneme(String phoneme) {
  const toSetId = {
    'ㄱ': 'consonant_g',
    'ㅋ': 'consonant_g',
    'ㄲ': 'consonant_g',
    'ㄷ': 'consonant_d',
    'ㅌ': 'consonant_d',
    'ㄸ': 'consonant_d',
    'ㅂ': 'consonant_b',
    'ㅍ': 'consonant_b',
    'ㅃ': 'consonant_b',
    'ㅈ': 'consonant_j',
    'ㅊ': 'consonant_j',
    'ㅉ': 'consonant_j',
    'ㅓ': 'vowel_eo_o',
    'ㅗ': 'vowel_eo_o',
    'ㅡ': 'vowel_eu_u',
    'ㅜ': 'vowel_eu_u',
  };
  final id = toSetId[phoneme];
  if (id == null) return null;
  for (final set in koryoSaramDrills) {
    if (set.id == id) return set;
  }
  return null;
}

const koryoSaramDrills = <DrillSet>[
  DrillSet(
    id: 'vowel_eo_o',
    title: 'ㅓ / ㅗ 구분',
    subtitle: '센터 QA에서 가장 중요하다고 나온 모음',
    emoji: '👄',
    words: [
      '어디에 있어요?',
      '오이 얼마예요?',
      '머리가 아파요.',
      '목이 아파요.',
      '돈을 바꾸고 싶어요.',
      '봉투 주세요.',
    ],
  ),
  DrillSet(
    id: 'vowel_eu_u',
    title: 'ㅡ / ㅜ 구분',
    subtitle: '입술을 평평하게 vs 앞으로 둥글게',
    emoji: '🗣️',
    words: [
      '우유 어디에 있어요?',
      '물 하나 주세요.',
      '그 문장을 읽어요.',
      '신분증 있어요.',
      '서류가 필요해요.',
    ],
  ),
  DrillSet(
    id: 'consonant_g',
    title: 'ㄱ / ㅋ / ㄲ',
    subtitle: '평음, 거센소리, 된소리 구분',
    emoji: '🎯',
    words: [
      '계좌를 만들고 싶어요.',
      '카드가 필요해요.',
      '깎아 주세요.',
      '기침이 나요.',
      '검사 예약했어요.',
    ],
  ),
  DrillSet(
    id: 'consonant_d',
    title: 'ㄷ / ㅌ / ㄸ',
    subtitle: '혀끝으로 시작 소리를 또렷하게',
    emoji: '🥁',
    words: [
      '돈을 바꾸고 싶어요.',
      '토요일에 예약했어요.',
      '따뜻한 물 주세요.',
      '도와주세요.',
      '통역이 필요해요.',
    ],
  ),
  DrillSet(
    id: 'consonant_b',
    title: 'ㅂ / ㅍ / ㅃ',
    subtitle: '입술을 닫았다가 여는 힘 구분',
    emoji: '💬',
    words: [
      '비자를 연장하고 싶어요.',
      '필요한 서류가 있어요?',
      '빵 하나 주세요.',
      '배가 아파요.',
      '빼 주세요.',
    ],
  ),
  DrillSet(
    id: 'consonant_j',
    title: 'ㅈ / ㅊ / ㅉ',
    subtitle: '입 앞쪽에서 나는 소리 구분',
    emoji: '✨',
    words: [
      '진료 예약했어요.',
      '친구와 같이 왔어요.',
      '짧게 말해볼게요.',
      '신청서를 주세요.',
      '천천히 말할게요.',
    ],
  ),
];
