import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song.dart';
import '../models/artist.dart';
import '../services/spotify_service.dart';

class MusicProvider extends ChangeNotifier {
  final SpotifyService spotifyService;

  List<Song> topSongs = [];
  List<Artist> topArtists = [];
  List<Song> userSongs = [];
  List<Artist> userArtists = [];

  MusicProvider({required this.spotifyService}) {
    _loadFavorites();
  }

  // ------------------- API -------------------
  Future<void> searchSongs(String query) async {
    try {
      final results = await spotifyService.searchSongs(query);
      topSongs = results
          .where((s) => !userSongs.any((us) => us.id == s.id))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error al buscar canciones: $e');
    }
  }

  Future<void> searchArtists(String query) async {
    try {
      final results = await spotifyService.searchArtists(query);
      topArtists = results
          .where((a) => !userArtists.any((ua) => ua.id == a.id))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error al buscar artistas: $e');
    }
  }

  // ------------------- Favoritos -------------------
  void addFavoriteSong(Song song) {
    if (!userSongs.any((s) => s.id == song.id)) {
      userSongs.add(song);
      _saveFavorites();
      notifyListeners();
    }
  }

  void removeFavoriteSong(String id) {
    userSongs.removeWhere((s) => s.id == id);
    _saveFavorites();
    notifyListeners();
  }

  void toggleFavoriteSong(Song song) {
    if (userSongs.any((s) => s.id == song.id)) {
      removeFavoriteSong(song.id);
    } else {
      addFavoriteSong(song);
    }
  }

  bool isFavoriteSong(String id) {
    return userSongs.any((s) => s.id == id);
  }

  void addFavoriteArtist(Artist artist) {
    if (!userArtists.any((a) => a.id == artist.id)) {
      userArtists.add(artist);
      _saveFavorites();
      notifyListeners();
    }
  }

  void removeFavoriteArtist(String id) {
    userArtists.removeWhere((a) => a.id == id);
    _saveFavorites();
    notifyListeners();
  }

  // ------------------- Limpiar resultados de búsqueda -------------------
  void clearSearchResults() {
    topSongs.clear();
    topArtists.clear();
    notifyListeners();
  }

  // ------------------- Refresh -------------------
  Future<void> refreshTopSongs() async {
    await recommendSongs();
  }

  Future<void> refreshTopArtists() async {
    await recommendArtists();
  }

  // ------------------- Persistencia -------------------
  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> songsJson = userSongs
        .map(
          (s) => json.encode({
            'id': s.id,
            'title': s.title,
            'artist': s.artist,
            'previewUrl': s.previewUrl ?? '',
            'imageUrl': s.imageUrl ?? '',
          }),
        )
        .toList();
    await prefs.setStringList('favorite_songs', songsJson);

    List<String> artistsJson = userArtists
        .map(
          (a) => json.encode({
            'id': a.id,
            'name': a.name,
            'imageUrl': a.imageUrl ?? '',
          }),
        )
        .toList();
    await prefs.setStringList('favorite_artists', artistsJson);
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    List<String>? songsJson = prefs.getStringList('favorite_songs');
    if (songsJson != null) {
      userSongs = songsJson.map((s) {
        final data = json.decode(s);
        return Song(
          id: data['id'],
          title: data['title'],
          artist: data['artist'],
          previewUrl: data['previewUrl'],
          imageUrl: data['imageUrl'] ?? '',
        );
      }).toList();
    }

    List<String>? artistsJson = prefs.getStringList('favorite_artists');
    if (artistsJson != null) {
      userArtists = artistsJson.map((a) {
        final data = json.decode(a);
        return Artist(
          id: data['id'],
          name: data['name'],
          imageUrl: data['imageUrl'],
        );
      }).toList();
    }
    notifyListeners();
  }

  // ------------------- Recomendaciones según favoritos -------------------
  Future<void> recommendSongs() async {
    if (userArtists.isEmpty) return;

    List<Song> recommendations = [];

    for (var artist in userArtists) {
      try {
        final results = await spotifyService.searchSongs(artist.name);
        recommendations.addAll(results);
      } catch (_) {}
    }

    recommendations = recommendations
        .where((s) => !userSongs.any((us) => us.id == s.id))
        .toList();

    recommendations.shuffle();
    topSongs = recommendations.take(10).toList();

    notifyListeners();
  }

  Future<void> recommendArtists() async {
    if (userArtists.isEmpty) return;

    List<Artist> recommendations = [];

    for (var artist in userArtists) {
      try {
        final results = await spotifyService.searchArtists(artist.name);
        recommendations.addAll(results);
      } catch (_) {}
    }

    recommendations = recommendations
        .where((a) => !userArtists.any((ua) => ua.id == a.id))
        .toList();

    recommendations.shuffle();
    topArtists = recommendations.take(10).toList();

    notifyListeners();
  }
}
