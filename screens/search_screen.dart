import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../providers/player_provider.dart';
import '../widgets/mini_player.dart';

//esta pantalla replicar estructura en las otras pantallas

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool showSongs = true;
  late MusicProvider  music ;
  late PlayerProvider  player;

  @override
  void dispose() {
    final music = Provider.of<MusicProvider>(context, listen: false);
    music.clearSearchResults();
    _searchController.dispose();
    super.dispose();
  }

  void search()async {
    if (_searchController.text.isEmpty) return;

    try {
      if (showSongs) {
        await music.searchSongs(_searchController.text);
      } else {
        await music.searchArtists(_searchController.text);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error en la búsqueda: $e')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    music = Provider.of<MusicProvider>(context);
    player = Provider.of<PlayerProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar canciones o artistas')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Barra de busqueda
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (_)=> search(),
                    decoration: const InputDecoration(
                      hintText: 'Escribe aquí...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: search,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Switch canciones/artistas
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Canciones'),
                Switch(
                  value: showSongs,
                  onChanged: (val) {
                    setState(() {
                      showSongs = val;
                    });
                    music.clearSearchResults();
                    _searchController.clear();
                  },
                ),
                const Text('Artistas'),
              ],
            ),
            const SizedBox(height: 10),

            // ListView de resultados
            Expanded(
              child: showSongs
                  ? ListView.builder(
                      itemCount: music.topSongs.length,
                      itemBuilder: (context, index) {
                        final song = music.topSongs[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: song.imageUrl.isNotEmpty
                                ? Image.network(song.imageUrl, width: 50, fit: BoxFit.cover)
                                : const Icon(Icons.music_note),
                            title: Text(song.title),
                            subtitle: Text(song.artist),
                            trailing: IconButton(
                              icon: Icon(
                                music.userSongs.any((s) => s.id == song.id)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                              ),
                              onPressed: () => music.addFavoriteSong(song),
                            ),
                            onTap: () async {
                              await player.playSong(song);
                            },
                          ),
                        );
                      },
                    )
                  : ListView.builder(
                      itemCount: music.topArtists.length,
                      itemBuilder: (context, index) {
                        final artist = music.topArtists[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: artist.imageUrl.isNotEmpty
                                ? Image.network(artist.imageUrl, width: 50, fit: BoxFit.cover)
                                : const Icon(Icons.person),
                            title: Text(artist.name),
                            trailing: IconButton(
                              icon: Icon(
                                music.userArtists.any((a) => a.id == artist.id)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                              ),
                              onPressed: () => music.addFavoriteArtist(artist),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const MiniPlayer(),
          ],
        ),
      ),
    );
  }
}
