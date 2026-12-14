# App Store 제출 자료

## 기본 정보

- 이름: 소득공제도우미
- 부제: 연봉만 넣으면 보이는 연말정산 지출 가이드
- 카테고리: 금융
- 연령 등급: 4+
- 개인정보 처리방침 URL: https://sodeuk-gongje-helper.web.app/privacy (원문 `hosting/privacy.html`, `firebase deploy --only hosting`으로 배포)
- 마케팅 URL: https://sodeuk-gongje-helper.web.app (AdMob이 이 도메인의 `/app-ads.txt`를 확인해요. 원문 `hosting/app-ads.txt`)
- 앱 개인정보 (App Privacy): Google AdMob과 Firebase(Analytics·Crashlytics) 때문에 "데이터 수집함"으로 답해요 (아래 표). 입력한 급여·가족 정보는 기기에만 있어요.
- 추적 (ATT): 예. 허용 여부는 첫 실행 후 묻고, `NSUserTrackingUsageDescription`에 이유를 적었어요.

| 데이터 유형 | 용도 | 사용자와 연결 | 추적 |
|---|---|---|---|
| 기기 ID (IDFA, Firebase 앱 설치 ID) | 제3자 광고, 분석 | 아니요 | 예 |
| 제품 상호작용 (광고 조회·클릭) | 제3자 광고, 분석 | 아니요 | 예 |
| 광고 데이터 | 제3자 광고 | 아니요 | 예 |
| 대략적 위치 (IP 기반) | 제3자 광고 | 아니요 | 예 |
| 충돌 데이터 (Crashlytics) | 앱 기능, 분석 | 아니요 | 아니요 |
| 기타 진단 데이터 (Crashlytics) | 앱 기능, 분석 | 아니요 | 아니요 |
| 기타 사용 데이터 (Analytics: 화면·세션) | 분석 | 아니요 | 아니요 |

## 설명

연봉만 입력하면 2026년 귀속 연말정산에서 어디에 얼마를 써야 세금을 돌려받는지 알려드려요.

- 신용카드·체크카드: 공제가 시작되는 금액과 최대 혜택까지 남은 금액
- 연금저축·IRP, 의료비, 기부금, 월세: 항목별로 더 쓰면 돌려받는 금액
- 월별 카드 계획: 남은 달마다 신용카드·체크카드를 얼마씩 쓰면 되는지
- 부양가족: 부모님 공제를 누가 받으면 더 유리한지 비교
- 맞벌이 부부: 카드·의료비·자녀 공제를 누가 받으면 세금이 가장 적은지 추천
- 1~2월 연말정산 기간: 예상 환급액과 제출 체크리스트

입력한 정보는 기기에만 저장되고 서버로 보내지 않아요. 앱은 광고로 무료 운영돼요.

이 앱은 참고용 계산기이며 세무 자문이 아니에요. 정확한 세액은 회사 연말정산 결과나 국세청(126)에서 확인하세요.

## 키워드

연말정산,소득공제,세액공제,환급,카드공제,연금저축,IRP,월세공제,절세

## 버전

- 버전 1.0.0 (`MARKETING_VERSION`), 빌드 1 (`CURRENT_PROJECT_VERSION`), `Project.swift`에서 관리
- 빌드 번호는 배포할 때 TestFlight의 마지막 번호 + 1로 자동 지정돼요.

## 배포 (GitHub Actions + fastlane)

Actions → **DEPLOY IOS** → Run workflow. `심사제출`을 끄면 TestFlight에만 올리고, 켜면 App Store 심사까지 제출해요. 심사제출 때는 `fastlane/metadata/`(이름·부제·설명·키워드·URL·카테고리)와 `docs/app-store-screenshots/iphone-6.9/*.png`도 함께 올리고, 콘텐츠 권한은 "제3자 콘텐츠 없음"으로 답해요. 설명·키워드를 바꾸면 이 문서와 `fastlane/metadata/ko/`를 같이 고쳐요.

심사 메모(`fastlane/metadata/review_information/notes.txt`)와 저작권(`fastlane/metadata/copyright.txt`)도 같이 올라가요.

App Store Connect에서 직접 해야 하는 것: 연령 등급 설문(광고 포함 "예"), 앱 심사 연락처, 가격(무료), 앱 개인정보 답변 **게시**, 앱 미리보기 영상(`app-preview.mp4`) 업로드.

필요한 GitHub Secrets:

| 이름 | 내용 |
|---|---|
| `APPLE_TEAM_ID` | 개발자 팀 ID |
| `IOS_API_KEY` | App Store Connect API 키 JSON(`key_id`, `issuer_id`, `key`)을 base64로 인코딩한 값 |
| `IOS_CERT_P12_DATA` | Apple Distribution 인증서 `.p12`의 base64 |
| `IOS_CERT_P12_PWD` | `.p12` 비밀번호 |
| `IOS_KEYCHAIN` | CI에서 만들 임시 키체인 이름 (아무 값) |
| `IOS_KEYCHAIN_PWD` | 임시 키체인 비밀번호 (아무 값) |
| `IOS_PROFILE_DATA` | `com.2sem.taxgongjehelper`용 App Store 프로비저닝 프로파일의 base64 |

base64 만들기: `base64 -i 파일 | pbcopy`. 프로파일 이름은 프로파일 파일에서 자동으로 읽어요.

## 앱 아이콘

`Resources/App/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (1024×1024, 알파 없음). `swift scripts/make-app-icon.swift <경로>`로 다시 만들 수 있어요.

## 스크린샷

`docs/app-store-screenshots/iphone-6.9/` (1320×2868, iPhone 18 Pro Max 시뮬레이터, 알파 없음). 6.9형만 올리면 다른 iPhone 크기는 App Store가 자동으로 줄여서 써요. 화면 위 헤드라인은 `scripts/app-store/make-screenshots.sh`로 넣어요.

| 파일 | 헤드라인 | 작은 글씨 |
|---|---|---|
| `1-planner.png` | 얼마 더 쓰면 얼마 돌려받을까? | 연봉만 넣으면 바로 계산 |
| `2-card.png` | 카드는 얼마부터 혜택이 시작될까? | 신용·체크카드 문턱 그래프 |
| `3-ranking.png` | 어디에 써야 가장 이득일까? | 돌려받는 비율이 높은 순 |
| `4-couple-split.png` | 맞벌이 부부라면 나눠 받아 아끼세요 | 카드·의료비·자녀 공제 추천 |
| `5-parents.png` | 부모님 공제, 누가 받아야 이득? | 형제·배우자와 비교 |
| `6-refund.png` | 올해 환급액 미리 확인하세요 | 내 정보는 내 폰에만 저장 |

예시 프로필(`scripts/app-store/demo-profile.swift`): 연봉 5,500만원, 기혼(배우자 연봉 3,800만원), 2019년생 자녀 1명, 부모님(만 68세) 1명, 카드 1,830만원, 연금저축 300만원. 광고 없이 찍으려면 Debug 빌드를 `-disableAds` 인자로 실행해요.

## 크리에이티브 에셋 (제품 페이지 헤더·검색 결과)

`docs/app-store-screenshots/creative/`. App Store Connect → 앱 정보 → 크리에이티브 에셋에 올려요. 규격은 [Creative assets specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications/).

| 파일 | 자리 | 크기 | 안전 영역 (x, y) |
|---|---|---|---|
| `header.mp4` / `header.png` | 제품 페이지 헤더 (21:9) | 3840×1646 | 1646×661 (1097, 493) |
| `search.mp4` / `search.png` | 검색 결과 (3:2) | 3840×2560 | 2168×1030 (836, 765) |
| `universal.png` | 헤더+검색 공용 (16:9) | 5244×2950 | 1402×962 (1921, 660) |

- 영상: 8초 무한 반복, 30fps, H.264 .mp4, 오디오 없음. 마지막 프레임이 첫 프레임으로 이어져요.
- 콘셉트: 연봉 → 지출 → 환급. 안전 영역의 카드 3장이 차례로 켜져요 (연봉 5,500만원 → 지출 +1,770만원, 혜택 시작선 넘김 → 환급 +577,500원, ₩ 동전). 배경에는 카드·영수증·₩ 동전·12월 달력이 떠올라요. 아이콘·이름(제품 페이지에 이미 나옴)과 기기 목업·앱 화면은 넣지 않아요.
- 다시 만들기: `scripts/app-store/creative-motion.swift`

```sh
xcrun swiftc -O -o /tmp/motion scripts/app-store/creative-motion.swift
/tmp/motion 3840 1646 1097 493 1646 661 --still 0.75 header.png
/tmp/motion 3840 1646 1097 493 1646 661 --video 8 30 | ffmpeg -f rawvideo -pix_fmt bgra -s 3840x1646 -r 30 -i - \
  -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart header.mp4
```

## 앱 미리보기

`docs/app-store-screenshots/iphone-6.9/app-preview.mp4` (886×1920, 30fps, H.264, 28초, 무음 AAC 트랙). 얼마 쓸까 → 신용·체크카드 그래프 → 내 환급액 → 계산 내역 순서예요. App Store Connect의 6.9형 iPhone 미리보기 칸에 올려요.
