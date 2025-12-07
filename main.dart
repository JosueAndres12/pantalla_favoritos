import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/music_provider.dart';
import 'providers/player_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'services/spotify_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => MusicProvider(
            spotifyService: SpotifyService(
              clientId: 'e4905468207c409c9a3059099d4778a1',       // <--- Aquí tu Client ID
              clientSecret: '07104cd90f4a4a4e818ad501fdec5036', // <--- Aquí tu Client Secret
            ),
          ),
        ),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
      ],
      child: const SpotifinderApp(),
    ),
  );
}

class SpotifinderApp extends StatelessWidget {
  const SpotifinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spotifinder',
      theme: ThemeData(primarySwatch: Colors.green),
      debugShowCheckedModeBanner: false,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return auth.isLoggedIn ? const MainScreen() : const LoginScreen();
        },
      ),
    );
  }
}
