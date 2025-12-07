import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song.dart';
import '../models/artist.dart';

class SpotifyService {
  final String clientId;
  final String clientSecret;

  String? _token;
  DateTime? _tokenExpiry;

  SpotifyService({required this.clientId, required this.clientSecret});

  // Para obtener token si no existe o expiro
  Future<String> _getToken() async {
    if (_token != null && _tokenExpiry != null && DateTime.now().isBefore(_tokenExpiry!)) {
      return _token!;
    }

    final credentials = base64.encode(utf8.encode('$clientId:$clientSecret'));
    final response = await http.post(
      Uri.parse('https://accounts.spotify.com/api/token'),
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/x-www-form-urlencoded'
      },
      body: {'grant_type': 'client_credentials'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      _token = data['access_token'];
      final expiresIn = data['expires_in'] as int;
      _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn));
      return _token!;
    } else {
      throw Exception('Error obteniendo token Spotify: ${response.body}');
    }
  }

  // Request GET con token automatico
  Future<Map<String, dynamic>> _get(String url) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Busca las canciones
  Future<List<Song>> searchSongs(String query) async {
    final url = 'https://api.spotify.com/v1/search?q=$query&type=track&limit=20';
    final data = await _get(url);
    final tracks = data['tracks']['items'] as List;
    return tracks.map((json) => Song.fromJson(json)).toList();
  }

  // Busca los artistas
  Future<List<Artist>> searchArtists(String query) async {
    final url = 'https://api.spotify.com/v1/search?q=$query&type=artist&limit=20';
    final data = await _get(url);
    final artists = data['artists']['items'] as List;
    return artists.map((json) => Artist.fromJson(json)).toList();
  }
}
