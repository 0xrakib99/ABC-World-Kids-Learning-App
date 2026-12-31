# ABC World 🌈

**Learn, Play & Grow!** — English ABC + বাংলা বর্ণমালা learning app for children aged 3–6.
Android · Flutter · Dart · GetX · Hive · fully offline.

## Features
- Splash + onboarding (shown once)
- Home dashboard with English ABC / বাংলা বর্ণমালা language choice, progress and star counter
- A–Z alphabet grid and ৫০ বাংলা বর্ণ (স্বরবর্ণ+ব্যঞ্জনবর্ণ) grid with pictures,
  letter/word voice pronunciation (English + bn-BD TTS)
- Letter details with repeat voice, next/previous, star rewards
- Letter tracing (uppercase/lowercase, finger drawing, clear, stars)
- 5 learning games: Find the Letter, Match the Picture, Guess the Word,
  Missing Letter, Alphabet Puzzle
- 10-question quiz with score, result and stars
- Rewards: stars, achievement badges, progress, completed activities
- Settings: sound, music, voice + speed, animations, about, privacy policy
- Child safe: no personal data, no chat, no ads, no external links

## Fresh clone setup
Icon PNGs and sound WAVs are binaries and do not travel in the snapshot push.
Generate them first (no Python needed):

```bash
dart run tool/generate_assets.dart
flutter pub get
flutter run
```

Version 1.0.0+2 · package `com.rakib.abc_world`
