import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/local_audio_files.dart';
import '../models/playlist.dart';
import '../widgets/song_name.dart';
import '../widgets/progress_bar.dart';
import '../widgets/controls.dart';

class PlaylistScreen extends StatefulWidget {
  final Playlist playlist;
  final Color backgroundColor;
  final File? backgroundImage;

  const PlaylistScreen({
    super.key,
    required this.playlist,
    required this.backgroundColor,
    this.backgroundImage,
  });

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final AudioPlayer _player = AudioPlayer();
  int _currentIndex = -1;
  String _currentSongName = "No song selected";
  String _currentArtist = "";

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _skipNext();
      }
    });
  }

  Future<void> _playSong(int index) async {
    try {
      await _player.setFilePath(widget.playlist.songs[index].path);
      await _player.play();
      setState(() {
        _currentIndex = index;
        _currentSongName = widget.playlist.songs[index].name;
        _currentArtist = widget.playlist.songs[index].artist ?? "";
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error playing file: $e")),
      );
    }
  }

  Future<void> _togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      if (_currentIndex == -1 && widget.playlist.songs.isNotEmpty) {
        await _playSong(0);
      } else {
        await _player.play();
      }
    }
  }

  Future<void> _skipNext() async {
    if (widget.playlist.songs.isEmpty) return;
    int nextIndex = (_currentIndex + 1) % widget.playlist.songs.length;
    await _playSong(nextIndex);
  }

  Future<void> _skipPrevious() async {
    if (widget.playlist.songs.isEmpty) return;
    int prevIndex =
        (_currentIndex - 1 + widget.playlist.songs.length) % widget.playlist.songs.length;
    await _playSong(prevIndex);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.playlist.name, style: GoogleFonts.eagleLake(fontSize: 24)),
        backgroundColor: Colors.brown.shade900,
      ),
      body: Stack(
        children: [
          Container(
            decoration: widget.backgroundImage != null
                ? BoxDecoration(
              image: DecorationImage(
                image: FileImage(widget.backgroundImage!),
                fit: BoxFit.cover,
              ),
            )
                : BoxDecoration(color: widget.backgroundColor),
          ),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: widget.playlist.songs.length,
                  itemBuilder: (context, index) {
                    final song = widget.playlist.songs[index];
                    return ListTile(
                      leading: Icon(Icons.bolt, color: Colors.yellow),
                      title: Text(song.name,
                          style: GoogleFonts.montserrat(
                              fontSize: 18, color: Colors.white)),
                      subtitle: song.artist != null
                          ? Text(song.artist!,
                          style: GoogleFonts.montserrat(
                              fontSize: 14, color: Colors.grey.shade300))
                          : null,
                      onTap: () => _playSong(index),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Container(
                  color: Colors.black54,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SongName(
                        name: _currentSongName,
                        artist: _currentArtist,
                        textStyle: GoogleFonts.metalMania(
                          color: Colors.purple,
                          fontSize: 30,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ProgressBar(player: _player, formatDuration: _formatDuration),
                      const SizedBox(height: 8),
                      Controls(
                        player: _player,
                        onPrevious: _skipPrevious,
                        onPlayPause: _togglePlayPause,
                        onNext: _skipNext,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
