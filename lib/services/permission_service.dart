import 'package:on_audio_query/on_audio_query.dart';
import '../models/local_audio_files.dart';

class PermissionService {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  /// Requests storage/audio permission and returns true if granted.
  Future<bool> requestStoragePermission() async {
    bool hasPermission = await _audioQuery.permissionsStatus();
    if (!hasPermission) {
      hasPermission = await _audioQuery.permissionsRequest();
    }
    return hasPermission;
  }

  /// Checks if permission is already granted
  Future<bool> hasPermission() async {
    return await _audioQuery.permissionsStatus();
  }

  /// Fetch all MP3 songs after permission is granted
  Future<List<LocalAudioFile>> getAllSongs() async {
    List<LocalAudioFile> foundFiles = [];
    try {
      List<SongModel> songs = await _audioQuery.querySongs(
        uriType: UriType.EXTERNAL,
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        ignoreCase: true,
      );

      foundFiles = songs
          .where((s) => s.data.isNotEmpty)
          .map((s) => LocalAudioFile(s.data!, s.title))
          .toList();
    } catch (e) {
      // Handle errors in the screen instead of here
    }
    return foundFiles;
  }
}
