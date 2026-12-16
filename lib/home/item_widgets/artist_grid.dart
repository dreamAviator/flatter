import 'package:flatter/home/item_widgets/subsonic_image.dart';
import 'package:flatter/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flatter/home/other_screens/artist_screen.dart';
import 'item_menus.dart';

class ArtistGrid extends StatelessWidget {
  const ArtistGrid({super.key,required this.artistListNullable,this.overrideCrossAxisCount,required this.sliver,this.filterNotifier,required this.withIndexesGiven});
  final List<dynamic>? artistListNullable;
  final int? overrideCrossAxisCount;
  final bool sliver;
  final ValueNotifier<String>? filterNotifier;
  final bool withIndexesGiven;

  @override
  Widget build(BuildContext context) {
    late int crossAxisCount;
    if (overrideCrossAxisCount == null) {
      if (settingsControl.loadSetting('setGridCrossAxisSizeAutomatically') == false) {
        crossAxisCount = settingsControl.loadSetting('artistGridCrossAxisSize');
      } else {
        crossAxisCount = settingsControl.loadSetting('artistGridDefaultCrossAxisSize');
      }
    } else {
      crossAxisCount = overrideCrossAxisCount!;
    }
    List<dynamic> artistList = [];
    if (artistListNullable != null && artistListNullable?.isEmpty == false) {
      if (withIndexesGiven == true) {
        for (Map index in artistListNullable!) {
          artistList.addAll(index['artist']);
        }
      } else {
        artistList.addAll(artistListNullable!);
      }
    } else {
      if (sliver == true) {
        return const SliverToBoxAdapter(
          child: Center(child: Text("No artists")),
        );
      } else {
        return const Center(child: Text("No artists"));
      }
    }
    if (sliver == true) {
      if (filterNotifier != null) {
        return ValueListenableBuilder(
          valueListenable: filterNotifier!,
          builder: (context,String filter,child) {
            List<dynamic> filteredArtistList = List.from(artistList);
            if (filter.isNotEmpty) {
              filteredArtistList.removeWhere((item) {
                if (item is Map) {
                  if (item['name'] is String) {
                    if (item['name'].toLowerCase().contains(filter.toLowerCase())) {
                      return false;
                    }
                  }
                }
                return true;
              });
            }
            if (filteredArtistList.isEmpty) {
              return const SliverToBoxAdapter(child: Center(child: Text("No artists")),);
            }
            return SliverMasonryGrid.count(
              crossAxisCount: crossAxisCount!,
              childCount: filteredArtistList.length,
              itemBuilder: (context, index) {
                Map item = filteredArtistList[index];
                ////print(item);
                ////print("this was the item");
                return Card(
                  clipBehavior: Clip.hardEdge,
                  child: InkWell(
                    splashColor: Colors.blue.withAlpha(30),
                    onTap: () {
                      //debugPrint('Card tapped.');
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => ArtistScreen(artistID: item['id'])));
                    },
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'],type: "artist",),
                        ),
                        ListTile(
                          title: Text((item['name'])),
                          trailing: ItemMenus(context).artistMenuList(item),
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
          childCount: artistList.length,
          itemBuilder: (context, index) {
            Map item = artistList[index];
            return Card(
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                splashColor: Colors.blue.withAlpha(30),
                onTap: () {
                  //debugPrint('Card tapped.');
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => ArtistScreen(artistID: item['id'])));
                },
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'],type: "artist",),
                    ),
                    Text(item['name']),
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
            List<dynamic> filteredArtistList = List.from(artistList);
            if (filter.isNotEmpty) {
              filteredArtistList.removeWhere((item) {
                if (item is Map) {
                  if (item['name'] is String) {
                    if (item['name'].toLowerCase().contains(filter.toLowerCase())) {
                      return false;
                    }
                  }
                }
                return true;
              });
            }
            if (filteredArtistList.isEmpty) {
              return const Center(child: Text("No artists"));
            }
            return MasonryGridView.count(
              crossAxisCount: crossAxisCount!,
              itemCount: filteredArtistList.length,
              itemBuilder: (context, index) {
                Map item = filteredArtistList[index];
                return Card(
                  clipBehavior: Clip.hardEdge,
                  child: InkWell(
                    splashColor: Colors.blue.withAlpha(30),
                    onTap: () {
                      //debugPrint('Card tapped.');
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => ArtistScreen(artistID: item['id'])));
                    },
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'],type: "artist",),
                        ),
                        Text(item['name']),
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
          itemCount: artistList.length,
          itemBuilder: (context, index) {
            Map item = artistList[index];
            return Card(
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                splashColor: Colors.blue.withAlpha(30),
                onTap: () {
                  //debugPrint('Card tapped.');
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => ArtistScreen(artistID: item['id'])));
                },
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: SubsonicImage(prohibitLongPress: true, coverArtID: item['coverArt'],type: "artist",),
                    ),
                    Text(item['name']),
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