import 'package:flatter/home/item_widgets/subsonic_image.dart';
import 'package:flatter/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flatter/home/other_screens/album_screen.dart';
import 'item_menus.dart';

class AlbumGrid extends StatelessWidget {
  const AlbumGrid({super.key,required this.albumListNullable,this.overrideCrossAxisCount,required this.sliver,this.filterNotifier});
  final List<dynamic>? albumListNullable;
  final int? overrideCrossAxisCount;
  final bool sliver;
  final ValueNotifier<String>? filterNotifier;

  @override
  Widget build(BuildContext context) {
    late int crossAxisCount;
    if (overrideCrossAxisCount == null) {
      if (settingsControl.loadSetting('setGridCrossAxisSizeAutomatically') == false) {
        crossAxisCount = settingsControl.loadSetting('albumGridCrossAxisSize');
      } else {
        crossAxisCount = settingsControl.loadSetting('albumGridDefaultCrossAxisSize');
      }
    } else {
      crossAxisCount = overrideCrossAxisCount!;
    }
    List<dynamic> albumList = [];
    if (albumListNullable != null && albumListNullable?.isEmpty == false) {
      ////print(albumListNullable);
      albumList.addAll(albumListNullable!);
    } else {
      if (sliver == true) {
        return const SliverToBoxAdapter(
          child: Center(child: Text("No albums")),
        );
      } else {
        return const Center(child: Text("No albums"));
      }
    }
    if (sliver == true) {
      if (filterNotifier != null) {
        return ValueListenableBuilder(
          valueListenable: filterNotifier!,
          builder: (context,String filter,child) {
            List<dynamic> filteredAlbumList = List.from(albumList);
            if (filter.isNotEmpty) {
              filteredAlbumList.removeWhere((item) {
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
            if (filteredAlbumList.isEmpty) {
              return const SliverToBoxAdapter(child: Center(child: Text("No albums")),);
            }
            return SliverMasonryGrid.count(
              crossAxisCount: crossAxisCount!,
              childCount: filteredAlbumList.length,
              itemBuilder: (context, index) {
                Map albumOne = filteredAlbumList[index];
                return Card(
                  clipBehavior: Clip.hardEdge,
                  child: InkWell(
                    splashColor: Colors.blue.withAlpha(30),
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => AlbumScreen(albumID: albumOne['id'])));
                    },
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: SubsonicImage(prohibitLongPress: true, coverArtID: albumOne['coverArt'],type: "album")
                        ),
                        ListTile(
                          title: Text(albumOne['name']),
                          subtitle: Text(albumOne['artist']),
                          trailing: ItemMenus(context).albumMenuList(albumOne),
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
          childCount: albumList.length,
          itemBuilder: (context, index) {
            Map albumOne = albumList[index];
            return Card(
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                splashColor: Colors.blue.withAlpha(30),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => AlbumScreen(albumID: albumOne['id'])));
                },
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: SubsonicImage(prohibitLongPress: true, coverArtID: albumOne['coverArt'],type: "album")
                    ),
                    ListTile(
                      title: Text(albumOne['name']),
                      subtitle: Text(albumOne['artist']),
                      trailing: ItemMenus(context).albumMenuList(albumOne),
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
            List<dynamic> filteredAlbumList = List.from(albumList);
            if (filter.isNotEmpty) {
              filteredAlbumList.removeWhere((item) {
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
            if (filteredAlbumList.isEmpty) {
              return const SliverToBoxAdapter(child: Center(child: Text("No albums")),);
            }
            return MasonryGridView.count(
              crossAxisCount: crossAxisCount!,
              itemCount: filteredAlbumList.length,
              itemBuilder: (context, index) {
                Map albumOne = filteredAlbumList[index];
                return Card(
                  clipBehavior: Clip.hardEdge,
                  child: InkWell(
                    splashColor: Colors.blue.withAlpha(30),
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => AlbumScreen(albumID: albumOne['id'])));
                    },
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: SubsonicImage(prohibitLongPress: true, coverArtID: albumOne['coverArt'],type: "album")
                        ),
                        ListTile(
                          title: Text(albumOne['name']),
                          subtitle: Text(albumOne['artist']),
                          trailing: ItemMenus(context).albumMenuList(albumOne),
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
          itemCount: albumList.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            Map albumOne = albumList[index];
            return Card(
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                splashColor: Colors.blue.withAlpha(30),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => AlbumScreen(albumID: albumOne['id'])));
                },
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: SubsonicImage(prohibitLongPress: true, coverArtID: albumOne['coverArt'],type: "album"),
                    ),
                    ListTile(
                      title: Text(albumOne['name']),
                      subtitle: Text(albumOne['artist']),
                      trailing: ItemMenus(context).albumMenuList(albumOne),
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