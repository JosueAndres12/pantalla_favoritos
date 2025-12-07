import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/favorites_viewmodel.dart';
import '../providers/music_provider.dart';
import '../screensStyle/favorites_style.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late FavoritesViewModel vm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = Provider.of<MusicProvider>(context);
    vm = FavoritesViewModel();
    vm.loadFromProvider(provider);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MusicProvider>(context);

    return Scaffold(
      backgroundColor: FavoritesStyle.background,
      appBar: AppBar(
        backgroundColor: FavoritesStyle.background,
        elevation: 0,
        centerTitle: true,
        title: Text('Favoritos', style: FavoritesStyle.title),
      ),
      body: vm.songs.isEmpty && vm.artists.isEmpty
          ? Center(
              child: Text(
                'No tienes favoritos aún',
                style: FavoritesStyle.emptyText,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (vm.songs.isNotEmpty) ...[
                  Text('Canciones', style: FavoritesStyle.sectionTitle),
                  const SizedBox(height: 12),
                  ...vm.songs.map((song) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: FavoritesStyle.cardDecoration,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundImage:
                                (song.imageUrl != null &&
                                    song.imageUrl!.isNotEmpty)
                                ? NetworkImage(song.imageUrl!)
                                : null,
                            backgroundColor: Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${song.title}',
                                  style: FavoritesStyle.itemText,
                                ),
                                Text(
                                  '${song.artist}',
                                  style: FavoritesStyle.emptyText,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              vm.removeSong(provider, song.id);
                              setState(() {});
                            },
                            icon: const Icon(
                              Icons.favorite,
                              color: Color(0xFFFF4D4D),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
                if (vm.artists.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text('Artistas', style: FavoritesStyle.sectionTitle),
                  const SizedBox(height: 12),
                  ...vm.artists.map((artist) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: FavoritesStyle.cardDecoration,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundImage:
                                (artist.imageUrl != null &&
                                    artist.imageUrl!.isNotEmpty)
                                ? NetworkImage(artist.imageUrl!)
                                : null,
                            backgroundColor: Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              artist.name,
                              style: FavoritesStyle.itemText,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              vm.removeArtist(provider, artist.id);
                              setState(() {});
                            },
                            icon: const Icon(
                              Icons.person_off,
                              color: Color(0xFFFF4D4D),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ],
            ),
    );
  }
}
