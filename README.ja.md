# Snacadence

> 1回食べても、終わらない。

お菓子を「やめる」のではなく、「週3回まで」のように**自分で決めたペースで付き合う**
ための iOS アプリです。1回食べても連続記録がゼロに戻りません。積み上げたものは消えません。

**English version: [README.md](README.md)**

[![CI](https://github.com/y-as-u-16/Snacadence/actions/workflows/ci.yml/badge.svg)](https://github.com/y-as-u-16/Snacadence/actions/workflows/ci.yml)
[![Guards](https://github.com/y-as-u-16/Snacadence/actions/workflows/architecture.yml/badge.svg)](https://github.com/y-as-u-16/Snacadence/actions/workflows/architecture.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 開発状況

**初期段階です。** 設計は完了して文書化されていますが、実装はこれからです。
現時点でアプリとして動作する機能はありません。

| 領域 | 状態 |
|---|---|
| プロダクト設計・アーキテクチャ設計 | 文書化済み（[docs/](docs/)） |
| CI（ビルド・テスト・規約検査） | 稼働中 |
| Domain / Data / Feature 各層 | 未実装 |

---

## コンセプト

「お菓子をやめる」アプリはどれも**カウントアップ型**です。何日我慢したかを数え、
1回食べるとゼロに戻ります。そしてゼロに戻った日に、多くの人はアプリを閉じます。

Snacadence は**率**で測ります。

```
ペース率 = 達成した週数 / 確定した週数
```

週3回までと決めて、ある週に4回食べたとします。それは「10週のうち1週の未達」であって、
リセットではありません。**育ててきた結晶は縮みません。**

---

## 設計の原則

| # | 原則 | 具体 |
|---|---|---|
| 1 | **後退させない** | 未達の週があっても、結晶の成長段階は減らない |
| 2 | **記録は1タップ** | ホームのボタン1つ。広告も確認ダイアログも挟まない |
| 3 | **罪悪感を与えない** | 赤い「失敗」表示も「3日サボっています」通知もしない |
| 4 | **完全ローカル** | クラウド同期なし。データは端末から出ない |
| 5 | **記録しないことを達成と見なさない** | 週の終わりに明示的な確定が要る |

---

## なぜ「率」で、なぜ「結晶」か

英語圏の競合の多くは未達を罰します。Sugarless は目標を守らないと
"withers when you don't"（枯れる）庭を掲げています。

連続記録型にはもう一つ問題があります。**数字が静かに嘘になる**ことです。
Days Since（19,047件）のレビューより:

> my stats say my longest streak was 273 days, when my actual longest streak is
> my current, 96 days.
> （最長記録は273日と表示されているが、実際の最長は現在の96日だ）

率で測れば、この種のずれは構造的に起きません。

報酬となる結晶は、ペースを守った週ごとに枝が1本増えます。SwiftUI の `Canvas` で
描いており、シードによって**2つとして同じ形にはなりません**。

---

## アーキテクチャ

```
Snacadence/
  App/         起動、DI（Composition Root）、ルーティング
  Domain/      Entity / ValueObject / Repository の protocol / Error
  Data/        SwiftData の Model・Mapper・Repository 実装
  Features/    画面ごとの Presentation（View + ViewModel）と UseCase
```

依存の向きは **Features → Domain ← Data**。Domain は他の層を知らず、
フレームワークを import せず、`@Model` を持ちません。

**検証されない規約は必ず腐ります。** [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
のルールはすべて条番号付きで、`scripts/check-architecture.sh` が CI で毎回検査します。

---

## ドキュメント

| ファイル | 内容 |
|---|---|
| [docs/APP_DESIGN.md](docs/APP_DESIGN.md) | 何のためのアプリか。**あえて作らないもの** |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | レイヤーと依存方向のルール（条番号付き・CI で強制） |
| [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) | ビルド、テスト、CI、ブランチ運用 |

---

## ビルド

```bash
xcodebuild build \
  -project Snacadence.xcodeproj \
  -scheme Snacadence \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Xcode 26 以降と iOS 26.5 の Simulator が必要です。
詳細は [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) を参照してください。

---

## 技術構成

- SwiftUI / SwiftData / Swift Testing
- iOS 26.5 以上、iPhone 専用
- アプリターゲットに第三者ライブラリを含みません

---

## ライセンス

MIT。[LICENSE](LICENSE) を参照してください。
