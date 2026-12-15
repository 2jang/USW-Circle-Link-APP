#!/usr/bin/env bash
# 포트폴리오 데모(https://donggurami.2jang.dev)용 웹 빌드. Cloudflare Pages 의 빌드 명령으로 쓴다.
#
#   빌드 명령: bash tools/build-demo-web.sh
#   빌드 출력 디렉터리: build/web
#
# 원래 배포(donggurami.net, .github/workflows/deploy-web.yaml)와 다른 점
#   - 서버 주소를 개인 홈서버(donggurami-api.2jang.dev)로 바꾼다(API_HOST).
#   - 로그인 화면에 데모 계정을 미리 넣고 안내 문구를 보인다(DEMO_ACCOUNT, DEMO_PASSWORD).
#   - 오류 수집(Sentry)과 사용 통계(Firebase Analytics)를 끈다. 데모 방문 기록을 원래 서비스로 보내지 않는다.
# 아래 값은 Pages 의 환경 변수로 바꿀 수 있다.
set -euo pipefail
cd "$(dirname "$0")/.."

FLUTTER_VERSION="${FLUTTER_VERSION:-3.35.7}"   # 원래 배포(2025-11)와 같은 시기의 stable
API_HOST="${API_HOST:-donggurami-api.2jang.dev}"
DEMO_ACCOUNT="${DEMO_ACCOUNT:-user0241}"
DEMO_PASSWORD="${DEMO_PASSWORD:-demo1234!}"
EVENT_ENABLED="${EVENT_ENABLED:-true}"
DEMO_EVENT_CODE="${DEMO_EVENT_CODE:-1030}"

if ! command -v flutter >/dev/null 2>&1; then
  FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter-$FLUTTER_VERSION}"
  if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
    git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_HOME"
  fi
  export PATH="$FLUTTER_HOME/bin:$PATH"
fi

flutter config --no-analytics >/dev/null
flutter --version
flutter pub get
flutter build web --release \
  --dart-define=API_HOST="$API_HOST" \
  --dart-define=DEMO_ACCOUNT="$DEMO_ACCOUNT" \
  --dart-define=DEMO_PASSWORD="$DEMO_PASSWORD" \
  --dart-define=EVENT_ENABLED="$EVENT_ENABLED" \
  --dart-define=DEMO_EVENT_CODE="$DEMO_EVENT_CODE" \
  --dart-define=SENTRY_ENABLED=false \
  --dart-define=ANALYTICS_ENABLED=false

# 원래 배포용 도메인 파일은 넣지 않는다(있으면 지운다).
rm -f build/web/CNAME
echo "빌드 완료: build/web ($(du -sh build/web | cut -f1))"
