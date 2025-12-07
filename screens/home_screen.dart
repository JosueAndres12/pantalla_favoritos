import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/music_provider.dart';
import 'profile_screen.dart';
import '../providers/player_provider.dart';
import 'search_screen.dart';
import '../widgets/mini_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool showSongs = true;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final music = Provider.of<MusicProvider>(context);
    final player = Provider.of<PlayerProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hola, ${auth.username}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            //Switch Canciones / Artistas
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
                  },
                ),
                const Text('Artistas'),
              ],
            ),
            const SizedBox(height: 10),

            // Boton Ir a busqueda
            ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('Ir a búsqueda'),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                );
              },
            ),
            const SizedBox(height: 10),

            // Boton Refresh
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Refrescar Top 10'),
              onPressed: () {
                // TODO: Implement getTopSongs() and getTopArtists() in MusicProvider.
                // Temporary no-op to avoid compile errors until those methods exist.
              },
            ),
            const SizedBox(height: 10),

            // 🎵 Lista Top 10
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
                                ? Image.network(
                                    song.imageUrl,
                                    width: 50,
                                    fit: BoxFit.cover,
                                  )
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
                                ? Image.network(
                                    artist.imageUrl,
                                    width: 50,
                                    fit: BoxFit.cover,
                                  )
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
