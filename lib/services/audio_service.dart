import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../models/local_audio_files.dart';

class AudioService {
  final AudioPlayer player = AudioPlayer();
  final OnAudioQuery audioQuery = OnAudioQuery();

  Future<void> requestPermissionsAndScanAll(
      Function(List<LocalAudioFile>) onFilesScanned,
      Function(String) onError,
      ) async {
    bool hasPermission = await audioQuery.permissionsStatus();
    if (hasPermission) {
      List<LocalAudioFile> foundFiles = [];
      try {
        List<SongModel> songs = await audioQuery.querySongs(
          uriType: UriType.EXTERNAL,
          sortType: null,
          orderType: OrderType.ASC_OR_SMALLER,
          ignoreCase: true,
        );

        for (var song in songs) {
          if (song.data.isNotEmpty) {
            foundFiles.add(LocalAudioFile(song.data, song.title));
          }
        }

        onFilesScanned(foundFiles);
      } catch (e) {
        onError("Error querying audio files: $e");
      }
    } else {
      onError("Storage permission denied. Cannot scan MP3 files.");
    }
  }

  Future<void> playSong(
      List<LocalAudioFile> mp3Files,
      int index,
      Function(String) onSongChange,
      ) async {
    try {
      await player.setFilePath(mp3Files[index].path);
      await player.play();
      onSongChange(mp3Files[index].name);
    } catch (e) {
      onSongChange("Error playing file: $e");
    }
  }

  Future<void> togglePlayPause(
      List<LocalAudioFile> mp3Files,
      int currentIndex,
      Function() onPlayFirstSong,
      ) async {
    if (player.playing) {
      await player.pause();
    } else {
      if (currentIndex == -1 && mp3Files.isNotEmpty) {
        onPlayFirstSong();
      } else {
        await player.play();
      }
    }
  }

  Future<void> skipNext(
      List<LocalAudioFile> mp3Files,
      int currentIndex,
      Function(int) onSkip,
      ) async {
    if (mp3Files.isEmpty) return;
    int nextIndex = (currentIndex + 1) % mp3Files.length;
    onSkip(nextIndex);
  }

  Future<void> skipPrevious(
      List<LocalAudioFile> mp3Files,
      int currentIndex,
      Function(int) onSkip,
      ) async {
    if (mp3Files.isEmpty) return;
    int prevIndex = (currentIndex - 1 + mp3Files.length) % mp3Files.length;
    onSkip(prevIndex);
  }

  void dispose() {
    player.dispose();
  }
}
