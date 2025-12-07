import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, player, _) {
        if (player.currentSongUrl == null) return const SizedBox.shrink();

        return Container(
          color: Colors.grey[900],
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              player.currentImageUrl != null && player.currentImageUrl!.isNotEmpty
                  ? Image.network(player.currentImageUrl!, width: 40, height: 40)
                  : const Icon(Icons.music_note, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  player.currentSongTitle ?? 'Desconocido',
                  style: const TextStyle(color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: Icon(
                  player.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
                onPressed: () {
                  if (player.isPlaying) {
                    player.pause();
                  } else {
                    player.resume(); // Reanuda la canción actual
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  player.stop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
