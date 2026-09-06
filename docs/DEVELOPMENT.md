# 開発の手引き

## 必要なもの

- Xcode 26 以降
- iOS 26.5 の Simulator

## ビルドと実行

```bash
# ビルド
xcodebuild build \
  -project Snacadence.xcodeproj \
  -scheme Snacadence \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'

# ユニットテスト
xcodebuild test \
  -project Snacadence.xcodeproj \
  -scheme Snacadence \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:SnacadenceTests
```

Xcode で開く場合は `Snacadence.xcodeproj` を開いて ⌘R。

## 検査をローカルで走らせる

CI と同じものが手元で動く。**push する前に流す。**

```bash
./scripts/check-architecture.sh   # 依存方向のルール
./scripts/check-no-secrets.sh     # 機密情報・個人情報
```

## Team ID が書き戻される

**自動署名のまま Xcode でプロジェクトを開くと、`DEVELOPMENT_TEAM` に
実際の Team ID が自動で書き戻される。** パブリックリポジトリなので、これはコミットできない。

```bash
git checkout -- Snacadence.xcodeproj/project.pbxproj
```

人の注意では防げないので、CI（Guards）が毎回検出する。

## 新規 Swift ファイルを作ったら

Xcode が先頭に実名入りのヘッダーコメントを入れる。**`//` ブロックごと消す。**

```swift
//
//  SomeView.swift
//  Snacadence
//
//  Created by <実名> on 2026/09/05.   ← これが公開される
//
```

これも Guards が検出する。

## CI/CD

| Workflow | Runner | トリガー | 内容 |
|---|---|---|---|
| CI | macos-26 | PR + main への push | ビルドとユニットテスト |
| Guards | **ubuntu-latest** | PR + main への push | 依存方向と機密情報の検査 |
| CD | — | — | **未設定**（App Store Connect 登録後に追加する） |

**Guards は Xcode 不要のテキスト検査なので Linux で走らせる。**
macOS ランナーは無料枠を10倍消費する。

ジョブ名（`jobs.<id>.name`）がブランチ保護の必須チェック名になる。ワークフロー名ではない。

- CI → `Build & Test`
- Guards → `Architecture & Secrets`

## ブランチ運用

**新規開発でもバグ修正でも、まず Issue を立ててからブランチを切る。**

```bash
gh issue create --title "..." --body-file issue.md
git switch -c feat/3-pace-rate-domain          # <type>/<issue番号>-<slug>
# 作業してコミット
gh pr create --body "Closes #3"                # --fill だと紐づかない
gh pr checks <PR番号> --watch                  # CI の完了を待つ
gh pr merge <PR番号> --squash --delete-branch --admin
```

### `--admin` が要る理由

main を ruleset で保護しており、レビュー1件必須のルールがあるため
`gh pr merge` は素だと拒否される（CLI がバイパス権限を考慮しないため。GUI なら通る）。

**設定の不具合ではないので、拒否されてもルールを外さない。**
ただし `--admin` は CI の失敗も越えるので、**必ず `gh pr checks` で緑を確認してから使う。**

### Issue は細かく、PR はまとめる

PR 1本 = TestFlight アップロード1回であり、Apple の1日あたりの上限
（`ITMS-90382: Upload limit reached`）に当たる。関連する Issue は1本の PR に束ねる。

### 複数の Issue を閉じるとき

```
Closes #4, closes #5     ← 両方閉じる
Closes #4, #5            ← #4 しか閉じない
```

## git の author

このリポジトリは公開するため、実名・実メールが履歴に残らないよう設定してある。

```bash
git config user.name  'y_as_u_16'
git config user.email '93210151+y-as-u-16@users.noreply.github.com'
```

`git config user.email` で確認できる。

## テスト方針

- **Swift Testing**（`import Testing` / `@Test` / `#expect`）。XCTest は使わない
- テスト名は**日本語**
- AAA（Arrange-Act-Assert）で構造化する
- Fake は `SnacadenceTests/Fakes/` に置き、**Fake 自体のテストも書く**

詳細は [ARCHITECTURE.md](ARCHITECTURE.md) の第40〜43条。

## 実装の順番

1. データモデルと永続化（SwiftData、Application Support）
2. **ペース率と週確定のロジック + テスト**（ここを先に固定する）
3. ホーム画面（残り回数 + 1タップ記録）
4. 週の確定フロー
5. 結晶の描画（Canvas）
6. 記録の一覧・修正
7. ペース設定
8. 図鑑 / 履歴
9. 広告（AdMob）
10. 広告除去の買い切り（StoreKit）

1〜4 で「使える」状態にする。**9〜10 はリリース前に必ず入れる**（後付けは既存ユーザーを裏切る）。
