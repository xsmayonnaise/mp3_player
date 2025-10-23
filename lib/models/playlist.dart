import 'local_audio_files.dart';

class Playlist {
  String name;
  List<LocalAudioFile> songs;

  Playlist({required this.name, List<LocalAudioFile>? songs})
      : songs = songs ?? [];
}
