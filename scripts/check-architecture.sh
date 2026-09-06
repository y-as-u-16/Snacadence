#!/usr/bin/env bash
#
# Enforces the dependency rules in docs/ARCHITECTURE.md.
# docs/ARCHITECTURE.md の依存方向ルールを機械的に検証する。
#
# A written rule that nothing checks is a rule that decays. This script is the
# executable half of the architecture document.
# 検証されない規約は必ず腐る。本スクリプトは設計書の実行可能な半身である。
#
# Usage: ./scripts/check-architecture.sh

set -uo pipefail

violations=0

fail() {
  echo "::error file=$1,line=$2::$3"
  violations=$((violations + 1))
}

# --- Rule 1: Domain must not import frameworks -----------------------------
# Domain はフレームワークに依存してはならない（ARCHITECTURE.md 第1条）
FORBIDDEN_IN_DOMAIN='^import (SwiftUI|SwiftData|UIKit|PhotosUI|StoreKit|Combine|GoogleMobileAds)$'

if [ -d Snacadence/Domain ]; then
  while IFS=: read -r file line _; do
    [ -z "$file" ] && continue
    fail "$file" "$line" "Domain must not import UI/persistence frameworks (ARCHITECTURE.md #1) / Domain 層はフレームワークを import できません"
  done < <(grep -rnE "$FORBIDDEN_IN_DOMAIN" Snacadence/Domain --include='*.swift' 2>/dev/null)
fi

# --- Rule 2: Domain entities must not be SwiftData models ------------------
# Domain Entity に @Model を付けてはならない（ARCHITECTURE.md 第2条）
if [ -d Snacadence/Domain ]; then
  while IFS=: read -r file line _; do
    [ -z "$file" ] && continue
    fail "$file" "$line" "Domain entities must not be @Model (ARCHITECTURE.md #2) / Domain Entity に @Model は使えません"
  done < <(grep -rn '@Model' Snacadence/Domain --include='*.swift' 2>/dev/null)
fi

# --- Rule 3: Views must not query SwiftData directly -----------------------
# View から SwiftData を直接触らない（ARCHITECTURE.md 第3条）
if [ -d Snacadence/Features ]; then
  while IFS=: read -r file line _; do
    [ -z "$file" ] && continue
    fail "$file" "$line" "Features must not use @Query/ModelContext directly (ARCHITECTURE.md #3) / Feature 層で SwiftData を直接操作しないでください"
  done < <(grep -rnE '@Query|ModelContext|FetchDescriptor' Snacadence/Features --include='*.swift' 2>/dev/null)
fi

# --- Rule 4: No screen-scoped repositories ---------------------------------
# 画面単位の Repository は禁止（ARCHITECTURE.md 第4条）
SCREEN_REPOS='(Home|Log|Pace|Collection|History|Settings|Onboarding|Confirm)Repository'

while IFS=: read -r file line _; do
  [ -z "$file" ] && continue
  fail "$file" "$line" "Repositories are per aggregate, not per screen (ARCHITECTURE.md #4) / Repository は画面単位ではなく集約単位です"
done < <(grep -rnE "protocol +$SCREEN_REPOS" Snacadence --include='*.swift' 2>/dev/null)

# --- Rule 5: Data and Domain must not depend on Features -------------------
# Data・Domain は Features に依存してはならない（ARCHITECTURE.md 第5条）
#
# Single-target builds need no import, so the compiler stays silent about this
# direction. Checking import lines alone misses it entirely.
# 単一ターゲットでは import が要らないため、コンパイラはこの逆流に沈黙する。
# import 文だけを見る検査では検出できない。
if [ -d Snacadence/Features ]; then
  FEATURE_TYPES=$(grep -rhoE '^(struct|enum|final class|protocol) +[A-Za-z_][A-Za-z0-9_]*' \
    Snacadence/Features --include='*.swift' 2>/dev/null | awk '{print $NF}' | sort -u | paste -sd'|' -)

  if [ -n "$FEATURE_TYPES" ]; then
    for layer in Data Domain; do
      [ -d "Snacadence/$layer" ] || continue
      while IFS=: read -r file line _; do
        [ -z "$file" ] && continue
        fail "$file" "$line" "$layer must not reference types defined in Features (ARCHITECTURE.md #5) / $layer 層は Features 層の型を参照できません"
      done < <(grep -rnE "\b($FEATURE_TYPES)\b" "Snacadence/$layer" --include='*.swift' 2>/dev/null)
    done
  fi
fi

# --- Rule 12: SwiftData store must live in Application Support -------------
# SwiftData の保存先は Application Support（ARCHITECTURE.md 第12条）
#
# Caches and tmp are purged by the OS without warning. A knitting-calculator
# app rated 2.75 lost user data exactly this way; all nine 1-2 star reviews
# were data loss.
# Caches / tmp は OS が予告なく削除する。★2.75 のニット電卓はこれでデータを失い、
# ★1〜2 の9件すべてがデータ消失だった。
if [ -d Snacadence/Data ]; then
  while IFS=: read -r file line _; do
    [ -z "$file" ] && continue
    fail "$file" "$line" "SwiftData store must not live in Caches/tmp (ARCHITECTURE.md #12) / 保存先を Caches / tmp にしないでください。OS が削除します"
  done < <(grep -rnE '\.(cachesDirectory|itemReplacementDirectory)|NSTemporaryDirectory' Snacadence/Data --include='*.swift' 2>/dev/null)
fi

# --- Rule 20: Confirmed weeks must not be mutated outside Domain -----------
# 確定済みの週は Domain の外から書き換えない（ARCHITECTURE.md 第20条）
#
# Editing a confirmed week destroys the meaning of the growth stage, which is
# the app's core reward. Guard the shape: only Domain may assign confirmedAt.
# 確定済みの週を書き換えると、育成という報酬そのものが無意味になる。
# confirmedAt への代入は Domain 層だけに許す。
for layer in Features Data; do
  [ -d "Snacadence/$layer" ] || continue
  while IFS=: read -r file line _; do
    [ -z "$file" ] && continue
    fail "$file" "$line" "confirmedAt may only be assigned in Domain (ARCHITECTURE.md #20) / 週の確定は Domain 層でのみ行います"
  done < <(grep -rnE '\.confirmedAt *=' "Snacadence/$layer" --include='*.swift' 2>/dev/null)
done

# --- Result ----------------------------------------------------------------
if [ "$violations" -gt 0 ]; then
  echo ""
  echo "Architecture check failed: $violations violation(s)."
  echo "アーキテクチャ検査に失敗しました: 違反 $violations 件"
  echo "See docs/ARCHITECTURE.md / 詳細は docs/ARCHITECTURE.md を参照してください"
  exit 1
fi

echo "Architecture check passed. / アーキテクチャ検査に合格しました。"
