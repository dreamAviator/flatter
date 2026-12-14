import 'package:audio_service/audio_service.dart';
import 'package:flatter/main.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

class QueueRepository {
  final List<MediaItem> _queue = [];

  final queueStream = BehaviorSubject<List<MediaItem>>.seeded([]);


  void insertItem(MediaItem item,int position) {
    item.extras!['key'] = UniqueKey().toString();
    _queue.insert(position, item);
    queueStream.add(_queue);
    //playerControl.customAction('updateQueueHandlerQueue');
  }

  void addItem(MediaItem item) {
    item.extras!['key'] = UniqueKey().toString();
    _queue.add(item);
    queueStream.add(_queue);
    //playerControl.customAction('updateQueueHandlerQueue');
  }

  Future<void> removeItem(int position) async {
    if (_queue[position].extras!['current'] == true) {
      await playerControl.skipToNext();
    }
    _queue.removeAt(position);
    queueStream.add(_queue);
    //playerControl.customAction('updateQueueHandlerQueue');
    return;
  }

  Future<void> removeItemByKey(String key) async {
    _queue.removeWhere((item) {
      if (item.extras?['key'] == key) {
        return true;
      } else {
        return false;
      }
    });
  }

  void clearQueue() {
    _queue.clear();
    queueStream.add(_queue);
    //playerControl.customAction('updateQueueHandlerQueue');
  }

  MediaItem getItemAtPos(int position) {
    return _queue[position];
  }

  int getCurrentIndex() {
    for (int i = 0; i < getQueueLength(); i++) {
      if (_queue[i].extras!['current'] == true) {
        return i;
      }
    }
    return -1;
  }

  List<MediaItem> getQueue() {
    return _queue;
  }

  int getQueueLength() {
    return _queue.length;
  }

  void makeCurrent(int index) {
    for (MediaItem item in _queue) {
      item.extras!['current'] = false;
    }
    _queue[index].extras!['current'] = true;
    queueStream.add(_queue);
    //playerControl.customAction('updateQueueHandlerQueue');
  }

  void shuffleQueue() {
    if (_queue.isEmpty) {
      return;
    }
    List<MediaItem> preQueue = [];
    MediaItem currentItem = MediaItem(id: "", title: "");
    List<MediaItem> endQueue = [];
    for (MediaItem item in _queue) {
      if (item.extras!['current'] == true) {
        break;
      } else {
        preQueue.add(item);
      }
    }
    for (MediaItem item in preQueue) {
      _queue.remove(item);
    }
    currentItem = _queue[0];
    _queue.removeAt(0);
    for (MediaItem item in _queue) {
      if (item.extras!['current'] == true) {
        break;
      } else {
        endQueue.add(item);
      }
    }
    _queue.clear();
    preQueue.shuffle();
    endQueue.shuffle();
    _queue.addAll(preQueue);
    _queue.add(currentItem);
    _queue.addAll(endQueue);
    queueStream.add(_queue);
    //playerControl.customAction('updateQueueHandlerQueue');
  }

  void replaceQueue(List<MediaItem> newQueue) {
    _queue.clear();
    _queue.addAll(newQueue);
    for (MediaItem item in _queue) {
      item.extras!['key'] = UniqueKey().toString();
    }
    //print('queue is now the old one');
    queueStream.add(_queue);
    //playerControl.customAction('updateQueueHandlerQueue');
  }
}