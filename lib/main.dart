import 'package:flutter/material.dart';
import 'pages/player_screen.dart';

void main() {
  runApp(const MP3PlayerApp());
}

class MP3PlayerApp extends StatelessWidget {
  const MP3PlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MP3 Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.yellowAccent),
        useMaterial3: true,
      ),
      home: const PlayerScreen(),
    );
  }
}
