import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

/// TTS pronunciation + sound effects + background music.
/// Every call is guarded: if TTS/audio fails on a device the app keeps
/// working and [ttsStatus] shows what happened instead of crashing.
class AudioService {
  /// Widget tests set this so no platform audio/TTS channel is touched.
  static bool testMode = false;
  final RxString ttsStatus = 'Voice ready'.obs;
  FlutterTts? _tts;
  AudioPlayer? _sfx;
  AudioPlayer? _music;
  bool soundOn = true;
  bool musicOn = true;
  bool voiceOn = true;
  double voiceRate = 0.45;
  bool _musicStarted = false;
  bool _sfxBroken = false; // একবার fail হলে আর চেষ্টা নয় (web error spam বন্ধ)
  bool _musicBroken = false;

  FlutterTts get tts => _tts ??= FlutterTts();
  AudioPlayer get sfx => _sfx ??= AudioPlayer();
  AudioPlayer get music => _music ??= AudioPlayer();

  Future<void> speak(String text, {String locale = 'en-US'}) async {
    final bangla = locale.startsWith('bn');
    final arabic = locale.startsWith('ar');
    if (testMode) {
      ttsStatus.value = 'Speaking: $text';
      return;
    }
    if (!voiceOn) {
      ttsStatus.value = bangla
          ? 'Settings-এ voice বন্ধ আছে'
          : 'Voice is off in Settings';
      return;
    }
    try {
      var langResult = await tts.setLanguage(locale);
      if (langResult != 1 && locale == 'bn-BD') {
        // অনেক ফোনে bn-BD নেই, bn-IN থাকে — সেটা চেষ্টা করো।
        langResult = await tts.setLanguage('bn-IN');
      }
      if (langResult != 1 && arabic) {
        langResult = await tts.setLanguage('ar');
      }
      await tts.setSpeechRate(voiceRate);
      await tts.setPitch(1.1);
      final result = await tts.speak(text);
      if (langResult != 1) {
        ttsStatus.value = arabic
            ? 'এই ফোনে আরবি voice পাওয়া যায়নি'
            : bangla
            ? 'এই ফোনে বাংলা voice পাওয়া যায়নি'
            : 'Voice not available on this device';
      } else {
        ttsStatus.value = result == 1
            ? 'Speaking: $text'
            : 'Voice started: $text';
      }
    } catch (e) {
      ttsStatus.value = arabic
          ? 'এই ফোনে আরবি voice পাওয়া যায়নি'
          : bangla
          ? 'এই ফোনে বাংলা voice পাওয়া যায়নি'
          : 'Voice not available on this device';
    }
  }

  Future<void> playSfx(String name) async {
    if (testMode || !soundOn || _sfxBroken) return;
    try {
      await sfx.stop();
      await sfx.play(AssetSource('audio/$name.wav', mimeType: 'audio/wav'));
    } catch (_) {
      // Sound is decoration; never break learning flow or spam errors.
      _sfxBroken = true;
    }
  }

  void click() => playSfx('click').catchError((_) {});
  void correct() => playSfx('correct').catchError((_) {});
  void wrong() => playSfx('wrong').catchError((_) {});
  void star() => playSfx('star').catchError((_) {});

  Future<void> startMusic() async {
    if (testMode || !musicOn || _musicStarted || _musicBroken) return;
    try {
      await music.setReleaseMode(ReleaseMode.loop);
      await music.setVolume(0.35);
      await music.play(AssetSource('audio/music.wav', mimeType: 'audio/wav'));
      _musicStarted = true;
    } catch (_) {
      _musicBroken = true;
    }
  }

  Future<void> stopMusic() async {
    _musicStarted = false;
    try {
      await music.stop();
    } catch (_) {}
  }

  Future<void> applyMusicSetting() async {
    if (musicOn) {
      await startMusic();
    } else {
      await stopMusic();
    }
  }
}
