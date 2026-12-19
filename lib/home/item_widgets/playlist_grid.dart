import 'package:flatter/home/item_widgets/subsonic_image.dart';
import 'package:flatter/home/other_screens/playlist_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:flatter/main.dart';
import 'package:flatter/useful_scripts.dart';
import 'item_menus.dart';

class PlaylistGrid extends StatelessWidget {
  const PlaylistGrid({super.key,required this.playlistListNullable,this.overrideCrossAxisCount,required this.sliver,this.onlyOwn,this.filterNotifier,this.playlistChangedNotifier});
  final List<dynamic>? playlistListNullable;
  final int? overrideCrossAxisCount;
  final bool sliver;
  final bool? onlyOwn;
  final ValueNotifier<String>? filterNotifier;
  final UpdateNotifier? playlistChangedNotifier;

  @override
  Widget build(BuildContext context) {
    late int crossAxisCount;
    if (overrideCrossAxisCount == null) {
      if (settingsControl.loadSetting('setGridCrossAxisSizeAutomatically') == false) {
        print("false");
        crossAxisCount = settingsControl.loadSetting('playlistGridCrossAxisSize');
      } else {
        print("true");
        crossAxisCount = settingsControl.loadSetting('playlistGridDefaultCrossAxisSize');
      }
    } else {
      crossAxisCount = overrideCrossAxisCount!;
    }

    ////print(MaterialLocalizations.of(context));
    ////print(context.widget.runtimeType);
    ////print("playlist grid 1");

    OtherScripts usefulScripts = OtherScripts();
    List<dynamic> playlistList = [];
    if (playlistListNullable != null && playlistListNullable?.isEmpty == false) {
      playlistList.addAll(playlistListNullable!);
    } else {
      if (sliver == true) {
        return const SliverToBoxAdapter(
          child: Center(child: Text("No playlists")),
        );
      } else {
        return const Center(child: Text("No playlists"));
      }
    }
    if (onlyOwn == true) {
      playlistList.removeWhere((item) {
        if (item['owner'] != databaseControl.getCurrentUsername()) {
          return true;
        }
        return false;
      });
    } else if (onlyOwn == false) {
      playlistList.removeWhere((item) {
        if (item['owner'] == databaseControl.getCurrentUsername()) {
          return true;
        }
        return false;
      });
    }
    if (playlistList.isEmpty) {
      if (sliver == true) {
        return SliverToBoxAdapter(
          child: Center(child: Text("No playlists")),
        );
      } else {
        return Center(child: Text("No playlists"));
      }
    }
    playlistList = usefulScripts.favoriteCheckAndSortPlaylistList(playlistList);
    if (sliver == true) {
      if (filterNotifier != null) {
        return ValueListenableBuilder(
          valueListenable: filterNotifier!,
          builder: (context,String filter,child) {

            ////print(MaterialLocalizations.of(context));
            ////print(context.widget.runtimeType);
            ////print("playlist grid 2");

            List<dynamic> filteredPlaylistList = List.from(playlistList);
            if (filter.isNotEmpty) {
              filteredPlaylistList.removeWhere((item) {
                if (item is Map) {
                  for (var value in item.values) {
                    if (value is String) {
                      if (value.toLowerCase().contains(filter.toLowerCase())) {
                        return false;
                      }
                    }
                  }
                }
                return true;
              });
            }
            if (filteredPlaylistList.isEmpty) {
              return const SliverToBoxAdapter(child: Center(child: Text("No playlists")),);
            }
            return SliverMasonryGrid.count(
              crossAxisCount: crossAxisCount!,
              childCount: filteredPlaylistList.length,
              itemBuilder: (context, index) {

                ////print(MaterialLocalizations.of(context));
                ////print(context.widget.runtimeType);
                ////print("playlist grid 3");

                Map item = filteredPlaylistList[index];
                if (onlyOwn == true) {
                  return Card(
                    clipBehavior: Clip.hardEdge,
                    child: InkWell(
                      splashColor: Colors.blue.withAlpha(30),
                      onTap: () {
                        ////print("playlost tapped");
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) =>
                                PlaylistScreen(playlistID: item['id'],playlistChangedNotifier: playlistChangedNotifier,)));
                      },
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'], type: "playlist",),
                          ),
                          ListTile(
                            title: Text(item['name']),
                            subtitle: Text(item['songCount'].toString()),
                            trailing: ItemMenus(context).playlistMenuList(item),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Card(
                  clipBehavior: Clip.hardEdge,
                  child: InkWell(
                    splashColor: Colors.blue.withAlpha(30),
                    onTap: () {
                      ////print("playlist tabbed");
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) =>
                              PlaylistScreen(playlistID: item['id'],playlistChangedNotifier: playlistChangedNotifier,)));
                    },
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: Builder(
                            builder: (context) {

                              ////print(MaterialLocalizations.of(context));
                              ////print(context.widget.runtimeType);
                              ////print("playlist grid 4");

                              return SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'], type: "playlist",);
                            }
                          ),
                        ),
                        ListTile(
                          title: Text(item['name']),
                          subtitle: Text("by ${item['owner']}"),
                          trailing: ItemMenus(context).playlistMenuList(item),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      } else {
        return SliverMasonryGrid.count(
          crossAxisCount: crossAxisCount!,
          childCount: playlistList.length,
          itemBuilder: (context, index) {
            Map item = playlistList[index];
            if (onlyOwn == true) {
              return Card(
                clipBehavior: Clip.hardEdge,
                child: InkWell(
                  splashColor: Colors.blue.withAlpha(30),
                  onTap: () {
                    ////print("playlost tapped");
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) =>
                            PlaylistScreen(playlistID: item['id'],playlistChangedNotifier: playlistChangedNotifier,)));
                  },
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'], type: "playlist",),
                      ),
                      ListTile(
                        title: Text(item['name']),
                        subtitle: Text(item['songCount'].toString()),
                        trailing: ItemMenus(context).playlistMenuList(item),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Card(
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                splashColor: Colors.blue.withAlpha(30),
                onTap: () {
                  ////print("playlist tabbed");
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) =>
                          PlaylistScreen(playlistID: item['id'],playlistChangedNotifier: playlistChangedNotifier,)));
                },
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'], type: "playlist",),
                    ),
                    ListTile(
                      title: Text(item['name']),
                      subtitle: Text("by ${item['owner']}"),
                      trailing: ItemMenus(context).playlistMenuList(item),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }
    } else {
      if (filterNotifier != null) {
        return ValueListenableBuilder(
          valueListenable: filterNotifier!,
          builder: (context,String filter,child) {
            List<dynamic> filteredPlaylistList = List.from(playlistList);
            if (filter.isNotEmpty) {
              filteredPlaylistList.removeWhere((item) {
                if (item is Map) {
                  for (var value in item.values) {
                    if (value is String) {
                      if (value.toLowerCase().contains(filter.toLowerCase())) {
                        return false;
                      }
                    }
                  }
                }
                return true;
              });
            }
            if (filteredPlaylistList.isEmpty) {
              return const Center(child: Text("No playlists"));
            }
            return MasonryGridView.count(
              crossAxisCount: crossAxisCount!,
              itemCount: filteredPlaylistList.length,
              itemBuilder: (context, index) {
                Map item = filteredPlaylistList[index];
                if (onlyOwn == true) {
                  return Card(
                    clipBehavior: Clip.hardEdge,
                    child: InkWell(
                      splashColor: Colors.blue.withAlpha(30),
                      onTap: () {
                        ////print("playlost tapped");
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) =>
                                PlaylistScreen(playlistID: item['id'],playlistChangedNotifier: playlistChangedNotifier,)));
                      },
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'], type: "playlist",),
                          ),
                          ListTile(
                            title: Text(item['name']),
                            subtitle: Text(item['songCount'].toString()),
                            trailing: ItemMenus(context).playlistMenuList(item),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Card(
                  clipBehavior: Clip.hardEdge,
                  child: InkWell(
                    splashColor: Colors.blue.withAlpha(30),
                    onTap: () {
                      ////print("playlist tabbed");
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) =>
                              PlaylistScreen(playlistID: item['id'],playlistChangedNotifier: playlistChangedNotifier,)));
                    },
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'], type: "playlist",),
                        ),
                        ListTile(
                          title: Text(item['name']),
                          subtitle: Text("by ${item['owner']}"),
                          trailing: ItemMenus(context).playlistMenuList(item),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      } else {
        return MasonryGridView.count(
          crossAxisCount: crossAxisCount!,
          itemCount: playlistList.length,
          itemBuilder: (context, index) {
            Map item = playlistList[index];
            if (onlyOwn == true) {
              return Card(
                clipBehavior: Clip.hardEdge,
                child: InkWell(
                  splashColor: Colors.blue.withAlpha(30),
                  onTap: () {
                    ////print("playlost tapped");
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) =>
                            PlaylistScreen(playlistID: item['id'],playlistChangedNotifier: playlistChangedNotifier,)));
                  },
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'], type: "playlist",),
                      ),
                      ListTile(
                        title: Text(item['name']),
                        subtitle: Text("${item['songCount'].toString()} tracks"),
                        trailing: ItemMenus(context).playlistMenuList(item),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Card(
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                splashColor: Colors.blue.withAlpha(30),
                onTap: () {
                  ////print("playlist tabbed");
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) =>
                          PlaylistScreen(playlistID: item['id'],playlistChangedNotifier: playlistChangedNotifier,)));
                },
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'], type: "playlist",),
                    ),
                    ListTile(
                      title: Text(item['name']),
                      subtitle: Text("by ${item['owner']}"),
                      trailing: ItemMenus(context).playlistMenuList(item),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }
    }
  }
}