# ABC World 🌈

**Learn, Play & Grow!** — English ABC + বাংলা বর্ণমালা + আরবি হরফ learning app for children aged 3–6.
Android / Web • Flutter • Dart • GetX • Hive • fully offline.

## Features
- Opens straight to Home (splash/onboarding off for now)
- Home language choice: অ আ বাংলা (default) / ABC English / ا ب العربية
- A–Z, বাংলা ৫০ বর্ণ and আরবি ২৮ হরফ grids with pictures,
  letter/word voice pronunciation (English + bn-BD + ar TTS);
  Arabic letters show name (আলিফ, বা…) and Bangla meaning
- Letter details with repeat voice, next/previous, star rewards
- Letter tracing (finger drawing, clear, stars)
- 5 learning games: Find the Letter, Match the Picture, Guess the Word,
  Missing Letter, Alphabet Puzzle — in all 3 languages
- 10-question quiz, rewards/badges, separate progress per language, shared stars
- Settings: sound, music, voice + speed, animations, about, privacy policy
- Bundled subset Noto Sans Bengali + Noto Naskh Arabic fonts (web-safe)
- Child safe: no personal data, no chat, no ads, no external links

## Fresh clone setup
Icon PNGs, sound WAVs and font TTFs are binaries and do not travel in the
snapshot push. Generate them first (no Python needed, works offline —
fonts are embedded in `tool/font_data.dart`):

```bash
dart run tool/generate_assets.dart
flutter pub get
flutter run          # Android
flutter run -d edge  # Web (Edge/Chrome)
```

Version 1.0.0+4 • package `com.rakib.abc_world`
