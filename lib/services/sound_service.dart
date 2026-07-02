import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();
  bool _soundEnabled = true;
  bool _musicEnabled = true;

  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyMusicEnabled = 'music_enabled';

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool(_keySoundEnabled) ?? true;
    _musicEnabled = prefs.getBool(_keyMusicEnabled) ?? true;

    // Preload sounds for lower latency
    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.setSource(AssetSource('sounds/click.wav'));

    if (_musicEnabled) {
      playMusic();
    }
  }

  Future<void> playMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      // We assume there's a music file or we use a fallback if not found
      // For now, let's use a placeholder if music.mp3 doesn't exist,
      // but usually apps have one. I'll use 'sounds/background_music.mp3'
      await _musicPlayer.play(AssetSource('sounds/background_music.mp3'), volume: 0.4);
    } catch (e) {
      print('Error playing music: $e');
    }
  }

  Future<void> stopMusic() async {
    await _musicPlayer.stop();
  }

  Future<void> toggleMusic() async {
    _musicEnabled = !_musicEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMusicEnabled, _musicEnabled);
    if (_musicEnabled) {
      playMusic();
    } else {
      stopMusic();
    }
  }

  bool get isMusicEnabled => _musicEnabled;

  Future<void> _playSound(String fileName) async {
    if (!_soundEnabled) return;
    try {
      // Create a new player for overlapping sounds if needed, 
      // but for simplicity and performance we reuse one for now or use mode
      // For short effects, simple play is fine. 
      // Note: AudioPlayers 6.x / 5.x syntax:
      await _player.play(AssetSource('sounds/$fileName'), mode: PlayerMode.lowLatency);
    } catch (e) {
      print('Error playing sound $fileName: $e');
    }
  }

  Future<void> playTileSelect() async => _playSound('select.wav');
  Future<void> playMatch() async => _playSound('match.wav');
  Future<void> playInvalidMove() async => _playSound('invalid.wav');
  Future<void> playButtonClick() async => _playSound('click.wav');
  Future<void> playPowerUp() async => _playSound('powerup.wav');
  Future<void> playCoins() async => _playSound('coin.wav');
  Future<void> playShuffle() async => _playSound('click.wav'); // Reuse click or specific
  Future<void> playUndo() async => _playSound('click.wav');
  Future<void> playHint() async => _playSound('powerup.wav');

  Future<void> playLevelComplete() async {
    if (!_soundEnabled) return;
    await _playSound('win.wav');
  }

  Future<void> playGameOver() async {
    if (!_soundEnabled) return;
    await _playSound('lose.wav');
  }

  Future<void> playCombo(int comboCount) async {
    if (!_soundEnabled) return;
    // Play match sound with slightly higher pitch or just match sound
    // AudioPlayers can specific playback rate
    try {
       await _player.setPlaybackRate(1.0 + (comboCount * 0.1));
       await _player.play(AssetSource('sounds/match.wav'), mode: PlayerMode.lowLatency);
       // Reset rate after short delay? better to set it before every play
       // For now just play match
    } catch (e) {
      _playSound('match.wav');
    }
  }

  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySoundEnabled, _soundEnabled);
    if (_soundEnabled) playButtonClick();
  }

  bool get isSoundEnabled => _soundEnabled;
}

