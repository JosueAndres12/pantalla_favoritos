import 'dart:convert';
import 'package:http/http.dart' as http;

class DeezerService {
  Future<String?> getPreviewUrl(String title, String artist) async {
    try {
      final query = Uri.encodeComponent('$title $artist');
      final url = Uri.parse('https://api.deezer.com/search?q=$query&limit=1');

      final response = await http.get(url);

      if(response.statusCode != 200){
        return null;
      }

      final data = json.decode(response.body);
      if (!(data['data'] != null && data['data'].isNotEmpty)){
        return null;
      }

      final track = data['data'][0];
      final preview = track['preview'];
      if (!(preview != null && preview.isNotEmpty)) {
        return null; 
      }

      return preview; // URL de 30 segundos
    } catch (e) {
      print('Error Deezer preview: $e');
      return null;
    }
  }
}
