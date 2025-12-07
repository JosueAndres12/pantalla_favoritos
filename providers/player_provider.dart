import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/song.dart';
import '../services/deezer_service.dart'; 

class PlayerProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();

  String? _currentSongUrl;
  String? _currentSongTitle;
  String? _currentArtist;
  String? _currentImageUrl;
  bool _isPlaying = false;

  // Getters
  String? get currentSongUrl => _currentSongUrl;
  String? get currentSongTitle => _currentSongTitle;
  String? get currentArtist => _currentArtist;
  String? get currentImageUrl => _currentImageUrl;
  bool get isPlaying => _isPlaying;

  PlayerProvider() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlaying = state == PlayerState.playing;
      notifyListeners();
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      _isPlaying = false;
      _currentSongUrl = null;
      _currentSongTitle = null;
      _currentArtist = null;
      _currentImageUrl = null;
      notifyListeners();
    });
  }

  // Reproducir canción
  Future<void> playSong(Song song) async {
    if (song.previewUrl.isEmpty) {
      // Si Spotify no tiene preview, intenta Deezer
      await playPreviewFromDeezer(song.title, song.artist);
      return;
    }

    await _playInternal(song, song.previewUrl);
  }

  // Metodo interno para reproducir una URL de preview
  Future<void> _playInternal(Song song, String previewUrl) async {
    try {
      if (_currentSongUrl == previewUrl && _isPlaying) {
        await pause();
        return;
      }

      _currentSongUrl = previewUrl;
      _currentSongTitle = song.title;
      _currentArtist = song.artist;
      _currentImageUrl = song.imageUrl;

      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(_currentSongUrl!));
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error al reproducir preview: $e');
    }
  }

  // Reproducir preview desde Deezer
  Future<void> playPreviewFromDeezer(String title, String artist) async {
    final deezer = DeezerService();
    final previewUrl = await deezer.getPreviewUrl(title, artist);

    if (previewUrl != null && previewUrl.isNotEmpty) {
      final song = Song(
        id: '',
        title: title,
        artist: artist,
        previewUrl: previewUrl,
        imageUrl: '', 
      );
      await _playInternal(song, previewUrl);
    } else {
      if (kDebugMode) print('No hay preview disponible en Deezer');
    }
  }

  // Pausar
  Future<void> pause() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    notifyListeners();
  }

  // Detener
  Future<void> stop() async {
    await _audioPlayer.stop();
    _isPlaying = false;
    _currentSongUrl = null;
    _currentSongTitle = null;
    _currentArtist = null;
    _currentImageUrl = null;
    notifyListeners();
  }

  // Reanuda la canción actual
  Future<void> resume() async {
    if (_currentSongUrl != null) {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(_currentSongUrl!));
      _isPlaying = true;
      notifyListeners();
    }
  }
}
