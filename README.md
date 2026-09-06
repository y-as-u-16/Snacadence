# Snacadence

> Never lose your progress. A snack tracker that measures your pace — not your streak.

An iOS app for keeping snacking to a pace you chose — "up to 3 times a week" —
instead of quitting outright. Eat one snack and nothing resets. Nothing you
built up disappears.

**日本語版は [README.ja.md](README.ja.md) をご覧ください。**

[![CI](https://github.com/y-as-u-16/Snacadence/actions/workflows/ci.yml/badge.svg)](https://github.com/y-as-u-16/Snacadence/actions/workflows/ci.yml)
[![Guards](https://github.com/y-as-u-16/Snacadence/actions/workflows/architecture.yml/badge.svg)](https://github.com/y-as-u-16/Snacadence/actions/workflows/architecture.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## Status

**Early development.** The design is complete and documented; implementation is
just beginning. The app does not do anything useful yet.

| Area | State |
|---|---|
| Product & architecture design | Documented ([docs/](docs/)) |
| CI (build, test, architecture rules) | Working |
| Domain / Data / Feature layers | Not yet implemented |

---

## Concept

Every "quit sugar" app counts *up*: how many days since you last gave in. Eat
one cookie and the counter drops to zero — and most people close the app that
same day.

Snacadence measures a **rate** instead.

```
pace rate = weeks you met your goal / weeks you have confirmed
```

Set your goal to three snacks a week. Have four in one week, and that is one
missed week out of ten — not a reset. **The crystal you have been growing never
shrinks.**

---

## Design principles

| # | Principle | In practice |
|---|---|---|
| 1 | **Never go backwards** | The growth stage never decreases, even on a missed week |
| 2 | **One tap to log** | A single button on Home. No ads, no confirmation dialog in the way |
| 3 | **No guilt** | No red "failure" states, no "you've slacked for 3 days" notifications |
| 4 | **Fully local** | No cloud sync. Your data never leaves the device |
| 5 | **Not logging is not success** | Each week must be explicitly confirmed before it counts |

---

## Why a rate, and why a crystal

Competing apps in English mostly punish you for a miss — Sugarless describes a
garden that *"withers when you don't"* meet your goals. Streak-based trackers
have a second problem: the number quietly becomes a lie. From a review of Days
Since (19,047 ratings):

> my stats say my longest streak was 273 days, when my actual longest streak is
> my current, 96 days.

A rate cannot drift like that. And the reward — a crystal that gains a branch
each week you hit your pace — is drawn with SwiftUI `Canvas`, seeded so no two
crystals grow into the same shape.

---

## Architecture

```
Snacadence/
  App/         Startup, DI (composition root), routing
  Domain/      Entities, value objects, repository protocols, errors
  Data/        SwiftData models, mappers, repository implementations
  Features/    Per-screen presentation (View + ViewModel) and use cases
```

Dependencies flow **Features → Domain ← Data**. Domain knows nothing about the
other layers, imports no frameworks, and holds no `@Model` types.

**Rules that nothing checks decay.** Every rule in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) is numbered and enforced by
`scripts/check-architecture.sh`, which runs in CI on every pull request.

---

## Documentation

| File | Contents |
|---|---|
| [docs/APP_DESIGN.md](docs/APP_DESIGN.md) | What the app is for, and what it deliberately will not do |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Layers and dependency rules, numbered and CI-enforced |
| [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) | Build, test, CI, and branch workflow |

---

## Building

```bash
xcodebuild build \
  -project Snacadence.xcodeproj \
  -scheme Snacadence \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Requires Xcode 26 or later and an iOS 26.5 simulator. See
[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) for details.

---

## Tech stack

- SwiftUI, SwiftData, Swift Testing
- iOS 26.5+, iPhone only
- No third-party dependencies in the app target

---

## License

MIT. See [LICENSE](LICENSE).
