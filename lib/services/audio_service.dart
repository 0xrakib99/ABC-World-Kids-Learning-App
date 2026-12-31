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

  FlutterTts get tts => _tts ??= FlutterTts();
  AudioPlayer get sfx => _sfx ??= AudioPlayer();
  AudioPlayer get music => _music ??= AudioPlayer();

  Future<void> speak(String text) async {
    if (testMode) {
      ttsStatus.value = 'Speaking: $text';
      return;
    }
    if (!voiceOn) {
      ttsStatus.value = 'Voice is off in Settings';
      return;
    }
    try {
      await tts.setLanguage('en-US');
      await tts.setSpeechRate(voiceRate);
      await tts.setPitch(1.1);
      final result = await tts.speak(text);
      ttsStatus.value = result == 1
          ? 'Speaking: $text'
          : 'Voice started: $text';
    } catch (e) {
      ttsStatus.value = 'Voice not available on this device';
    }
  }

  Future<void> playSfx(String name) async {
    if (testMode || !soundOn) return;
    try {
      await sfx.stop();
      await sfx.play(AssetSource('audio/$name.wav'));
    } catch (_) {
      // Sound is decoration; never break learning flow.
    }
  }

  void click() => playSfx('click');
  void correct() => playSfx('correct');
  void wrong() => playSfx('wrong');
  void star() => playSfx('star');

  Future<void> startMusic() async {
    if (testMode || !musicOn || _musicStarted) return;
    try {
      await music.setReleaseMode(ReleaseMode.loop);
      await music.setVolume(0.35);
      await music.play(AssetSource('audio/music.wav'));
      _musicStarted = true;
    } catch (_) {}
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
