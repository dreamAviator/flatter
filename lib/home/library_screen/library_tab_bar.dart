import 'package:flatter/home/library_screen/tabs/albums_tab/albums_tab.dart';
import 'package:flatter/home/library_screen/tabs/albums_tab/albums_tab_ViewModel.dart';
import 'package:flatter/home/library_screen/tabs/artists_tab/artists_tab.dart';
import 'package:flatter/home/library_screen/tabs/artists_tab/artists_tab_ViewModel.dart';
import 'package:flatter/home/library_screen/tabs/playlists_tab/playlists_tab.dart';
import 'package:flatter/home/library_screen/tabs/playlists_tab/playlists_tab_ViewModel.dart';
import 'package:flatter/home/library_screen/tabs/songs_tab/songs_tab.dart';
import 'package:flatter/home/library_screen/tabs/songs_tab/songs_tab_viewModel.dart';
import 'package:flatter/home/other_widgets/loading_indicator_widget.dart';
import 'package:flatter/home/search_screen/search_screen.dart';
import 'package:flatter/main.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flatter/home/settings_screen/settings_screen.dart';
import 'package:flatter/home/settings_screen/settings_screen_ViewModel.dart';

class LibraryTabBar extends StatelessWidget {
  const LibraryTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    ValueNotifier<bool> postFrameNotifier = ValueNotifier(false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print("value set to true");
      postFrameNotifier.value = true;
    });

    int startTab = settingsControl.settingsMap['libraryTab'];
    if (startTab == -1) {
      startTab = settingsControl.settingsMap['lastLibraryTab'];
    }
//    final FoldersTabViewModel foldersTabViewModel = FoldersTabViewModel();
  //du brauchst noch einen tab nur zum suchen hier in dem man nach allem suchen kann//entweder macht das der suchen tab schon, oder ich weiß aktuell nicht was ich hier gemeint habe
    final PlaylistsTabViewModel playlistsTabViewModel = PlaylistsTabViewModel();
    final SongsTabViewModel songsTabViewModel = SongsTabViewModel();
    final AlbumsTabViewModel albumsTabViewModel = AlbumsTabViewModel();
    final ArtistsTabViewModel artistsTabViewModel = ArtistsTabViewModel();
    ////print(MaterialLocalizations.of(context));
////print(context.widget.runtimeType);
    ////print("tab bar");
    return DefaultTabController(
      initialIndex: startTab,
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Library"),
          actions: [//im offline/local folder mode noch einen sync button
            ValueListenableBuilder(
              valueListenable: postFrameNotifier,
              builder: (context, value, child) {
                return LoadingIndicatorWidget(postFrame: value,);
              }
            ),
            if (settingsControl.loadSetting('landscapeMode') == false) IconButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => SettingsScreen(viewModel: SettingsScreenViewmodel())));
              },
              icon: Icon(Icons.settings)
            ),
            if (settingsControl.loadSetting('landscapeMode') == false) IconButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => SearchScreen()));
              },
              icon: Icon(Icons.search),
            )
          ],
          bottom: TabBar(
            tabs: const [
              //Tab(icon: Icon(Icons.folder_copy),),
              Tab(icon: Icon(Icons.queue_music),),
              Tab(icon: Icon(Icons.music_note),),
              Tab(icon: Icon(Icons.album),),
              Tab(icon: Icon(Icons.person),),
            ],
            onTap: (index) {
              settingsControl.changeSetting('lastLibraryTab', index);
            },
          ),
        ),
        body: TabBarView(
          children: [
            //FoldersTab(viewModel: foldersTabViewModel),
            PlaylistsTab(viewModel: playlistsTabViewModel),
            SongsTab(viewModel: songsTabViewModel),
            AlbumsTab(viewModel: albumsTabViewModel),
            ArtistsTab(viewModel: artistsTabViewModel),
          ],
        ),
      ),

    );
  }
}