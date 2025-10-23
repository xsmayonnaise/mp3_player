import 'dart:io';
import 'package:flutter/material.dart';
import '../models/playlist.dart';
import 'playlist_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class PlaylistPage extends StatelessWidget {
  final List<Playlist> playlists;
  final Color backgroundColor;
  final File? backgroundImage;

  const PlaylistPage({
    super.key,
    required this.playlists,
    required this.backgroundColor,
    this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Playlists', style: GoogleFonts.eagleLake(fontSize: 24)),
        backgroundColor: Colors.brown.shade900,
      ),
      body: Container(
        decoration: backgroundImage != null
            ? BoxDecoration(
          image: DecorationImage(
            image: FileImage(backgroundImage!),
            fit: BoxFit.cover,
          ),
        )
            : BoxDecoration(color: backgroundColor),
        child: ListView.builder(
          itemCount: playlists.length,
          itemBuilder: (context, index) {
            final playlist = playlists[index];
            return Card(
              color: Colors.black45,
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(playlist.name, style: GoogleFonts.montserrat(color: Colors.white, fontSize: 20)),
                subtitle: Text('${playlist.songs.length} songs', style: GoogleFonts.montserrat(color: Colors.white70)),
                trailing: const Icon(Icons.play_arrow, color: Colors.amber),
                onTap: () {
                  if (playlist.songs.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlaylistScreen(
                          playlist: playlist,
                          backgroundColor: backgroundColor,
                          backgroundImage: backgroundImage,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Playlist is empty', style: GoogleFonts.poppins())),
                    );
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
