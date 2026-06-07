import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

import '../constants.dart';
import '../data/scenario_learning_sets.dart';
import '../models/scenario_model.dart';
import 'scenario_screen.dart';
import 'word_drill_screen.dart';

class ScenarioPrepScreen extends StatefulWidget {
  final Scenario scenario;

  const ScenarioPrepScreen({super.key, required this.scenario});

  @override
  State<ScenarioPrepScreen> createState() => _ScenarioPrepScreenState();
}

class _ScenarioPrepScreenState extends State<ScenarioPrepScreen> {
  String? _selectedNoun;
  String? _selectedVerb;
  late ConfettiController _confettiController;

  // 상황 카드 한/러 데이터 (VocabPrepScreen)
  static const _situationData = <String, Map<String, String>>{
    'hospital': {'ko': '병원에서', 'ru': 'В больнице', 'icon': '🏥'},
    'bank': {'ko': '은행에서', 'ru': 'В банке', 'icon': '🏦'},
    'immigration': {'ko': '출입국에서', 'ru': 'В миграционной службе', 'icon': '🛂'},
  };

  // 러시아어 번역 (VocabPrepScreen)
  static const _verbTranslations = <String, List<String>>{
    'hospital': ['болит', 'записался', 'дайте', 'нужно', 'кашляю'],
    'bank': ['хочу обменять', 'хочу открыть', 'хочу отправить', 'нужно'],
    'immigration': ['хочу продлить', 'подаю заявку', 'нужно', 'записался'],
  };

  static const _nounTranslations = <String, List<String>>{
    'hospital': ['голова', 'живот', 'горло', 'лекарство', 'приём', 'анализ'],
    'bank': ['деньги', 'счёт', 'карта', 'документ', 'воны', 'обмен'],
    'immigration': ['виза', 'паспорт', 'документы', 'запись', 'проживание', 'заявка'],
  };

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  bool get _isQaRecommended => widget.scenario.id == 'bank';

  bool get _bothSelected => _selectedNoun != null && _selectedVerb != null;

  bool get _isCombinationValid {
    final noun = _selectedNoun;
    final verb = _selectedVerb;
    if (noun == null || verb == null) return false;
    final set = learningSetForScenario(widget.scenario.id, widget.scenario.title);
    return set.isValidCombination(noun, verb);
  }

  String? get _builtSentence {
    final noun = _selectedNoun;
    final verb = _selectedVerb;
    if (noun == null || verb == null) return null;
    if (!_isCombinationValid) return null;
    return _combineSentence(noun, verb);
  }

  bool _hasFinalConsonant(String text) {
    if (text.isEmpty) return false;
    final rune = text.runes.last;
    if (rune < 0xAC00 || rune > 0xD7A3) return false;
    return (rune - 0xAC00) % 28 != 0;
  }

  String _subjectParticle(String noun) => _hasFinalConsonant(noun) ? '이' : '가';
  String _objectParticle(String noun) => _hasFinalConsonant(noun) ? '을' : '를';

  // 자동사: 명사 선택을 무시하고 동사 자체만 문장으로 출력.
  static const _intransitiveVerbs = {'열이 나요', '기침해요'};

  String _combineSentence(String noun, String verb) {
    final v = verb.replaceAll('.', '').trim();
    if (_intransitiveVerbs.contains(v)) return '$v.';
    if (v == '주세요') return '$noun 주세요.';
    if (v == '있어요') return '$noun 어디에 있어요?';
    if (v == '아파요') return '$noun${_subjectParticle(noun)} 아파요.';
    if (v == '필요해요') return '$noun${_subjectParticle(noun)} 필요해요.';
    if (v == '얼마예요') return '$noun 얼마예요?';
    if (v.contains('싶어요')) return '$noun${_objectParticle(noun)} $v.';
    if (v.endsWith('해요') || v.endsWith('했어요') || v.endsWith('할게요')) {
      return '$noun${_objectParticle(noun)} $v.';
    }
    return '$noun $v.';
  }

  @override
  Widget build(BuildContext context) {
    final set = learningSetForScenario(widget.scenario.id, widget.scenario.title);
    final situation = _situationData[widget.scenario.id];
    final verbsRu = _verbTranslations[widget.scenario.id] ?? [];
    final nounsRu = _nounTranslations[widget.scenario.id] ?? [];

    return Scaffold(
      backgroundColor: const Color(AppConstants.bgColor),
      appBar: AppBar(
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2.5),
            color: Colors.white.withValues(alpha: 0.18),
          ),
          child: const Text(
            'Korrect',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              shadows: [Shadow(color: Colors.black26, offset: Offset(0, 3), blurRadius: 0)],
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '1 / 2',
              style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF9500), Color(0xFFFFC107)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ElevatedButton.icon(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => ScenarioScreen(scenario: widget.scenario)),
            ),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            label: const Text('대화 연습 시작하기'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(AppConstants.primaryColor),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 상황 카드 (VocabPrepScreen)
              if (situation != null) ...[
                _SituationCard(situation: situation),
                const SizedBox(height: 16),
              ],
              if (_isQaRecommended) ...[
                const _DemoFlowCard(),
                const SizedBox(height: 16),
              ],
              // 동사 칩 (한/러 병기)
              _BilingualChipSection(
                title: '어떤 동사가 필요해요?',
                titleRu: 'Какие глаголы нужны?',
                color: const Color(0xFFFF9500),
                values: set.verbs,
                translations: verbsRu,
                selectedValue: _selectedVerb,
                onSelected: (v) => setState(() => _selectedVerb = v),
              ),
              const SizedBox(height: 14),
              // 명사 칩 (한/러 병기)
              _BilingualChipSection(
                title: '상황별 핵심 단어',
                titleRu: 'Ключевые слова',
                color: const Color(AppConstants.primaryColor),
                values: set.nouns,
                translations: nounsRu,
                selectedValue: _selectedNoun,
                onSelected: (v) => setState(() => _selectedNoun = v),
              ),
              const SizedBox(height: 14),
              // 문장 빌더 (ScenarioPrepScreen)
              _SentenceBuilderSection(
                selectedNoun: _selectedNoun,
                selectedVerb: _selectedVerb,
                builtSentence: _builtSentence,
                showInvalidWarning: _bothSelected && !_isCombinationValid,
                onPractice: (sentence) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => WordDrillScreen(targetWord: sentence)),
                  );
                },
                onSentenceBuilt: () => _confettiController.play(),
              ),
              const SizedBox(height: 14),
              // 기본 문장 (ScenarioPrepScreen)
              _SentenceSection(
                sentences: set.sentences,
                onPractice: (sentence) => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => WordDrillScreen(targetWord: sentence)),
                ),
              ),
              const SizedBox(height: 14),
              // 발음 포인트 (ScenarioPrepScreen)
              _PronunciationPointSection(points: set.pronunciationPoints),
              const SizedBox(height: 88),
            ],
          ),
          // 컨페티 (VocabPrepScreen)
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 30,
              gravity: 0.3,
              colors: const [
                Color(0xFFFFD600),
                Color(0xFF27AE60),
                Color(0xFF4DD8F0),
                Color(0xFFC97EE8),
                Color(0xFFFF8C00),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 상황 카드 ──────────────────────────────────────────────────────────────────

class _SituationCard extends StatelessWidget {
  final Map<String, String> situation;

  const _SituationCard({required this.situation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD600),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0xFFC9A800), offset: Offset(0, 4), blurRadius: 0),
        ],
      ),
      child: Row(
        children: [
          Text(situation['icon']!, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                situation['ko']!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF5a3a00),
                ),
              ),
              Text(
                situation['ru']!,
                style: const TextStyle(fontSize: 12, color: Color(0xFF7a5200)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── QA 추천 배너 ───────────────────────────────────────────────────────────────

class _DemoFlowCard extends StatelessWidget {
  const _DemoFlowCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF90CAF9)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.flag_outlined, color: Color(0xFF1982C4), size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'QA 시연 추천 흐름: 단어를 고르고 문장을 만든 뒤, 대화 연습에서 같은 표현을 말하고 학습 기록을 확인해요.',
              style: TextStyle(
                color: Color(0xFF145A86),
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 한/러 칩 섹션 ──────────────────────────────────────────────────────────────

class _BilingualChipSection extends StatelessWidget {
  final String title;
  final String titleRu;
  final Color color;
  final List<String> values;
  final List<String> translations;
  final String? selectedValue;
  final ValueChanged<String>? onSelected;

  const _BilingualChipSection({
    required this.title,
    required this.titleRu,
    required this.color,
    required this.values,
    required this.translations,
    this.selectedValue,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return _PrepCard(
      title: title,
      subtitle: titleRu,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (int i = 0; i < values.length; i++)
            GestureDetector(
              onTap: () => onSelected?.call(values[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: values[i] == selectedValue ? color : color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: values[i] == selectedValue ? color : color.withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      values[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: values[i] == selectedValue ? Colors.white : color,
                      ),
                    ),
                    if (i < translations.length)
                      Text(
                        translations[i],
                        style: TextStyle(
                          fontSize: 10,
                          color: values[i] == selectedValue
                              ? Colors.white70
                              : color.withValues(alpha: 0.6),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── 문장 빌더 ──────────────────────────────────────────────────────────────────

class _SentenceBuilderSection extends StatefulWidget {
  final String? selectedNoun;
  final String? selectedVerb;
  final String? builtSentence;
  final bool showInvalidWarning;
  final void Function(String) onPractice;
  final VoidCallback onSentenceBuilt;

  const _SentenceBuilderSection({
    required this.selectedNoun,
    required this.selectedVerb,
    required this.builtSentence,
    required this.showInvalidWarning,
    required this.onPractice,
    required this.onSentenceBuilt,
  });

  @override
  State<_SentenceBuilderSection> createState() => _SentenceBuilderSectionState();
}

class _SentenceBuilderSectionState extends State<_SentenceBuilderSection> {
  String? _prevSentence;

  @override
  void didUpdateWidget(_SentenceBuilderSection old) {
    super.didUpdateWidget(old);
    if (widget.builtSentence != null && widget.builtSentence != _prevSentence) {
      _prevSentence = widget.builtSentence;
      widget.onSentenceBuilt();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentence = widget.builtSentence;
    return _PrepCard(
      title: '내 문장 만들기',
      subtitle: 'Составьте своё предложение',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(AppConstants.bgColor),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFC107)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _BuilderToken(
                  label: widget.selectedNoun ?? '명사 선택',
                  active: widget.selectedNoun != null,
                  color: const Color(AppConstants.primaryColor),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.add_rounded, size: 18, color: Colors.black45),
                ),
                _BuilderToken(
                  label: widget.selectedVerb ?? '동사/표현 선택',
                  active: widget.selectedVerb != null,
                  color: const Color(AppConstants.accentColor),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (widget.showInvalidWarning) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFB74D)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFF57C00)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '이 조합은 자연스럽지 않아요.\n다른 단어 조합을 선택해보세요.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF8D4B00),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Text(
                sentence ?? '위의 칩을 골라 문장을 만들어보세요.',
                style: TextStyle(
                  fontSize: sentence == null ? 14 : 18,
                  fontWeight: sentence == null ? FontWeight.w500 : FontWeight.w900,
                  color: sentence == null ? Colors.black54 : Colors.black87,
                ),
              ),
              if (sentence != null) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () => widget.onPractice(sentence),
                    icon: const Icon(Icons.mic_rounded, size: 18),
                    label: const Text('이 문장 연습'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(AppConstants.accentColor),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _BuilderToken extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;

  const _BuilderToken({required this.label, required this.active, required this.color});

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active ? color : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: active ? Colors.white : color,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

// ── 기본 문장 ──────────────────────────────────────────────────────────────────

class _SentenceSection extends StatelessWidget {
  final List<String> sentences;
  final void Function(String) onPractice;

  const _SentenceSection({required this.sentences, required this.onPractice});

  @override
  Widget build(BuildContext context) {
    return _PrepCard(
      title: '기본 문장 연습',
      subtitle: 'Практика базовых фраз',
      child: Column(
        children: [
          for (final sentence in sentences)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: const Color(AppConstants.bgColor),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFC107)),
              ),
              child: ListTile(
                title: Text(sentence, style: const TextStyle(fontWeight: FontWeight.w700)),
                trailing: const Icon(Icons.mic_rounded, color: Color(AppConstants.accentColor)),
                onTap: () => onPractice(sentence),
              ),
            ),
        ],
      ),
    );
  }
}

// ── 발음 포인트 ────────────────────────────────────────────────────────────────

class _PronunciationPointSection extends StatelessWidget {
  final List<String> points;

  const _PronunciationPointSection({required this.points});

  @override
  Widget build(BuildContext context) {
    return _PrepCard(
      title: '러시아권 학습자 발음 포인트',
      subtitle: 'Советы по произношению',
      child: Column(
        children: [
          for (final point in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.tips_and_updates_outlined, color: Color(AppConstants.accentColor), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(point, style: const TextStyle(fontSize: 14, height: 1.35)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── 공통 카드 컨테이너 ─────────────────────────────────────────────────────────

class _PrepCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _PrepCard({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
