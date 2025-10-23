import 'package:flutter/material.dart';
import '../models/local_audio_files.dart';
import 'package:google_fonts/google_fonts.dart';

class SongList extends StatelessWidget {
  final List<LocalAudioFile> songs;
  final Function(LocalAudioFile) onSongTap;
  final TextStyle? textStyle;
  final Function(LocalAudioFile)? onAddToPlaylist;

  const SongList({
    super.key,
    required this.songs,
    required this.onSongTap,
    this.textStyle,
    this.onAddToPlaylist,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        return ListTile(
          leading: const Icon(Icons.bolt, color: Colors.yellow),
          title: Text(song.name, style: textStyle),
          subtitle: Text(song.artist ?? "Unknown", style: textStyle?.copyWith(fontSize: 14, color: Colors.grey[300])),
          trailing: onAddToPlaylist != null
              ? IconButton(
            icon: const Icon(Icons.playlist_add, color: Colors.white),
            onPressed: () => onAddToPlaylist!(song),
          )
              : null,
          onTap: () => onSongTap(song),
        );
      },
    );
  }
}
