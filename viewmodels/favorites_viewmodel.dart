import 'package:flutter/material.dart';
import '../providers/music_provider.dart';
import '../models/song.dart';
import '../models/artist.dart';

class FavoritesViewModel extends ChangeNotifier {
  List<Song> songs = [];
  List<Artist> artists = [];

  void loadFromProvider(MusicProvider provider) {
    songs = List<Song>.from(provider.userSongs);
    artists = List<Artist>.from(provider.userArtists);
    notifyListeners();
  }

  void removeSong(MusicProvider provider, String id) {
    provider.removeFavoriteSong(id);
    loadFromProvider(provider);
  }

  void removeArtist(MusicProvider provider, String id) {
    provider.removeFavoriteArtist(id);
    loadFromProvider(provider);
  }
}
