# ClassStats

An iOS SwiftUI app that turns Apple Watch workouts into Strava-style transparent PNG stat overlays for fitness classes and solo strength training.

## Supported Studios & Modes
- **[solidcore]** — class format, daily muscle focus builder (Lower + Upper + optional Core & Obliques), avg HR, calories, class time
- **Life Time** — class format, avg HR, calories, class time
- **Barry's** — class format (`Run x Lift`, `LIFT`), weekly muscle focus split, avg HR, calories, class time
- **Handle Bar** — class format (`CYCLE`, `SCULPT`, `PILATES FUSION`, `STRENGTH`, `FLOW`), avg HR, calories, class time
- **YogaSix** — class format (`Y6 101`, `Restore`, `Slow Flow`, `Hot`, `Power`, `Sculpt & Flow`, `Mix`), avg HR, calories, class time
- **Strength** — workout split, avg HR, max HR (on by default), calories, time, plus optional gym name, sets, top lift, and PR

## Features
- **HealthKit Integration** — pulls Apple Watch workouts, average heart rate, max heart rate, active calories, and timing directly from Apple Health (with sample workouts and manual entry for Simulator testing)
- **Transparent PNG Export** — renders at `@3x` with alpha transparency and saves raw PNG data to Photos (`PHAssetCreationRequest`), copies directly to the clipboard for pasting onto Stories, or shares as a `.png` file
- **Customizable Styling** — 3 layouts (`Bar`, `Stacked`, `Compact`), 5 fonts (`Mono`, `Clean`, `Rounded`, `Condensed`, `Serif`), text colors (`White`, `Black`, `Accent`), optional drop shadow, optional date, optional max HR, and per-studio custom PNG logo upload
- **Preview Backdrops** — `Clear`, `Dark`, `Light`, and `Photo` preview modes (preview only; exported PNGs are always transparent)

## Requirements
- Xcode 16+ (built with Xcode 26.2 / iOS 26.2 SDK)
- iOS 17.0+
- Apple Health / HealthKit enabled for real Apple Watch workouts

## Running on Your iPhone
1. Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` and fill in your own `DEVELOPMENT_TEAM` and `PRODUCT_BUNDLE_IDENTIFIER` (this file is gitignored).
2. Open `ClassOverlay.xcodeproj` in Xcode.
3. Verify your Team appears under the `ClassOverlay` target → **Signing & Capabilities** (with **Automatically manage signing** checked).
4. Select your connected iPhone (with Developer Mode enabled) and press **Run** (`⌘R`).
