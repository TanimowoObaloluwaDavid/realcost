# RealCost

**Price is the number. Cost is your time.**

RealCost converts any price tag into hours of your working life — then shows what that money could have become if you simply kept it.

**[Try it live →](https://tanimowoobaloluwadavid.github.io/realcost/)**

<img src="docs/desktop.png" alt="RealCost on desktop: a price converted into hours of work, with a work-week bar, a verdict, and a compound-growth projection" width="100%">

## Why

A ₦45,000 phone does not cost ₦45,000. It costs whatever you had to do to earn ₦45,000 — and everything that money could have grown into instead. RealCost makes that trade visible, in seconds, without a spreadsheet.

## What it does

- **Your real hourly rate** — from take-home pay and the hours you actually work, not a gross annual figure.
- **Any price, in hours** — a giant, animated answer plus workdays, share of monthly pay, and share of one work week.
- **A verdict, not a lecture** — from “pocket change” to “sleep on it, then sleep again”.
- **The alternative** — compound growth of that same amount over 10, 20 or 30 years at a return you choose, drawn as a live area chart.
- **Saved verdicts** — a short history of the prices you judged, kept on your device.
- **Nine currencies** — ₦, $, €, £, GH₵, KSh, R, ₹, C$.
- **Light and responsive** — one codebase, desktop and phone layouts, dark by design.

<img src="docs/mobile.png" alt="RealCost on mobile" width="300">

## The maths

```
monthlyHours = hoursPerWeek × 52 ÷ 12
hourlyRate   = monthlyTakeHome ÷ monthlyHours
costInHours  = price ÷ hourlyRate
futureValue  = price × (1 + annualReturn)^years
```

No rounding tricks, no hidden fees, no “engagement”. The tests pin all of it down.

## Run it

```bash
flutter pub get
flutter run -d chrome      # or: flutter run
```

Web build:

```bash
flutter build web --release --base-href /realcost/
```

## Test it

```bash
flutter analyze
flutter test
```

38 tests cover the cost maths, formatting, verdict thresholds, persistence, and the rendered UI at desktop and phone widths.

## Privacy

There is no backend. Your income, your price, and your history live in this browser’s local storage. Clearing site data clears the app.

## Stack

Flutter 3.47 · Dart 3.13 · `shared_preferences` · hand-drawn charts and tokens (no UI kit)

## Licence

[MIT](LICENSE) © Tanimowo Obaloluwa David
