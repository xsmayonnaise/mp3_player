import '../models/playlist.dart';
import '../models/local_audio_files.dart';

class PlaylistService {
  List<Playlist> playlists = [];

  void createPlaylist(String name) {
    playlists.add(Playlist(name: name, songs: []));
  }

  void deletePlaylist(Playlist playlist) {
    playlists.remove(playlist);
  }

  void addSongToPlaylist(Playlist playlist, LocalAudioFile song) {
    if (!playlist.songs.contains(song)) playlist.songs.add(song);
  }

  void removeSongFromPlaylist(Playlist playlist, LocalAudioFile song) {
    playlist.songs.remove(song);
  }
}
