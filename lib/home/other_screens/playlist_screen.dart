import 'dart:ui';

import 'package:audio_service/audio_service.dart';
import 'package:flatter/Services/subsonic_service.dart';
import 'package:flatter/home/item_widgets/favorite_button.dart';
import 'package:flatter/home/item_widgets/marquee_text.dart';
import 'package:flatter/home/item_widgets/subsonic_image.dart';
import 'package:flatter/home/popups/edit_playlist_popup.dart';
import 'package:flatter/home/item_widgets/item_menus.dart';
import 'package:flatter/home/item_widgets/song_list.dart';
import 'package:flatter/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'package:flatter/useful_scripts.dart';
import 'package:flatter/home/item_widgets/search_string_filter_widget.dart';

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key,required this.playlistID,this.playlistChangedNotifier});
  final String playlistID;
  final UpdateNotifier? playlistChangedNotifier;

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  SubsonicService subsonicService = SubsonicService();
  final usefulScripts = SubsonicJustAudioCompatibility();
  final filterNotifier = ValueNotifier<String>('');
  final PageController pageController = PageController();
  late UpdateNotifier playlistChangedNotifier;
  final ScrollController horizontalScrollActions = ScrollController();
  late Future<Map> playlist;

  @override
  void initState() {
    super.initState();
    playlist = getPlaylist();
  }

  Future<Map> getPlaylist() {
    return subsonicService.getPlaylistDetails(widget.playlistID);
  }

  @override
  Widget build(BuildContext context) {
    ItemMenus itemMenus = ItemMenus(context);
    final Size screenSize = MediaQuery.sizeOf(context);

    if (widget.playlistChangedNotifier != null) {
      playlistChangedNotifier = widget.playlistChangedNotifier!;
    } else {
      playlistChangedNotifier = UpdateNotifier();
    }

    return ListenableBuilder(
      listenable: playlistChangedNotifier,
      builder: (context, child) {
        return FutureBuilder(
          future: playlist,
          builder: (context, asyncSnapshot) {
            if (asyncSnapshot.hasData) {
              List<dynamic>? subsonicSongList = asyncSnapshot.data!['entry'];
              List<MediaItem> mediaItemList = usefulScripts.subsonicSongListToMediaItemList(subsonicSongList ?? []);
              void playNow() {//idk maybe it's better to put the shuffled variants inside of the other functions and not as their own
                ////print("executing play now");
                playerControl.customAction('clearQueue');
                playerControl.customAction('addMultiple',{'addMultiple': {
                  'tracks':mediaItemList,
                }});
              }
              void playNext() {
                playerControl.customAction('addNext',{'addNext': {
                  'tracks':mediaItemList,
                }});
              }
              void enqueue() {
                playerControl.customAction('addMultiple',{'addMultiple': {
                  'tracks':mediaItemList,
                }});
              }
              void playNowShuffled() {
                playerControl.customAction('clearQueue');
                playerControl.customAction('addMultiple',{'addMultiple': {
                  'tracks':mediaItemList,
                  'shuffled':true,
                }});
              }
              void playNextShuffled() {
                playerControl.customAction('addNext',{'addNext': {
                  'tracks':mediaItemList,
                  'shuffled':true,
                }});
              }
              void enqueueShuffled() {
                playerControl.customAction('addMultiple',{'addMultiple': {
                  'tracks':mediaItemList,
                  'shuffled':true,
                }});
              }

              return Scaffold(
                appBar: AppBar(
                  title: MarqueeText(text: asyncSnapshot.data!['name']),
                  actions: [
                    IconButton(
                      onPressed: () {
                        String action = settingsControl.settingsMap['playlistPlayButtonAction'];
                        switch (action) {
                          case "playNow":
                            playNow();
                          case "playNext":
                            playNext();
                          case "enqueue":
                            enqueue();
                          case "playNowShuffled":
                            playNowShuffled();
                          case "playNextShuffled":
                            playNextShuffled();
                          case "enqueueShuffled":
                            enqueueShuffled();
                        }
                      },
                      icon: const Icon(Icons.play_arrow),
                    ),
                    FavoriteButton(playlistID: widget.playlistID,playlistUpdateNotifier: playlistChangedNotifier,),//TODO:in anderen playlists screens müssen die favorite playlists auch oben sein
                    if (asyncSnapshot.data!['owner'] == databaseControl.getCurrentUsername()) IconButton(
                      onPressed: () {
                        EditPlaylistPopup.showEditPlaylistPopUp(context, false, asyncSnapshot.data!['id'], asyncSnapshot.data!['name'], asyncSnapshot.data!['comment'], asyncSnapshot.data!['public'],null,playlistChangedNotifier);
                      },
                      icon: const Icon(Icons.edit),//probably damit sich das ändert hier ein eigenes widget bauen
                    ),
                    itemMenus.playlistMenu(asyncSnapshot.data!),
                  ],
                ),
                body: SafeArea(
                  child: Scrollbar(
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            //mainAxisSize: MainAxisSize.min,//warum war das da?
                            children: [//evt einige actions von den actions hier nach oben oder so mal schauen wie du das strukturieren willst
                              //hier evt einen text von nem anderen server fetchen idk ob das bei alben geht
                              if (settingsControl.settingsMap['landscapeMode'] == false) AspectRatio(
                                aspectRatio: 1,
                                child: PageView(
                                  scrollBehavior: MaterialScrollBehavior().copyWith(
                                    dragDevices: {PointerDeviceKind.mouse, PointerDeviceKind.touch, PointerDeviceKind.stylus, PointerDeviceKind.trackpad, PointerDeviceKind.unknown},
                                  ),
                                  controller: pageController,
                                  children: [
                                    Stack(
                                      alignment: Alignment.centerRight,
                                      children: [
                                        Center(child: SubsonicImage(coverArtID: asyncSnapshot.data!['coverArt'], type: "playlist",height: screenSize.width,)),
                                        Stack(
                                          alignment: Alignment.centerRight,
                                          children: [
                                            IconButton(
                                              onPressed: () {

                                              },
                                              icon: Transform.scale(scale: 1.5,child: const Icon(Icons.circle,)),
                                              color: Colors.black.withAlpha(75),
                                            ),
                                            IconButton(
                                              onPressed: () {
                                                pageController.jumpToPage(1);
                                              },
                                              icon: const Icon(Icons.keyboard_arrow_right),
                                              color: Colors.white,
                                            ),
                                          ],
                                        )
                                      ]
                                    ),
                                    Stack(
                                      alignment: Alignment.centerLeft,
                                      children: [
                                        Center(
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Column(
                                              children: [
                                                Row(//row to allow for more data in the future
                                                  children: [
                                                    Text("${asyncSnapshot.data!['songCount']} tracks")//TODO:anzahl von appears in oder so mal schauen
                                                  ],
                                                ),
                                                Divider(),
                                                if (asyncSnapshot.data!['comment'] != "") Expanded(child: SingleChildScrollView(child: Text(asyncSnapshot.data!['comment']),)),
                                                if (asyncSnapshot.data!['comment'] == "") Expanded(child: SingleChildScrollView(child: Text("No comment"),)),
                                              ],
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            pageController.jumpToPage(0);
                                          },
                                          icon: const Icon(Icons.keyboard_arrow_left),
                                        ),
                                      ]
                                    ),
                                  ],
                                ),
                              ),
                              Text("Owner: ${asyncSnapshot.data!['owner']}"),
                              Divider(),
                              if (settingsControl.settingsMap['landscapeMode'] == false) Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Scrollbar(
                                    controller: horizontalScrollActions,
                                    thumbVisibility: true,
                                    child: SingleChildScrollView(//TODO:hier auch einstellen lassen was angezeigt wird und in welcher reihenfolge. auch andere buttons wie zu playlist (gilt auch für die anderen gleichen screens)
                                      controller: horizontalScrollActions,
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        spacing: 8,
                                        children: [//TODO:einstellung um die zu iconbuttons zu machen natürlich auch für die anderen screens dann
                                          ElevatedButton(
                                            child: Text("Play now"),
                                            onPressed: () {
                                              playNow();
                                            },
                                          ),
                                          ElevatedButton(
                                            child: Text("Play now shuffled"),
                                            onPressed: () {
                                              playNowShuffled();
                                            },
                                          ),
                                          ElevatedButton(
                                            child: Text("Add next"),
                                            onPressed: () {
                                              playNext();
                                            },
                                          ),
                                          ElevatedButton(
                                            child: Text("Add next shuffled"),
                                            onPressed: () {
                                              playNextShuffled();
                                            },
                                          ),
                                          ElevatedButton(
                                            child: Text("Enqueue"),
                                            onPressed: () {
                                              enqueue();
                                            },
                                          ),
                                          ElevatedButton(
                                            child: Text("Enqueue shuffled"),
                                            onPressed: () {
                                              enqueueShuffled();
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (settingsControl.settingsMap['landscapeMode'] == true) SizedBox(
                                height: screenSize.width / 3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  spacing: 8,
                                  children: [
                                    SubsonicImage(coverArtID: asyncSnapshot.data!['coverArt'], type: "playlist",height: screenSize.width / 3,width: screenSize.width / 3,),
                                    Align(
                                      alignment: Alignment.center,
                                      child: SingleChildScrollView(//TODO:hier auch einstellen lassen was angezeigt wird und in welcher reihenfolge
                                        scrollDirection: Axis.vertical,
                                        child: IntrinsicWidth(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            spacing: 8,
                                            children: [//TODO:einstellung um die zu iconbuttons zu machen
                                              ElevatedButton(
                                                child: Text("Play now"),
                                                onPressed: () {
                                                  playNow();
                                                },
                                              ),
                                              ElevatedButton(
                                                child: Text("Play now shuffled"),
                                                onPressed: () {
                                                  playNowShuffled();
                                                },
                                              ),
                                              ElevatedButton(
                                                child: Text("Add next"),
                                                onPressed: () {
                                                  playNext();
                                                },
                                              ),
                                              ElevatedButton(
                                                child: Text("Add next shuffled"),
                                                onPressed: () {
                                                  playNextShuffled();
                                                },
                                              ),
                                              ElevatedButton(
                                                child: Text("Enqueue"),
                                                onPressed: () {
                                                  enqueue();
                                                },
                                              ),
                                              ElevatedButton(
                                                child: Text("Enqueue shuffled"),
                                                onPressed: () {
                                                  enqueueShuffled();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Card(
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Center(
                                              child: Column(
                                                children: [
                                                  Row(//row to allow for more data in the future
                                                    children: [
                                                      Text("${asyncSnapshot.data!['songCount']} tracks")//TODO:anzahl von appears in oder so mal schauen
                                                    ],
                                                  ),
                                                  Divider(),
                                                  Expanded(
                                                    child: SingleChildScrollView(
                                                      child: Text(
                                                          asyncSnapshot.data!['comment'] == ""
                                                              ? "No comment"
                                                              : asyncSnapshot.data!['comment']
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SliverAppBar(
                          pinned: true,
                          automaticallyImplyLeading: false,
                          flexibleSpace: SearchStringFilterWidget(filterNotifier: filterNotifier),
                        ),
                        SongList(songListNullable: asyncSnapshot.data!['entry'],listView: true,sliver: true,filterNotifier: filterNotifier,playlistID: asyncSnapshot.data!['id'],updateNotifier: playlistChangedNotifier,usecase: "playlist",),
                      ],
                    ),
                  ),
                ),
              );
            } else if (asyncSnapshot.hasError) {
              return Scaffold(
                appBar: AppBar(
                  title: Text("Error"),
                ),
                body: Center(child: Text("Error"),),
              );
            } else {
              return Scaffold(
                appBar: AppBar(
                  title: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                ),
                body: Center(child: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),),
              );
            }
          }
        );
      }
    );
  }
}

//old singlechildscrollview
/*
              body: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [//evt einige actions von den actions hier nach oben oder so mal schauen wie du das strukturieren willst
                    //hier evt einen text von nem anderen server fetchen idk ob das bei alben geht
                    if (settingsControl.settingsMap['landscapeMode'] == false) switch (playlistDetails) {
                      AsyncValue(:final value?) => CachedNetworkImage(
                        imageUrl: "${subsonicService.getURL(null, null, null)[0]}getCoverArt${subsonicService.getURL(null, null, null)[1]}&id=${value['coverArt']}",
                        progressIndicatorBuilder: (context, url, downloadProgress) =>
                            LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                        errorWidget: (context, url, error) => IconButton(
                          onPressed: () {
                            //hier retry
                          },
                          icon: Icon(Icons.error),
                        ),
                        height: screenSize.width,
                      ),
                      AsyncValue(error: != null) => Text("Error"),
                      AsyncValue() => LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                    },
                    if (settingsControl.settingsMap['landscapeMode'] == false) switch (playlistDetails) {
                      AsyncValue(:final value?) => TextButton(
                        onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => ArtistScreen(artistID: value['artistId'])));
                        },
                        child: Text(value['owner']),
                      ),
                      AsyncValue(error: != null) => Text("Error"),
                      AsyncValue() => LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                    },
                    if (settingsControl.settingsMap['landscapeMode'] == false) Row(
                      children: [
                        //also ja hier actions
                        //diese diablen bis ergebnis da ist
                        Text("hier sollen actions hin")
                      ],
                    ),
                    if (settingsControl.settingsMap['landscapeMode'] == true) Container(
                      height: screenSize.width / 3,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        spacing: 8,
                        children: [
                          switch (playlistDetails) {
                            AsyncValue(:final value?) => CachedNetworkImage(
                              imageUrl: "${subsonicService.getURL(null, null, null)[0]}getCoverArt${subsonicService.getURL(null, null, null)[1]}&id=${value['coverArt']}",
                              progressIndicatorBuilder: (context, url, downloadProgress) =>
                                  LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                              errorWidget: (context, url, error) => IconButton(
                                onPressed: () {
                                  //hier retry
                                },
                                icon: Icon(Icons.error),
                              ),
                              width: screenSize.width / 3,
                              height: screenSize.width / 3,
                            ),
                            AsyncValue(error: != null) => Text("Error"),
                            AsyncValue() => LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                          },
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text("hier"),
                                Text("sollen"),
                                Text("actions"),
                                Text("hin"),
                              ],
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              child: switch (playlistDetails) {
                                AsyncValue(:final value?) => Text(value['comment']),
                                AsyncValue(error: != null) => Text("error"),
                                AsyncValue() => LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                    switch (playlistDetails) {
                      AsyncValue(:final value?) => SongList(songListNullable: value['entry'],listView: false,sliver: false,),
                      AsyncValue(error: != null) => Text("Error"),
                      AsyncValue() => LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                    },
                  ],
                ),
              ),

               */