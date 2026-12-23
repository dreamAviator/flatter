import 'dart:collection';

import 'package:audio_service/audio_service.dart';
import 'package:flatter/player_related/queue_repository.dart';
import 'package:flatter/main.dart';
import 'package:flatter/player_related/audio_player.dart';
import 'package:flatter/storage/local_not_database_storage_controller.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

import 'package:flatter/useful_scripts.dart';

class PlayerControls extends BaseAudioHandler with QueueHandler, SeekHandler {
  final QueueRepository _queueRepository = QueueRepository();
  final _player = MyPlayer();
  final localNotDatabaseStorageController = LocalNotDatabaseStorageController();
  Stream<PlayerState> get playerState => _player.playerStateStream;
  AudioServiceRepeatMode globalRepeatMode = AudioServiceRepeatMode.none;

  BehaviorSubject<List<MediaItem>> get queueStream => _queueRepository.queueStream;

  PlayerControls() {
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);

    mediaItem.add(null);

    playerState.listen((data) async {
      if (data.processingState == ProcessingState.completed) {
        if (_queueRepository.getCurrentIndex() == _queueRepository.getQueueLength() - 1) {
          stop();
        }
        skipToNext();
      }
    });
    
    if (settingsControl.loadSetting('persistentQueue') == true) {
      //print('getting queue');
      customAction('loadPersistentQueue');
    }
  }

  final SubsonicJustAudioCompatibility usefulScript = SubsonicJustAudioCompatibility();

  //play controls
  @override
  Future<void> play() async {
    //mediaItem.add(MediaItem(id: "test", title: "this is a test song"));
    _player.play();
    localNotDatabaseStorageController.saveQueue();
  }

  @override
  Future<void> pause() async {
    _player.pause();
  }
  @override
  Future<void> stop() async {
    _player.stop();
    mediaItem.add(null);
    _player.clearAudioSources();
    return;
  }
  @override
  Future<void> seek(Duration position) => _player.seek(position);
  @override
  Future<void> skipToNext() async {
    if (playbackState.value.repeatMode == AudioServiceRepeatMode.one) {
      seek(Duration.zero);
    } else if (_queueRepository.getCurrentIndex() != _queueRepository.getQueueLength() - 1) {
      skipToQueueItem(_queueRepository.getCurrentIndex() + 1);
    } else if (playbackState.value.repeatMode == AudioServiceRepeatMode.all) {
      skipToQueueItem(0);
    }
    localNotDatabaseStorageController.saveQueue();
  }
  @override
  Future<void> skipToPrevious() async {
    if (playbackState.value.repeatMode == AudioServiceRepeatMode.one) {
      seek(Duration.zero);
    } else if (_queueRepository.getCurrentIndex() != 0) {
      if (getPosition().inSeconds < settingsControl.loadSetting('timeUntilSeekToStart')) {
        skipToQueueItem(_queueRepository.getCurrentIndex() - 1);
      } else {
        seek(Duration.zero);
      }
    } else if (playbackState.value.repeatMode == AudioServiceRepeatMode.all) {
      skipToQueueItem(_queueRepository.getQueueLength() - 1);
    }
    localNotDatabaseStorageController.saveQueue();
  }
  @override
  Future<void> skipToQueueItem(int index) async {
    //print("skip to queue item");
    MediaItem item = _queueRepository.getItemAtPos(index);
    //print("hello1");
    _queueRepository.makeCurrent(index);
    //print("hello2");
    _player.seek(Duration.zero);
    //print("hello3");
    _player.setSource(item.id);
    //print("hello4");
    //print(item);
    //print(item.runtimeType);
    //print(item.title);
    //print(item.id);
    //print(item.artUri);
    //print(item.extras);
    //print("this was the item");
    mediaItem.add(item);
    //mediaItem.add(MediaItem(title: item.title,id: item.id,duration: item.duration,extras: item.extras,album: item.album,artist: item.artist,artUri: item.artUri));
    //mediaItem.add(MediaItem(id: "test", title: "this is a test song"));
    //print("hello5");
    play();
    //print("hello6");
    localNotDatabaseStorageController.saveQueue();
    //print("hello7");
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    globalRepeatMode = repeatMode;
  }

  //shuffle mode idk?

  @override
  Future<void> playMediaItem(MediaItem mediaItem) async {
    _queueRepository.clearQueue();
    _queueRepository.addItem(mediaItem);
    return;
  }
  @override
  Future<dynamic> customAction(String name,[Map<String,dynamic>? extras]) async {
    if (name case 'getQueue') {
      return _queueRepository.getQueue();
    } else if (name case 'clearQueue') {
      _queueRepository.clearQueue();
      stop();
      localNotDatabaseStorageController.saveQueue();
      return;
    } else if (name case 'getCurrentIndex') {
      return _queueRepository.getCurrentIndex();
    } else if (name case 'addNext') {
      if (extras != null) {
        int currentIndex = _queueRepository.getCurrentIndex();
        List<MediaItem> mediaItemList = extras['addNext']['tracks'];
        bool? shuffled = extras['addNext']['shuffled'];
        if (shuffled == true) mediaItemList.shuffle();
        for (MediaItem item in mediaItemList.reversed) {
          insertQueueItem(currentIndex + 1, item,true);
        }
      }
    } else if (name case 'addMultiple') {
      if (extras != null) {
        List<MediaItem> mediaItemList = extras['addMultiple']['tracks'];
        bool? shuffled = extras['addMultiple']['shuffled'];
        if (shuffled == true) mediaItemList.shuffle();
        for (MediaItem item in mediaItemList) {
          addQueueItem(item,true);
        }
      }
    } else if (name case 'moveQueueItem') {
      if (extras != null) {
        int oldIndex = extras['moveQueueItem']['oldIndex'];
        int newIndex = extras['moveQueueItem']['newIndex'];
        MediaItem item = _queueRepository.getItemAtPos(oldIndex);
        removeQueueItemAt(oldIndex);
        insertQueueItem(newIndex, item);
      }
    } else if (name case 'shuffleQueue') {
      _queueRepository.shuffleQueue();
      localNotDatabaseStorageController.saveQueue();
    } else if (name case 'addByID') {
      backgroundLoadingIndicator.value = List.from(backgroundLoadingIndicator.value)..add("buildingQueue");
      await Future.delayed(Duration(seconds: 5));
      if (extras != null) {
        String? songID = extras['addByID']['songID'];//should not be used, i should use full song items
        String? albumID = extras['addByID']['albumID'];
        String? playlistID = extras['addByID']['playlistID'];
        String? artistID = extras['addByID']['artistID'];
        bool? shuffled = extras['addByID']['shuffled'];
        if (songID != null) {
          //hier song details halt bekommen
          Map<dynamic,dynamic> details = await subsonicService.getSongDetails(songID);
          MediaItem mediaItem = usefulScript.subsonicSongToMediaItem(details['song']);
          customAction('addMultiple',{'addMultiple':{'tracks':[mediaItem],'shuffled':shuffled}});
        }
        if (albumID != null) {
          Map<dynamic,dynamic> details = await subsonicService.getAlbumDetails(albumID);
          List<MediaItem> mediaItemList = usefulScript.subsonicSongListToMediaItemList(details['song']);
          if (shuffled == true) mediaItemList.shuffle();
          customAction('addMultiple',{'addMultiple':{'tracks':mediaItemList,'shuffled':shuffled}});
        }
        if (playlistID != null) {
          Map<dynamic,dynamic> details = await subsonicService.getPlaylistDetails(playlistID);
          List<MediaItem> mediaItemList = usefulScript.subsonicSongListToMediaItemList(details['entry']);
          if (shuffled == true) mediaItemList.shuffle();
          customAction('addMultiple',{'addMultiple':{'tracks':mediaItemList,'shuffled':shuffled}});
        }
        if (artistID != null) {
          //hier halt alle songs bekommen, probably durch full search einfach
          //shuffle nd vergessen
          Map<dynamic,dynamic> artistDetails = await subsonicService.getArtistDetails(artistID);
          String artistName = artistDetails['name'];
          Map<dynamic,dynamic> fullSearch = await subsonicService.fullSearch(artistName);
          //print(fullSearch);
          //print("THIS WAS FULL SEARCH");
          List<MediaItem> mediaItemList = usefulScript.subsonicSongListToMediaItemList(fullSearch['song']);
          customAction('addMultiple',{'addMultiple':{'tracks':mediaItemList,'shuffled':shuffled}});
        }
      }
      backgroundLoadingIndicator.value = List.from(backgroundLoadingIndicator.value)..remove("buildingQueue");
    } else if (name case 'addNextByID') {
      backgroundLoadingIndicator.value = List.from(backgroundLoadingIndicator.value)..add("buildingQueue");
      if (extras != null) {
        String? songID = extras['addNextByID']['songID'];//should not be used, i should use full song items
        String? albumID = extras['addNextByID']['albumID'];
        String? playlistID = extras['addNextByID']['playlistID'];
        String? artistID = extras['addNextByID']['artistID'];
        bool? shuffled = extras['addNextByID']['shuffled'];
        if (songID != null) {
          //hier song details halt bekommen
          Map<dynamic,dynamic> details = await subsonicService.getSongDetails(songID);
          MediaItem mediaItem = usefulScript.subsonicSongToMediaItem(details['song']);
          customAction('addNext',{'addNext':{'tracks':[mediaItem],'shuffled':shuffled}});
        }
        if (albumID != null) {
          Map<dynamic,dynamic> details = await subsonicService.getAlbumDetails(albumID);
          List<MediaItem> mediaItemList = usefulScript.subsonicSongListToMediaItemList(details['song']);
          if (shuffled == true) mediaItemList.shuffle();
          customAction('addNext',{'addNext':{'tracks':mediaItemList,'shuffled':shuffled}});
        }
        if (playlistID != null) {
          Map<dynamic,dynamic> details = await subsonicService.getPlaylistDetails(playlistID);
          List<MediaItem> mediaItemList = usefulScript.subsonicSongListToMediaItemList(details['entry']);
          if (shuffled == true) mediaItemList.shuffle();
          customAction('addNext',{'addNext':{'tracks':mediaItemList,'shuffled':shuffled}});
        }
        if (artistID != null) {
          //hier halt alle songs bekommen, probably durch full search einfach
          //shuffle nd vergessen
          Map<dynamic,dynamic> artistDetails = await subsonicService.getArtistDetails(artistID);
          String artistName = artistDetails['name'];
          Map<dynamic,dynamic> fullSearch = await subsonicService.fullSearch(artistName);
          List<MediaItem> mediaItemList = usefulScript.subsonicSongListToMediaItemList(fullSearch['song']);
          customAction('addNext',{'addNext':{'tracks':mediaItemList,'shuffled':shuffled}});
        }
      }
      backgroundLoadingIndicator.value = List.from(backgroundLoadingIndicator.value)..remove("buildingQueue");
    } else if (name case 'getCurrentItem') {
      return _queueRepository.getItemAtPos(_queueRepository.getCurrentIndex());
    } else if (name case 'replaceQueue') {
      if (extras?['queue'] != null) {
        if (extras?['queue'].runtimeType == List<MediaItem>) {
          _queueRepository.replaceQueue(extras!['queue']);
        }
      }
    } else if (name case 'loadPersistentQueue') {
      List<MediaItem> persistentQueue = await localNotDatabaseStorageController.loadQueue();
      await customAction('replaceQueue',{'queue':persistentQueue});
      skipToQueueItem(_queueRepository.getCurrentIndex());
      pause();
    } else if (name case 'updateQueueHandlerQueue') {
      queue.add(queueStream.value);
    }
  }
  //queue controls
  @override
  Future<void> addQueueItem(MediaItem mediaItem, [bool? dontSave]) async {
    _queueRepository.addItem(mediaItem);
    if (_queueRepository.getQueueLength() == 1) skipToQueueItem(0);
    if (dontSave != true) {
      localNotDatabaseStorageController.saveQueue();
    }
    return;
  }
  @override
  Future<void> insertQueueItem(int index,MediaItem mediaItem, [bool? dontSave]) async {
    _queueRepository.insertItem(mediaItem, index);
    if (_queueRepository.getQueueLength() == 1) skipToQueueItem(0);
    if (dontSave != true) {
      localNotDatabaseStorageController.saveQueue();
    }
  }
  @override
  Future<void> removeQueueItemAt(int index) async {
    _queueRepository.removeItem(index);
    localNotDatabaseStorageController.saveQueue();
    return;
  }
  int getCurrentIndex() {
    return _queueRepository.getCurrentIndex();
  }


  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.rewind,
        if (_player.playerState.playing) MediaControl.pause else MediaControl.play,
        MediaControl.fastForward,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.playerState.processingState]!,
      playing: _player.playerState.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: getCurrentIndex(),
      repeatMode: globalRepeatMode,
    );
  }

  Duration? getDuration() {
    return _player.duration;
  }
  Duration getPosition() {
    return _player.position;
  }
  Duration getBufferedPosition() {
    return _player.bufferedPosition;
  }
}
