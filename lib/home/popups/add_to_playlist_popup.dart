import 'dart:developer';

import 'package:flatter/home/item_widgets/search_string_filter_widget.dart';
import 'package:flatter/home/popups/edit_playlist_popup.dart';
import 'package:flatter/main.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:intrinsic_size_builder/intrinsic_size_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class AddToPlaylistPopup {
  static void showAddToPlaylistPopup(BuildContext context,List<String> songIDs) {
    OtherScripts usefulScripts = OtherScripts();
    bool skipDuplicates = settingsControl.loadSetting('addToPlaylistsSkipDuplicates');
    bool selectMultiple = settingsControl.loadSetting('addToPlaylistSelectMultiple');
    ValueNotifier<String> filterNotifier = ValueNotifier("");
    List<dynamic>? playlistList;
    Map<dynamic,bool> selectedPlaylistsMap = {};
    ScrollController mainScrollController = ScrollController();
    ScrollController horizontalScrollController = ScrollController();
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context,setState) {

            void updatePlaylists(List<String> playlistIDs) async {
              Navigator.of(context).pop();
              for (String playlistID in playlistIDs) {
                if (skipDuplicates == true) {
                  List<String> songIDsCopy = new List.from(songIDs);
                  Map playlistInfo = await subsonicService.getPlaylistDetails(playlistID);
                  songIDsCopy.removeWhere((String songID) {
                    List<dynamic>? entries = playlistInfo['entry'];
                    for (Map entry in entries ?? []) {
                      if (entry['id'] == songID) {
                        return true;
                      }
                    }
                    return false;
                  });
                  subsonicService.updatePlaylist(playlistID, null, null, null, songIDsCopy, null);
                } else {
                  subsonicService.updatePlaylist(playlistID, null, null, null, songIDs, null);
                }
              }
            }

            List<Widget> widgetList = [
              ListTile(
                title: const Text("Skip duplicates"),
                trailing: Switch(
                  value: skipDuplicates,
                  onChanged: (bool value) {
                    settingsControl.changeSetting('addToPlaylistsSkipDuplicates', value);
                    setState(() {
                      skipDuplicates = value;
                    });
                  },
                ),
              ),
              ListTile(
                title: const Text("Select multiple"),
                trailing: Switch(
                  value: selectMultiple,
                  onChanged: (bool value) {
                    settingsControl.changeSetting('addToPlaylistSelectMultiple', value);
                    setState(() {
                      selectMultiple = value;
                    });
                  },
                ),
              ),
            ];
            List<Widget> widgetListCopy = new List.from(widgetList);

            return AlertDialog(
              constraints: BoxConstraints(maxWidth: 560),
              title: const Text("Add to playlist(s)"),
              content: SizedBox(
                width: double.maxFinite,
                height: double.maxFinite,
                child: IntrinsicSizeBuilder(
                  subject: Column(
                    children: widgetList,
                  ),
                  builder: (context,Size subjectSize,Widget subject) {
                    return LayoutBuilder(
                      builder: (context,BoxConstraints constraints) {
                        if (subjectSize.height > (constraints.maxHeight / 2.5)) {//removes the options widgets completely. is for opening the keyboard on small devices. would be a problem if your device is so small, that this is always true. but whose device is so small/makes his window so small. TODO: i should set a minimum window size tho, to prevent this
                          widgetList.clear();
                          widgetListCopy.clear();
                        } else if (subjectSize.height > (constraints.maxHeight / 3)) {//to make it a horizontal scroll widget if the screen is small, to make the playlist list bigger to make it more usable
                          for (Widget listTile in widgetListCopy) {
                            widgetListCopy.insert(
                              0,
                              SizedBox(
                                width: (subjectSize.width) * 1.2,
                                child: listTile,
                              ),
                            );
                            widgetListCopy.remove(listTile);
                          }
                          widgetListCopy = List.from(widgetListCopy.reversed);
                          widgetList.clear();
                        }
                        return Stack(
                          children: [
                            Column(
                              children: widgetList + [
                                if (widgetList.isEmpty) AnimatedSize(
                                  duration: Duration(milliseconds: 200),//TODO:pluspunkte wenn du das so hinbekommst wie im queue screen
                                  child: Scrollbar(
                                    thumbVisibility: true,
                                    controller: horizontalScrollController,
                                    child: SingleChildScrollView(
                                      controller: horizontalScrollController,
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: widgetListCopy,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: FutureBuilder(
                                    future: subsonicService.getPlaylists(),
                                    builder: (BuildContext context,asyncSnapshot) {
                                      if (asyncSnapshot.hasData || playlistList != null) {
                                        if (asyncSnapshot.data != null) {
                                          playlistList = usefulScripts.favoriteCheckAndSortPlaylistList(asyncSnapshot.data!);
                                        } else {
                                          playlistList = [];
                                        }
                                        if (playlistList != null) {
                                          if (playlistList!.isNotEmpty) {
                                            String owner = databaseControl.getCurrentUsername();
                                            playlistList!.removeWhere((item) {
                                              if (item['owner'] == owner) {
                                                return false;
                                              }
                                              return true;
                                            });
                                            return Column(
                                              children: [
                                                SearchStringFilterWidget(filterNotifier: filterNotifier),
                                                ValueListenableBuilder(
                                                    valueListenable: filterNotifier,
                                                    builder: (context, String filter, child) {
                                                      List<dynamic> filteredPlaylistList = List.from(playlistList!);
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
                                                        return Center(child: Text("No playlists"));
                                                      }
                                                      return Expanded(
                                                        child: Scrollbar(
                                                          thumbVisibility: true,
                                                          controller: mainScrollController,
                                                          child: ListView.builder(
                                                            controller: mainScrollController,
                                                            itemCount: filteredPlaylistList.length,
                                                            itemBuilder: (BuildContext context,int index) {
                                                              String publicStatus = "private";
                                                              if (filteredPlaylistList[index]['public'] == true) {
                                                                publicStatus = "public";
                                                              }
                                                              if (selectMultiple == false) {
                                                                return ListTile(
                                                                  title: Text(filteredPlaylistList[index]['name']),
                                                                  subtitle: Text("${filteredPlaylistList[index]['songCount']} | $publicStatus"),
                                                                  onTap: () {
                                                                    updatePlaylists([filteredPlaylistList[index]['id']]);
                                                                  },
                                                                );
                                                              } else {
                                                                return ListTile(
                                                                  title: Text(filteredPlaylistList[index]['name']),
                                                                  subtitle: Text("${filteredPlaylistList[index]['songCount']} | $publicStatus"),
                                                                  trailing: Checkbox(
                                                                    value: selectedPlaylistsMap[filteredPlaylistList[index]['id']] ?? false,
                                                                    onChanged: (bool? value) {
                                                                      setState(() {
                                                                        value ??= false;
                                                                        selectedPlaylistsMap[filteredPlaylistList[index]['id']] = value!;
                                                                      });
                                                                    },
                                                                  ),
                                                                );
                                                              }
                                                            },
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                )
                                              ],
                                            );
                                          } else {
                                            return const Text("No playlists, create a new one");
                                          }
                                        } else {
                                          return Text("No playlists, create a new one");
                                        }
                                      } else if (asyncSnapshot.hasError) {
                                        return const Text("Error");
                                      } else {
                                        return LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            if (selectMultiple == false) Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: FloatingActionButton(
                                  child: const Icon(Icons.add),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    EditPlaylistPopup.showEditPlaylistPopUp(context, true, null, null, null, null, songIDs);
                                  },
                                ),
                              ),
                            ),
                            if (selectMultiple == true) Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: FloatingActionButton(
                                  child: const Icon(Icons.check),
                                  onPressed: () {
                                    List<String> playlistIDs = [];
                                    selectedPlaylistsMap.forEach((key,value) {
                                      if (value == true) {
                                        playlistIDs.add(key);
                                      }
                                    });
                                    updatePlaylists(playlistIDs);
                                  },
                                ),
                              ),
                            ),
                          ],
                        );
                      }
                    );
                  }
                ),
              ),
            );
          }
        );
      }
    );
  }
}