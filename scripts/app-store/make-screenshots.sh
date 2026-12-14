#!/bin/bash
# Frames raw 6.9" simulator captures (1320×2868) with headlines for App Store Connect.
# Usage: scripts/app-store/make-screenshots.sh <raw-captures-dir>
# Raw captures: launch the Debug build with `-disableAds` after seeding the demo profile:
#   swiftc -parse-as-library -o /tmp/demo-profile Sources/Domain/Entities/TaxProfile.swift scripts/app-store/demo-profile.swift
#   xcrun simctl spawn booted defaults write com.2sem.taxgongjehelper taxProfile.2026 -data $(/tmp/demo-profile | xxd -p | tr -d '\n')
#   xcrun simctl spawn booted defaults write com.2sem.taxgongjehelper hasCompletedOnboarding -bool true
set -euo pipefail
cd "$(dirname "$0")/../.."
RAW=${1:?raw captures dir}
OUT=docs/app-store-screenshots/iphone-6.9
TMP=$(mktemp -d)
xcrun swiftc -O -o "$TMP/frame" scripts/app-store/frame-screenshot.swift

frame() { # raw output title subtitle
    "$TMP/frame" "$RAW/$1" "$TMP/$2" "$3" "$4"
    # App Store Connect rejects screenshots with an alpha channel.
    ffmpeg -loglevel error -y -i "$TMP/$2" -pix_fmt rgb24 "$OUT/$2"
}

mkdir -p "$OUT"
frame 1-planner.png 1-planner.png '얼마 더 쓰면\n얼마 돌려받을까?' '연봉만 넣으면 바로 계산'
frame 2-card.png 2-card.png '카드는 얼마부터\n혜택이 시작될까?' '신용·체크카드 문턱 그래프'
frame 3-list.png 3-ranking.png '어디에 써야\n가장 이득일까?' '돌려받는 비율이 높은 순'
frame 4-couple.png 4-couple-split.png '맞벌이 부부라면\n나눠 받아 아끼세요' '카드·의료비·자녀 공제 추천'
frame 5-compare.png 5-parents.png '부모님 공제,\n누가 받아야 이득?' '형제·배우자와 비교'
frame 2-home.png 6-refund.png '올해 환급액\n미리 확인하세요' '내 정보는 내 폰에만 저장'
rm -rf "$TMP"
