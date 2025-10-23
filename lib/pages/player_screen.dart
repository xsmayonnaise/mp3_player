import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/local_audio_files.dart';
import '../widgets/song_name.dart';
import '../widgets/progress_bar.dart';
import '../widgets/controls.dart';
import '../widgets/song_list.dart';
import '../widgets/song_search_bar.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final AudioPlayer _player = AudioPlayer();
  final ImagePicker _picker = ImagePicker();
  final OnAudioQuery _audioQuery = OnAudioQuery();
  TextEditingController _searchController = TextEditingController();

  Color _backgroundColor = Colors.black;
  File? _backgroundImage;

  List<LocalAudioFile> _mp3Files = [];
  List<LocalAudioFile> _filteredMp3Files = [];

  int _currentIndex = -1;
  String _currentSongName = "No song selected";
  String _currentArtistName = "";

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _requestPermissionsAndScanAll();

    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _skipNext();
      }
    });
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    int? colorValue = prefs.getInt('backgroundColor');
    if (colorValue != null) _backgroundColor = Color(colorValue);

    String? path = prefs.getString('backgroundLocalPath');
    if (path != null && File(path).existsSync()) _backgroundImage = File(path);

    setState(() {});
  }

  Future<void> _saveColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('backgroundColor', color.value);
  }

  Future<void> _saveBackgroundImage(File file) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('backgroundLocalPath', file.path);
  }

  Future<void> _requestPermissionsAndScanAll() async {
    bool hasPermission = await _audioQuery.permissionsStatus();
    if (hasPermission) {
      _scanMP3Files();
    } else {
      _showMessage("Storage permission denied. Cannot scan MP3 files.");
    }
  }

  Future<void> _scanMP3Files() async {
    List<LocalAudioFile> foundFiles = [];
    try {
      List<SongModel> songs = await _audioQuery.querySongs(
        uriType: UriType.EXTERNAL,
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        ignoreCase: true,
      );

      for (var song in songs) {
        if (song.data.isNotEmpty) {
          foundFiles.add(LocalAudioFile(song.data!, song.title, artist: song.artist));
        }
      }

      if (foundFiles.isEmpty) _showMessage("No MP3 files found in MediaStore.");
    } catch (e) {
      _showMessage("Error querying audio files: $e");
    }

    setState(() {
      _mp3Files = foundFiles;
      _filteredMp3Files = foundFiles;
    });
  }

  Future<void> _playSong(int index) async {
    try {
      await _player.setFilePath(_mp3Files[index].path);
      await _player.play();
      setState(() {
        _currentIndex = index;
        _currentSongName = _mp3Files[index].name;
        _currentArtistName = _mp3Files[index].artist ?? "";
      });
    } catch (e) {
      _showMessage("Error playing file: $e");
    }
  }

  void _playSongFromFiltered(LocalAudioFile song) {
    int index = _mp3Files.indexOf(song);
    if (index != -1) _playSong(index);
  }

  Future<void> _togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      if (_currentIndex == -1 && _mp3Files.isNotEmpty) {
        await _playSong(0);
      } else {
        await _player.play();
      }
    }
  }

  Future<void> _skipNext() async {
    if (_mp3Files.isEmpty) return;
    int nextIndex = (_currentIndex + 1) % _mp3Files.length;
    await _playSong(nextIndex);
  }

  Future<void> _skipPrevious() async {
    if (_mp3Files.isEmpty) return;
    int prevIndex = (_currentIndex - 1 + _mp3Files.length) % _mp3Files.length;
    await _playSong(prevIndex);
  }

  Future<void> _pickBackgroundColor() async {
    Color tempColor = _backgroundColor;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pick a background color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _backgroundColor,
            onColorChanged: (color) => tempColor = color,
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text('Select'),
            onPressed: () {
              setState(() {
                _backgroundColor = tempColor;
                _backgroundImage = null;
              });
              _saveColor(tempColor);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickBackgroundImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final file = File(image.path);
      setState(() {
        _backgroundImage = file;
      });
      _saveBackgroundImage(file);
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: GoogleFonts.poppins())),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    _searchController.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('MP3 Player', style: GoogleFonts.eagleLake(fontSize: 24)),
        backgroundColor: Colors.brown.shade900,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _scanMP3Files),
          IconButton(icon: const Icon(Icons.color_lens), onPressed: _pickBackgroundColor),
          IconButton(icon: const Icon(Icons.image), onPressed: _pickBackgroundImage),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: _backgroundImage != null
                ? BoxDecoration(
              image: DecorationImage(
                image: FileImage(_backgroundImage!),
                fit: BoxFit.cover,
              ),
            )
                : BoxDecoration(color: _backgroundColor),
          ),
          Column(
            children: [
              SongSearchBar(
                controller: _searchController,
                onChanged: (query) {
                  setState(() {
                    _filteredMp3Files = _mp3Files
                        .where((song) =>
                        song.name.toLowerCase().contains(query.toLowerCase()))
                        .toList();
                  });
                },
              ),
              Expanded(
                child: SongList(
                  songs: _filteredMp3Files,
                  onSongTap: _playSongFromFiltered,
                  textStyle: GoogleFonts.montserrat(
                      fontSize: 21, color: Colors.yellow, fontWeight: FontWeight.w500),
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
                        artist: _currentArtistName,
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
