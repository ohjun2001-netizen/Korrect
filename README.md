# Korrect

**고려인 아동을 위한 AI 한국어 말하기 학습 앱**

한양대학교 ERICA 음성인식 수업 프로젝트. 안산 아리랑 고려인지원센터의 현장 조사를 바탕으로, 러시아어 억양 간섭이 고착화되기 전인 8~12세 고려인 아동이 **판단받지 않고 안전하게 한국어로 말할 수 있는 환경**을 제공한다.

- **STT** (Whisper 로컬) 로 아이 발화를 텍스트화
- **운율 분석** (피치·리듬·강세·포먼트·MFCC 등 9종) + **프로필 기반 채점** 으로 원어민 대비 유사도 점수 산출
- **Gemini LLM** 이 시나리오(병원·은행·출입국) 속 상대역을 맡아 실시간 대화
- **발음 드릴** 로 ㅓ/ㅗ, ㅡ/ㅜ, 된소리·거센소리 등 고려인 학습자 취약 음소 반복 연습

---

## 📁 저장소 구조

```
Korrect/
├── main.py                 # FastAPI 엔트리포인트
├── config.py               # 환경 설정 (pydantic-settings)
├── requirements.txt        # Python 의존성
├── .env.example            # 환경변수 샘플
├── routers/                # API 라우터
│   ├── stt.py              #   POST /api/stt
│   ├── prosody.py          #   POST /api/prosody
│   ├── chat.py             #   POST /api/chat
│   ├── scenario.py         #   /api/scenario (통합 파이프라인 + 드릴)
│   └── tts_router.py       #   GET /api/tts
├── services/               # 비즈니스 로직
│   ├── whisper_service.py  #   STT (local/OpenAI/Groq/Google 4모드)
│   ├── prosody_service.py  #   운율 분석 + 프로필 기반 채점
│   ├── gemini_service.py   #   Gemini 대화 생성 + fallback
│   ├── scoring_service.py  #   종합 점수 산출
│   └── score_check.py      #   점수 신뢰성 검증 CLI
├── models/
│   └── schemas.py          # Pydantic 응답 모델
├── data/
│   ├── scenarios/*.json        # 시나리오 스크립트
│   ├── references/{id}/*.wav   # 원어민 레퍼런스 오디오 (gTTS)
│   ├── native_profile.json     # 한국인 원어민 음향 프로필 (300개)
│   └── russian_profile.json    # 러시아어권 화자 음향 프로필 (300개)
├── tests/
└── flutter_app/            # Flutter 프론트엔드
    └── lib/
        ├── main.dart
        ├── constants.dart      # API baseUrl 설정
        ├── screens/            # 화면 위젯
        ├── services/           # API 호출 / 오디오 녹음
        ├── data/               # 시나리오·드릴 콘텐츠
        ├── widgets/            # 공용 위젯
        ├── models/             # DTO
        └── utils/              # 자모 분석·발음 진단·포인트 생성
```

---

## 🚀 백엔드 시작하기

### 1. Python 의존성 설치
```bash
pip install -r requirements.txt
```
> `openai-whisper`, `librosa`, `praat-parselmouth` 설치엔 **FFmpeg** 이 필요합니다.
> Windows: `winget install ffmpeg` / macOS: `brew install ffmpeg`

### 2. 환경변수 설정
```bash
cp .env.example .env
```
`.env` 열고 키/모드 채우기:
```
GEMINI_API_KEY=AI...          # 필수 (AI 대화)
WHISPER_MODE=local            # local | api | groq | google
WHISPER_MODEL_SIZE=small      # tiny | base | small | medium | large
                              # CPU 환경 데모 시 small 권장
GEMINI_MODEL=gemini-2.5-flash
```

### 3. 서버 실행
```bash
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

### 4. 동작 확인
- 헬스체크: <http://localhost:8000/health>
- Swagger UI: <http://localhost:8000/docs>

---

## 📱 Flutter 앱 시작하기

### 1. 의존성 설치
```bash
cd flutter_app
flutter pub get
```

### 2. 서버 주소 설정 (`lib/constants.dart`)
```dart
// 실제 기기 (PC IP로 변경)
static const String baseUrl = 'http://<PC_IP>:8000';
// Android 에뮬레이터
// static const String baseUrl = 'http://10.0.2.2:8000';
// 웹 / iOS 시뮬레이터
// static const String baseUrl = 'http://localhost:8000';
```
> PC IP 확인: Windows `ipconfig`, macOS `ifconfig | grep inet`

### 3. 실행
```bash
flutter run                   # 연결된 기기 자동 감지
flutter run -d android        # Android 기기
flutter run -d chrome         # 웹 브라우저
```

---

## 🔌 API 엔드포인트

| 경로 | 메서드 | 설명 |
|---|---|---|
| `/api/stt` | POST | 오디오 → 한국어 텍스트 |
| `/api/prosody` | POST | 운율 분석 (피치·리듬·강세·MFCC·포먼트 등) |
| `/api/chat` | POST | Gemini 시나리오 대화 |
| `/api/scenario` | GET | 시나리오 목록 |
| `/api/scenario/{id}` | GET | 시나리오 상세 |
| `/api/scenario/{id}/opening` | GET | 시나리오 첫 인사 |
| `/api/scenario/{id}/reference/{turn}` | GET | 레퍼런스 오디오 |
| `/api/scenario/{id}/process` | POST | **메인 통합 파이프라인** |
| `/api/scenario/drill/process` | POST | **발음 드릴 파이프라인** (AI 없음) |
| `/api/tts` | GET | 텍스트 → 한국어 TTS |

### 메인 파이프라인 `/api/scenario/{id}/process`

한 번의 요청으로 **STT + 운율 분석 + 프로필 점수 + AI 응답** 을 모두 반환.

**요청 (multipart/form-data):**

| 필드 | 타입 | 설명 |
|---|---|---|
| `audio` | File | 녹음 파일 (wav/webm) |
| `history` | str | 이전 대화 기록 JSON |
| `turn_index` | int | 현재 턴 번호 |

**응답 예시:**
```json
{
  "stt": { "text": "배가 아파요", "language": "ko" },
  "prosody": {
    "score": 82.5,
    "profile_score": 78.3,
    "profile_reliable": true,
    "rhythm_score": 74.2,
    "mfcc_cosine_score": 91.3
  },
  "chat": {
    "reply": "아이고, 많이 아팠겠네요. 언제부터 아팠어요?",
    "hint": "어제부터 아팠어요.",
    "hint_ru": "С вчерашнего дня болит."
  },
  "total_score": 78.3
}
```

---

## 🎯 점수 산출 방식

### 프로필 기반 점수 (주 경로)

사용자 발화가 한국인 원어민 발음에 가까운지, 러시아어 억양에 가까운지를 두 기준 프로필과의 거리로 계산한다.

```
점수 = 러시아어_거리 / (원어민_거리 + 러시아어_거리) × 100
```

- 100점 → 원어민 발음에 가까움
- 0점 → 러시아 억양에 가까움

### 신뢰도 판단 (abstain)

아래 조건 중 하나라도 해당되면 프로필 점수 대신 복합 DTW 점수 사용:

| 조건 | 의미 |
|---|---|
| HNR < 1.0 dB | 잡음 / 발성 불명확 |
| 유성 프레임 비율 < 25% | 발화가 너무 짧거나 조용함 |
| 음절 수 < 1 | 발화 미감지 |

### 종합 점수

```
종합 점수 = 운율 점수 × 0.60 + 발음 정확도(STT 일치율) × 0.40
```

### 검증 결과

AIHub 공개 데이터 기반 점수 변별력 1차 검증:

| 그룹 | 샘플 수 | 평균 | 최저 | 최고 | 표준편차 |
|---|---|---|---|---|---|
| 한국인 원어민 | 50명 | **81.1점** | 57.2 | 93.5 | 6.7 |
| 러시아어권 화자 | 50명 | **33.4점** | 18.1 | 59.8 | 8.8 |

두 집단 평균 차이 약 48점으로 점수 변별력 확인.

---

## 🗣️ 시나리오 시스템

| ID | 제목 | 고도화 준비학습 |
|---|---|---|
| `hospital` | 병원 | ✅ |
| `bank` | 은행 | ✅ (QA 추천 흐름) |
| `immigration` | 출입국 | ✅ |

각 시나리오는 **준비 학습 → 문장 만들기 → AI 대화** 흐름으로 구성. Gemini는 시스템 프롬프트에 설정된 역할 안에서 응답하며, 주제 이탈 시 자동으로 시나리오로 복귀. API 한도 초과나 오류 발생 시 사전 준비된 fallback 응답으로 자동 전환.

---

## 🔤 발음 드릴

고려인 학습자가 자주 어려워하는 음소를 중심으로 구성:

| 드릴 세트 | 대상 |
|---|---|
| ㅓ / ㅗ | 모음 구분 |
| ㅡ / ㅜ | 모음 구분 |
| ㄱ / ㅋ / ㄲ | 자음 삼중 대립 |
| ㄷ / ㅌ / ㄸ | 자음 삼중 대립 |
| ㅂ / ㅍ / ㅃ | 자음 삼중 대립 |
| ㅈ / ㅊ / ㅉ | 자음 삼중 대립 |

드릴 파이프라인은 Gemini 호출 없이 STT + 발음 점수만 실행해 빠르게 동작.

---

## 🎧 STT 모드

| 모드 | 설명 | 키 필요 | 오프라인 |
|---|---|---|---|
| `local` | 서버 내 Whisper 직접 실행 | ❌ | ✅ |
| `api` | OpenAI Whisper API | `OPENAI_API_KEY` | ❌ |
| `groq` | Groq Whisper API (빠름) | `GROQ_API_KEY` | ❌ |
| `google` | Google Cloud STT | `GOOGLE_CREDENTIALS_PATH` | ❌ |

> CPU 환경 데모 시 `WHISPER_MODEL_SIZE=small` 권장 (medium 대비 약 3배 빠름)

---

## 👥 팀 역할

| 담당 | 역할 | 주요 파일 |
|---|---|---|
| **권오준** | AI/백엔드 리드 | `services/`, `routers/`, `data/`, 프로필 기반 채점, Gemini fallback |
| **Damisola Talabi** | 운율 분석 | `services/prosody_service.py`, `services/scoring_service.py` |
| **Batkhuu Bolderdene** | AI 대화 / 시나리오 | `services/gemini_service.py`, `data/scenarios/*.json` |
| **양석원** | 프론트엔드 (코어) | `flutter_app/lib/`, 마이크 녹음, API 통합 |
| **이태경** | 프론트엔드 / QA | 시나리오·점수 UI, 드릴 화면, 버그 트래킹 |

---

## 📌 알려진 제약

- STT `local` 모드여도 Gemini 대화는 인터넷 필요
- CPU 환경에서 Whisper medium 기준 한 발화당 2~5초 소요 → 데모 시 `small` 권장
- Windows에서 `praat-parselmouth` 설치 실패 시 포먼트 분석만 비활성화되고 나머지는 정상 동작
- 실기기 연결 시 폰과 PC가 동일 네트워크(같은 와이파이·핫스팟)에 있어야 함
