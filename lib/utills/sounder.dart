import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

class Sounder {
  // Singleton
  static final Sounder _instance = Sounder._internal();
  factory Sounder() => _instance;
  Sounder._internal();

  late AudioPlayer _audioPlayer;

  void setup(
      [PlayerMode playerMode = PlayerMode.lowLatency,
      ReleaseMode releaseMode = ReleaseMode.release]) {
    _audioPlayer = AudioPlayer();
    _audioPlayer.setPlayerMode(playerMode);
    _audioPlayer.setReleaseMode(releaseMode);
  }

  // Function to play the custom sound
  Future<void> playSound(String soundPath) async {
    try {
      await _audioPlayer.stop(); // Ensure the previous sound stops
      await _audioPlayer
          .play(AssetSource(soundPath)); // Load and play the sound file
    } catch (e) {}
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
