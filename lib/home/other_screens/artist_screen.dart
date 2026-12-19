import 'dart:ui';

import 'package:flatter/Services/subsonic_service.dart';
import 'package:flatter/home/item_widgets/album_grid.dart';
import 'package:flatter/home/item_widgets/item_menus.dart';
import 'package:flatter/home/item_widgets/marquee_text.dart';
import 'package:flatter/home/item_widgets/search_string_filter_widget.dart';
import 'package:flatter/home/item_widgets/subsonic_image.dart';
import 'package:flatter/home/item_widgets/rate_button.dart';
import 'package:flatter/home/search_screen/search_song_screen.dart';
import 'package:flatter/main.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'package:flatter/home/item_widgets/favorite_button.dart';

class ArtistScreen extends StatefulWidget {
  const ArtistScreen({super.key,required this.artistID});
  final String artistID;

  @override
  State<ArtistScreen> createState() => _ArtistScreenState();
}

class _ArtistScreenState extends State<ArtistScreen> {
  SubsonicService subsonicService = SubsonicService();
  final filterNotifier = ValueNotifier<String>('');
  final PageController pageController = PageController();
  final UpdateNotifier artistChangedNotifier = UpdateNotifier();
  final ScrollController horizontalScrollActions = ScrollController();
  late Future<Map> artist;
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    artist = getArtist();
  }

  Future<Map> getArtist() {
    return subsonicService.getArtistDetails(widget.artistID);
  }

  @override
  Widget build(BuildContext context) {
    ItemMenus itemMenus = ItemMenus(context);
    final Size screenSize = MediaQuery.sizeOf(context);

    Widget buildArtistAppearances(BuildContext context,String name,double screenWidth) {
      return FutureBuilder(
        future: subsonicService.getArtistAppearances(widget.artistID, name),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.hasData) {
            return AlbumGrid(albumListNullable: asyncSnapshot.data!,sliver: true,filterNotifier: filterNotifier,);
          } else if (asyncSnapshot.hasError) {
            return SliverToBoxAdapter(child: Text(asyncSnapshot.error.toString()));
          } else {
            return SliverToBoxAdapter(child: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25));
          }
        }
      );
    }

    return ListenableBuilder(
      listenable: artistChangedNotifier,
      child: SearchStringFilterWidget(filterNotifier: filterNotifier),
      builder: (context, child) {
        return FutureBuilder(
          future: artist,
          builder: (context, asyncSnapshot) {
            if (asyncSnapshot.hasData && asyncSnapshot.connectionState == ConnectionState.done) {

              void playNow() {
                playerControl.customAction('clearQueue');
                playerControl.customAction('addByID', {'addByID': {
                  'artistID':asyncSnapshot.data!['id'],
                }});
              }
              void playNext() {
                playerControl.customAction('addNextByID', {'addByID': {
                  'artistID':asyncSnapshot.data!['id'],
                }});
              }
              void enqueue() {
                playerControl.customAction('addByID', {'addByID': {
                  'artistID':asyncSnapshot.data!['id'],
                }});
              }
              void playNowShuffled() {
                playerControl.customAction('clearQueue');
                playerControl.customAction('addByID', {'addByID': {
                  'artistID':asyncSnapshot.data!['id'],
                  'shuffled':true,
                }});
              }
              void playNextShuffled() {
                playerControl.customAction('addNextByID', {'addByID': {
                  'artistID':asyncSnapshot.data!['id'],
                  'shuffled':true,
                }});
              }
              void enqueueShuffled() {
                playerControl.customAction('addByID', {'addByID': {
                  'artistID':asyncSnapshot.data!['id'],
                  'shuffled':true,
                }});
              }

              return Scaffold(
                floatingActionButton: FloatingActionButton(
                  child: Icon(Icons.arrow_upward),
                  onPressed: () {
                    scrollController.animateTo(0, duration: Duration(seconds: 1), curve: Curves.ease);
                  },
                ),
                appBar: AppBar(
                  title: MarqueeText(text: asyncSnapshot.data!['name']),
                  actions: [
                    IconButton(
                      onPressed: () {
                        String action = settingsControl.loadSetting('artistPlayButtonAction');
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
                      icon: Icon(Icons.play_arrow),
                    ),
                    FavoriteButton(artistID: widget.artistID),
                    RateButton(id: widget.artistID, initialRating: asyncSnapshot.data?['userRating'] ?? 0, name: asyncSnapshot.data?['name'] ?? "unknown",onRate: (int rating) => artistChangedNotifier.notify(),subsonicService: subsonicService,),
                    itemMenus.artistMenu(asyncSnapshot.data!),
                  ],
                ),
                body: SafeArea(
                  child: Scrollbar(
                    controller: scrollController,
                    child: CustomScrollView(
                      controller: scrollController,
                      slivers: [//evt einige actions von den actions hier nach oben oder so mal schauen wie du das strukturieren willst
                        //hier evt einen text von nem anderen server fetchen idk ob das bei alben geht
                        SliverToBoxAdapter(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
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
                                        Center(child: SubsonicImage(coverArtID: asyncSnapshot.data!['coverArt'],type: "artist",height: screenSize.width,)),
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
                                      ],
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
                                                    Text("${asyncSnapshot.data!['albumCount']} album(s)")
                                                  ],
                                                ),
                                                Divider(),
                                                Expanded(child: SingleChildScrollView(child: Text(asyncSnapshot.data!['biography'] ?? "No biography"),)),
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
                                    )
                                  ],
                                ),
                              ),
                              if (settingsControl.settingsMap['landscapeMode'] == false) Row(
                                spacing: 8,
                                children: [
                                  Expanded(
                                    child: Scrollbar(
                                      controller: horizontalScrollActions,
                                      thumbVisibility: true,
                                      child: SingleChildScrollView(
                                        controller: horizontalScrollActions,
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          spacing: 8,
                                          children: [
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
                                  ElevatedButton(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("All songs"),
                                        Icon(Icons.arrow_forward),
                                      ],
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => SearchSongScreen(query: asyncSnapshot.data!['name'])));
                                    },
                                  ),
                                ],
                              ),
                              if (settingsControl.settingsMap['landscapeMode'] == true) SizedBox(
                                height: screenSize.width / 3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  spacing: 8,
                                  children: [
                                    SubsonicImage(coverArtID: asyncSnapshot.data!['coverArt'],type: "artist",height: screenSize.width / 3,width: screenSize.width / 3,),
                                    Align(
                                      alignment: Alignment.center,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                                        spacing: 8,
                                        children: [
                                          ElevatedButton(
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text("All songs"),
                                                Icon(Icons.arrow_forward),
                                              ],
                                            ),
                                            onPressed: () {
                                              Navigator.of(context).push(MaterialPageRoute(builder: (context) => SearchSongScreen(query: asyncSnapshot.data!['name'])));
                                            },
                                          ),
                                          Expanded(
                                            child: SingleChildScrollView(
                                              scrollDirection: Axis.vertical,
                                              child: IntrinsicWidth(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                                  spacing: 8,
                                                  children: [
                                                    ElevatedButton(
                                                      child: Text("Play now"),
                                                      onPressed: () {
                                                        playNow();
                                                      },
                                                    ),
                                                    ElevatedButton(
                                                      child: Text("Play now shuffled"),
                                                      onPressed: () {playNowShuffled();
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
                                        ],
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
                                                      Text("${asyncSnapshot.data!['albumCount']} albums")
                                                    ],
                                                  ),
                                                  Divider(),
                                                  Expanded(
                                                    child: SingleChildScrollView(
                                                      child: Text(asyncSnapshot.data!['biography'] ?? "No biography"),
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
                          flexibleSpace: child,
                        ),

                        const SliverToBoxAdapter(child: Text("Albums")),
                        AlbumGrid(albumListNullable: asyncSnapshot.data!['album'],sliver: true,filterNotifier: filterNotifier,),
                        const SliverToBoxAdapter(child: Divider()),
                        const SliverToBoxAdapter(child: Text("Appears in:")),
                        buildArtistAppearances(context, asyncSnapshot.data!['name'], screenSize.width),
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

//old build album grid
/*
  Widget buildAlbumGrid(BuildContext context,List<dynamic>? albumsNullable,double screenWidth) {
    //hier halt das gridview, evt aus diesen imagecards
    //idk ob gridview.builder der call ist oder besser gesagt wann das nicht der call ist :shrug:
    List<dynamic> albums = [];
    ////print(albumsNullable);
    ////print("thjs was albvumsnullable");
    if (albumsNullable == null || albumsNullable.isEmpty) {
      return Text("No albums");
    }
    for (var value in albumsNullable) {
      albums.add(value);
    }
    List<Widget> widgetList = [];
    for (Map<dynamic,dynamic> album in albums) {
      widgetList.add(
        Card(
          clipBehavior: Clip.hardEdge,
          child: InkWell(
            splashColor: Colors.blue.withAlpha(30),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => AlbumScreen(albumID: album['id'])));
            },
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: CachedNetworkImage(
                    imageUrl: "${subsonicService.getURL(null, null, null)[0]}getCoverArt${subsonicService.getURL(null, null, null)[1]}&id=${album['coverArt']}",
                    progressIndicatorBuilder: (context, url, downloadProgress) => LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                    errorWidget: (context,url,error) => IconButton(
                      onPressed: () {
                        //hier retry
                      },
                      icon: Icon(Icons.error),
                    ),
                  ),
                ),
                ListTile(
                  title: Text(album['name']),
                  subtitle: Text("Song count: ${album['songCount']}"),
                  trailing: ItemMenus(context).albumMenuList(album),
                ),
              ],
            ),
          ),
        )
      );
    }
    return SliverToBoxAdapter(child: MasonryGrid(column: (screenWidth / 175).toInt(),children: widgetList));
  }

   */