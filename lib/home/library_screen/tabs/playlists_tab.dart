import 'dart:developer';

import 'package:flatter/home/popups/edit_playlist_popup.dart';
import 'package:flatter/home/item_widgets/playlist_grid.dart';
import 'package:flatter/home/item_widgets/search_string_filter_widget.dart';
import 'package:flatter/main.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intrinsic_size_builder/intrinsic_size_builder.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';


class PlaylistsTab extends StatefulWidget {
  const PlaylistsTab({super.key});

  @override
  State<PlaylistsTab> createState() => _PlaylistsTabState();
}

class _PlaylistsTabState extends State<PlaylistsTab> {
  late Future<List> playlists;

  @override
  void initState() {
    super.initState();
    playlists = getPlaylists();
  }

  Future<List> getPlaylists() {
    return subsonicService.getPlaylists();
  }

  /*
  Widget buildListView(List<dynamic> items,BuildContext context,double screenWidth) {
    List<Widget> widgetList = [];
    List<Widget> widgetListTwo = [];
    int index = 0;
    while (index < items.length) {
      Map playlist = items[index];
      if (playlist['owner'] == databaseControl.getCurrentUsername()) {
        widgetList.add(
          Card(
            clipBehavior: Clip.hardEdge,
            child: InkWell(
              splashColor: Colors.blue.withAlpha(30),
              onTap: () {
                ////print("playlost tapped");
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) =>
                        PlaylistScreen(playlistID: playlist['id'])));
              },
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: CachedNetworkImage(
                      imageUrl: "${subsonicService.getURL(
                          null, null, null)[0]}getCoverArt${subsonicService
                          .getURL(
                          null, null, null)[1]}&id=${playlist['coverArt']}",
                      progressIndicatorBuilder: (context, url,
                          downloadProgress) =>
                          LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                      errorWidget: (context, url, error) =>
                          IconButton(
                            onPressed: () {
                              //hier retry
                            },
                            icon: Icon(Icons.error),
                          ),
                    ),
                  ),
                  ListTile(
                    title: Text(playlist['name']),
                    subtitle: Text(playlist['songCount'].toString()),
                    trailing: ItemMenus(context).playlistMenuList(playlist),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      index = index + 1;
    }
    index = 0;
    while (index < items.length) {
      Map playlist = items[index];
      if (playlist['owner'] != databaseControl.getCurrentUsername()) {
        widgetListTwo.add(
          Card(
            clipBehavior: Clip.hardEdge,
            child: InkWell(
              splashColor: Colors.blue.withAlpha(30),
              onTap: () {
                ////print("playlist tabbed");
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) =>
                        PlaylistScreen(playlistID: playlist['id'])));
              },
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: CachedNetworkImage(
                      imageUrl: "${subsonicService.getURL(
                          null, null, null)[0]}getCoverArt${subsonicService
                          .getURL(
                          null, null, null)[1]}&id=${playlist['coverArt']}",
                      progressIndicatorBuilder: (context, url,
                          downloadProgress) =>
                          LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                      errorWidget: (context, url, error) =>
                          IconButton(
                            onPressed: () {
                              //hier retry
                            },
                            icon: Icon(Icons.error),
                          ),
                    ),
                  ),
                  ListTile(
                    title: Text(playlist['name']),
                    subtitle: Text(playlist['owner']),
                    trailing: ItemMenus(context).playlistMenuList(playlist),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      index = index + 1;
    }
    return Expanded(child: SingleChildScrollView(child: Column(
      children: [
        MasonryGrid(column: (screenWidth / 175).toInt(),children: widgetList,),
        Divider(),
        Text("Public"),
        MasonryGrid(column: (screenWidth / 175).toInt(),children: widgetListTwo,),
      ],
    )));
  }
  */

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<String> filterNotifier = ValueNotifier('');
    final UpdateNotifier playlistChangedNotifier = UpdateNotifier();
    ////print(MaterialLocalizations.of(context));
////print(context.widget.runtimeType);
    ////print("playlist tab 1");
    return Stack(
      children:[
        IntrinsicSizeBuilder(
          subject: SearchStringFilterWidget(filterNotifier: filterNotifier),
          builder: (context, subjectSize,subject) {
            ////print(MaterialLocalizations.of(context));
////print(context.widget.runtimeType);
            ////print("playlist tab 2");
            return CustomScrollView(//idk warum ich zwei futurebuilder hier nehme
              slivers: [
                SliverAppBar(
                  primary: false,
                  floating: true,
                  snap: true,
                  expandedHeight: subjectSize.height,
                  flexibleSpace: ClipRect(
                    child: subject,
                  ),
                  /*
                  flexibleSpace: LayoutBuilder(
                    builder: (context, constraints) {
                      bool visible = true;
                      ////print(constraints.maxHeight);
                      ////print(subjectSize.height);
                      if (constraints.heightConstraints().maxHeight < subjectSize.height) {
                        visible = false;
                      }
                      return Visibility(visible: visible,child: subject);
                    },
                  ),
                  */
                ),
                ListenableBuilder(
                  listenable: playlistChangedNotifier,
                  builder: (context, child) {
                    if (playlistChangedNotifier.setState == true) {
                      playlists = getPlaylists();
                    }
                    return FutureBuilder(
                      future: playlists,
                      builder: (context, asyncSnapshot) {
                        if (asyncSnapshot.hasData && asyncSnapshot.connectionState == ConnectionState.done) {
                          return const SliverToBoxAdapter(child: Text("Own"),);
                        } else if (asyncSnapshot.hasError) {
                          return SliverToBoxAdapter(child: Text("Error"),);
                        } else {
                          return SliverToBoxAdapter(child: SizedBox.shrink());
                        }
                      }
                    );
                  }
                ),
                ListenableBuilder(
                  listenable: playlistChangedNotifier,
                  builder: (context, child) {
                    if (playlistChangedNotifier.setState == true) {
                      playlists = getPlaylists();
                    }
                    ////print(MaterialLocalizations.of(context));
////print(context.widget.runtimeType);
                    ////print("playlist tab 3");
                    return FutureBuilder(
                      future: playlists,
                      builder: (context, asyncSnapshot) {
                        if (asyncSnapshot.hasData && asyncSnapshot.connectionState == ConnectionState.done) {
                          return PlaylistGrid(playlistListNullable: asyncSnapshot.data,sliver: true,onlyOwn: true,filterNotifier: filterNotifier,playlistChangedNotifier: playlistChangedNotifier,);
                        } else if (asyncSnapshot.hasError) {
                          return SliverToBoxAdapter(child: Text("Error"),);
                        } else {
                          return SliverToBoxAdapter(child: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),);
                        }
                      }
                    );
                  }
                ),
                ListenableBuilder(
                  listenable: playlistChangedNotifier,
                  builder: (context, child) {
                    if (playlistChangedNotifier.setState == true) {
                      playlists = getPlaylists();
                    }
                    return FutureBuilder(
                      future: playlists,
                      builder: (context, asyncSnapshot) {
                        if (asyncSnapshot.hasData && asyncSnapshot.connectionState == ConnectionState.done) {
                          return const SliverToBoxAdapter(child: Text("Shared with you"),);
                        } else if (asyncSnapshot.hasError) {
                          return SliverToBoxAdapter(child: Text("Error"),);
                        } else {
                          return SliverToBoxAdapter(child: SizedBox.shrink());
                        }
                      }
                    );
                  }
                ),
                ListenableBuilder(
                  listenable: playlistChangedNotifier,
                  builder: (context, child) {
                    if (playlistChangedNotifier.setState == true) {
                      playlists = getPlaylists();
                    }
                    return FutureBuilder(
                      future: playlists,
                      builder: (context, asyncSnapshot) {
                        if (asyncSnapshot.hasData && asyncSnapshot.connectionState == ConnectionState.done) {
                          return PlaylistGrid(playlistListNullable: asyncSnapshot.data,sliver: true,onlyOwn: false,filterNotifier: filterNotifier,playlistChangedNotifier: playlistChangedNotifier,);
                        } else if (asyncSnapshot.hasError) {
                          return SliverToBoxAdapter(child: Text("Error"),);
                        } else {
                          return SliverToBoxAdapter(child: SizedBox.shrink());
                        }
                      }
                    );
                  }
                ),
              ],
            );
          }
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () {
                EditPlaylistPopup.showEditPlaylistPopUp(context, true, null, null, null, null, null,playlistChangedNotifier);
              },
            ),
          ),
        ),
      ],
    );
  }
}