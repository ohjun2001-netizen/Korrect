class TargetPronunciationPoint {
  final String title;
  final String guide;

  const TargetPronunciationPoint({
    required this.title,
    required this.guide,
  });
}

const _hangulBase = 0xAC00;
const _hangulEnd = 0xD7A3;
const _jungCount = 21;
const _jongCount = 28;

const _cho = [
  'ㄱ',
  'ㄲ',
  'ㄴ',
  'ㄷ',
  'ㄸ',
  'ㄹ',
  'ㅁ',
  'ㅂ',
  'ㅃ',
  'ㅅ',
  'ㅆ',
  'ㅇ',
  'ㅈ',
  'ㅉ',
  'ㅊ',
  'ㅋ',
  'ㅌ',
  'ㅍ',
  'ㅎ',
];

const _jung = [
  'ㅏ',
  'ㅐ',
  'ㅑ',
  'ㅒ',
  'ㅓ',
  'ㅔ',
  'ㅕ',
  'ㅖ',
  'ㅗ',
  'ㅘ',
  'ㅙ',
  'ㅚ',
  'ㅛ',
  'ㅜ',
  'ㅝ',
  'ㅞ',
  'ㅟ',
  'ㅠ',
  'ㅡ',
  'ㅢ',
  'ㅣ',
];

class _JamoBag {
  final Set<String> chos;
  final Set<String> jungs;

  const _JamoBag(this.chos, this.jungs);
}

_JamoBag _collectJamo(String text) {
  final chos = <String>{};
  final jungs = <String>{};
  for (final rune in text.runes) {
    if (rune < _hangulBase || rune > _hangulEnd) continue;
    final offset = rune - _hangulBase;
    final cho = offset ~/ (_jungCount * _jongCount);
    final jung = (offset % (_jungCount * _jongCount)) ~/ _jongCount;
    chos.add(_cho[cho]);
    jungs.add(_jung[jung]);
  }
  return _JamoBag(chos, jungs);
}

List<TargetPronunciationPoint> targetPronunciationPoints(String text) {
  final jamo = _collectJamo(text);
  final points = <TargetPronunciationPoint>[];

  if (jamo.jungs.contains('ㅓ') || jamo.jungs.contains('ㅗ')) {
    points.add(const TargetPronunciationPoint(
      title: 'ㅓ/ㅗ 모음',
      guide: 'ㅓ는 입을 자연스럽게 열고, ㅗ는 입술을 둥글게 모아 말해요.',
    ));
  }
  if (jamo.jungs.contains('ㅡ') || jamo.jungs.contains('ㅜ')) {
    points.add(const TargetPronunciationPoint(
      title: 'ㅡ/ㅜ 모음',
      guide: 'ㅡ는 입술을 평평하게, ㅜ는 입술을 앞으로 둥글게 내밀어요.',
    ));
  }
  if (jamo.chos.any({'ㄱ', 'ㅋ', 'ㄲ'}.contains)) {
    points.add(const TargetPronunciationPoint(
      title: 'ㄱ/ㅋ/ㄲ 자음',
      guide: 'ㄱ은 부드럽게, ㅋ은 숨을 세게, ㄲ은 목에 힘을 주고 짧게 말해요.',
    ));
  }
  if (jamo.chos.any({'ㄷ', 'ㅌ', 'ㄸ'}.contains)) {
    points.add(const TargetPronunciationPoint(
      title: 'ㄷ/ㅌ/ㄸ 자음',
      guide: '혀끝을 윗잇몸 쪽에 대고 소리의 세기를 구분해요.',
    ));
  }
  if (jamo.chos.any({'ㅂ', 'ㅍ', 'ㅃ'}.contains)) {
    points.add(const TargetPronunciationPoint(
      title: 'ㅂ/ㅍ/ㅃ 자음',
      guide: '입술을 닫았다 열면서 ㅍ은 숨을 세게, ㅃ은 짧고 단단하게 말해요.',
    ));
  }
  if (jamo.chos.any({'ㅈ', 'ㅊ', 'ㅉ'}.contains)) {
    points.add(const TargetPronunciationPoint(
      title: 'ㅈ/ㅊ/ㅉ 자음',
      guide: '입 앞쪽에서 소리를 만들고, ㅊ은 숨을 더 강하게 내보내요.',
    ));
  }

  if (points.isEmpty) {
    points.add(const TargetPronunciationPoint(
      title: '문장 리듬',
      guide: '문장을 한 번에 빠르게 말하지 말고 단어별로 또박또박 말해요.',
    ));
  }

  return points.take(3).toList();
}
