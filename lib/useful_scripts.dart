import 'dart:developer';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:deepcopy/deepcopy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toml/toml.dart';

import 'main.dart';

class SubsonicJustAudioCompatibility {

  List<MediaItem> subsonicSongListToMediaItemList(List<dynamic> songList) {
    List<MediaItem> mediaItemList = [];
    for (Map<dynamic,dynamic> song in songList) {
      mediaItemList.add(subsonicSongToMediaItem(song));
    }
    return mediaItemList;
  }

  MediaItem subsonicSongToMediaItem(Map<dynamic,dynamic> oldSong) {
    Map<dynamic,dynamic> song = oldSong.deepcopy();
    String id = song['id'];
    String title = song['title'];
    String album = song['album'];
    String artist = song['artist'];
    Duration duration = Duration(seconds: song['duration']);
    String? coverArtID = song['coverArt'];
    Uri? artUri;
    if (coverArtID != null) {
      artUri = Uri.parse("${subsonicService.getURL(null, null, null)[0]}getCoverArt${subsonicService.getURL(null, null, null)[1]}&id=$coverArtID");
    }
    song.remove('id');
    song.remove('title');
    song.remove('album');
    song.remove('artist');
    song.remove('duration');
    Map<String,dynamic> extras = {};
    song.forEach((key,value) {
      extras[key] = value;
    });
    return MediaItem(id: id, title: title, album: album, artist: artist, duration: duration, artUri: artUri,extras: extras);//rating noch rein
  }

  List<dynamic> mediaItemListToSubsonicSongList(List<MediaItem> songList) {
    List<dynamic> subsonicSongList = [];
    for (MediaItem song in songList) {
      subsonicSongList.add(mediaItemToSubsonicSong(song));
    }
    return subsonicSongList;
  }

  Map<dynamic,dynamic> mediaItemToSubsonicSong(MediaItem song) {
    Map<dynamic,dynamic> subsonicSong = {
      'id':song.id,
      'title':song.title,
      'album':song.album,
      'artist':song.artist,
      'duration':song.duration?.inSeconds,
    };
    song.extras?.forEach((key,value) {
      subsonicSong[key] = value;
    });
    return subsonicSong;
  }
}

class OtherScripts {
  List<String> queueToIDlist(List<MediaItem> queue) {
    List<String> idList = [];
    for (MediaItem item in queue) {
      idList.add(item.id);
    }
    return idList;
  }

  Future<List<MediaItem>> idListToQueue(List<String> idList) async {
    return [];
  }

  List<dynamic> favoriteCheckAndSortPlaylistList(List<dynamic> playlistList) {
    List<Map> favoritePlaylists = [];
    for (Map playlist in playlistList) {
      if (databaseControl.getPlaylistFavoriteStatus(playlist['id']) == true) {
        playlist['favorite'] = true;
        favoritePlaylists.add(playlist);
      }
    }
    playlistList.removeWhere((item) {
      if (favoritePlaylists.contains(item)) {
        return true;
      }
      return false;
    });
    playlistList.insertAll(0, favoritePlaylists);
    return playlistList;
  }
}


// Source - https://stackoverflow.com/a/73503029
// Posted by eamirho3ein, modified by community. See post 'Timeline' for change history
// Retrieved 2026-09-08, License - CC BY-SA 4.0
extension BoolOpposite on bool {
  /*
  bool opposite() {
    return this ? false : true;
  }

   */

  bool get opposite {
    return this ? false : true;
  }
}

extension TomlDocumentSave on TomlDocument {
  Future<void> save(String filename) {
    return File(filename).writeAsString(toString());
  }
}

class UpdateNotifier with ChangeNotifier {
  bool _setState = false;

  bool get setState => _setState;

  void notify() {
    _setState = false;
    notifyListeners();
  }

  void setStateNotify() {
    _setState = true;
    notifyListeners();
  }
}//TODO:maybe ein erweiterter listenablebuilder der mit einem setstate umgehen kann so wie ich ihn verwende

extension ColorInverse on Color {
  Color get inverse {
    return withRed(255 - (r * 255).round()).withGreen(255 - (g * 255).round()).withBlue(255 - (b * 255).round());//from deepseek
  }
}