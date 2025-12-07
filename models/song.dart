class Song {
  final String id;
  final String title;
  final String artist;
  final String previewUrl;
  final String imageUrl; 

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.previewUrl,
    required this.imageUrl, 
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'],
      title: json['name'],
      artist: (json['artists'] != null && json['artists'].isNotEmpty)
          ? json['artists'][0]['name']
          : 'Desconocido',
      previewUrl: json['preview_url'] ?? '',
      imageUrl: json['album'] != null
          ? json['album']['images'][0]['url'] ?? ''
          : '', 
    );
  }
}
