import 'package:flatter/Services/subsonic_service.dart';
import 'package:flatter/home/item_widgets/artist_grid.dart';
import 'package:flatter/home/item_widgets/search_string_filter_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intrinsic_size_builder/intrinsic_size_builder.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'package:flatter/useful_scripts.dart';

class ArtistsTab extends StatefulWidget {
  const ArtistsTab({super.key});

  @override
  State<ArtistsTab> createState() => _ArtistsTabState();
}

class _ArtistsTabState extends State<ArtistsTab> {
  bool onlyFavorites = false;
  final SubsonicService subsonicService = SubsonicService();
  late Future<List> artists;

  @override
  void initState() {
    super.initState();
    artists = getArtists();
  }

  /*
  Widget buildListView(List<dynamic> items,BuildContext context,double screenWidth) {
    List<Widget> outerWidgetList = [];
    List<Widget> innerWidgetList = [];
    ////print(items.length);
    int index = 0;
    ////print(items);
    ////print("this was items");
    while (index < items.length) {
      outerWidgetList.add(Text(items[index]['name']));
      outerWidgetList.add(Divider());
      for (Map item in items[index]['artist']) {
        innerWidgetList.add(
          Card(
            clipBehavior: Clip.hardEdge,
            child: InkWell(
              splashColor: Colors.blue.withAlpha(30),
              onTap: () {
                debug////print('Card tapped.');
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => ArtistScreen(artistID: item['id'])));
              },
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: CachedNetworkImage(
                      imageUrl: "${subsonicService.getURL(null, null, null)[0]}getCoverArt${subsonicService.getURL(null, null, null)[1]}&id=${item['coverArt']}",
                      progressIndicatorBuilder: (context, url, downloadProgress) =>
                          LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
                      errorWidget: (context, url, error) => IconButton(
                        onPressed: () {
                          //hier retry
                        },
                        icon: Icon(Icons.error),
                      ),
                    ),
                  ),
                  Text(item['name']),
                  Text(item['id']),
                ],
              ),
            ),
          ),
        );
      }
      outerWidgetList.add(MasonryGrid(column: (screenWidth / 175).toInt(),children: new List.from(innerWidgetList),),);
      innerWidgetList.clear();//irgendwie wird das masonry grid dadurch unsichtbar klein
      index = index + 1;
    }
    ////print(outerWidgetList);
    return Expanded(child: SingleChildScrollView(child: Column(children: outerWidgetList,)));
  }

   */

  Future<List> getArtists() async {
    List<dynamic> artistMapList = [];
    if (onlyFavorites == true) {
      Map<dynamic,dynamic> starred = await subsonicService.getStarred();
      print(starred);
      print(starred['artist']);
      artistMapList = starred['artist'];
    } else {
      artistMapList = await subsonicService.getArtists();
    }
    return artistMapList;
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final ValueNotifier<String> filterNotifier = ValueNotifier('');
    return IntrinsicSizeBuilder(
      subject: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: FilterChip(
              label: Text("Favorites"),
              selected: onlyFavorites,
              onSelected: (bool selected) {
                setState(() {
                  onlyFavorites = selected;
                  artists = getArtists();
                });
              },
            ),
          ),
          Expanded(child: SearchStringFilterWidget(filterNotifier: filterNotifier)),
        ],
      ),
      builder: (context, subjectSize,subject) {
        return CustomScrollView(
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
            FutureBuilder(
              future: artists,
              builder: (context, asyncSnapshot) {
                if (asyncSnapshot.hasData && asyncSnapshot.connectionState == ConnectionState.done) {
                  return ArtistGrid(artistListNullable: asyncSnapshot.data,sliver: true, filterNotifier: filterNotifier,withIndexesGiven: onlyFavorites.opposite);
                } else if (asyncSnapshot.hasError && asyncSnapshot.connectionState == ConnectionState.done) {
                  return SliverToBoxAdapter(child: Text("Error"),);
                } else {
                  return SliverToBoxAdapter(child: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),);
                }
              }
            ),//noch schauen wie ich die index buchstaben einfügen kann
          ],
        );
      }
    );
  }
}