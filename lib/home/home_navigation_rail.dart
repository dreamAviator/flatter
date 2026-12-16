import 'package:flatter/home/library_screen/library_screen_ViewModel.dart';
import 'package:flatter/home/player_screen/player_screen.dart';
import 'package:flatter/home/popups/first_start_popup.dart';
import 'package:flatter/home/queue_screen/queue_screen.dart';
import 'package:flatter/home/search_screen/search_screen.dart';
import 'package:flatter/main.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_screen/settings_screen.dart';
import 'settings_screen/settings_screen_ViewModel.dart';
import 'library_screen/library_screen.dart';

class HomeNavigationRail extends StatefulWidget {
  const HomeNavigationRail({super.key});

  @override
  State<HomeNavigationRail> createState() => _HomeNavigationRailState();
}

class _HomeNavigationRailState extends State<HomeNavigationRail> {
  int currentPageIndex = settingsControl.loadSetting('startTab');
  final LibraryScreenViewModel libraryScreenViewModel = LibraryScreenViewModel();
  final SettingsScreenViewmodel settingsScreenViewmodel = SettingsScreenViewmodel();

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    settingsControl.changeSetting('artistGridDefaultCrossAxisSize', (screenSize.width / 175).toInt());
    settingsControl.changeSetting('albumGridDefaultCrossAxisSize', (screenSize.width / 175).toInt());
    settingsControl.changeSetting('playlistGridDefaultCrossAxisSize', (screenSize.width / 175).toInt());
    if (settingsControl.loadSetting('firstStart') == true) {
      settingsControl.changeSetting('artistGridCrossAxisSize', (screenSize.width / 175).toInt());
      settingsControl.changeSetting('albumGridCrossAxisSize', (screenSize.width / 175).toInt());
      settingsControl.changeSetting('playlisttGridCrossAxisSize', (screenSize.width / 175).toInt());
      Future.delayed(Duration.zero, () => FirstStartPopup.showFirstStartPopup(context));
    }
    if (currentPageIndex == -1) {
      currentPageIndex = settingsControl.loadSetting('lastTab');
    }
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            onDestinationSelected: (int index) {
              setState(() {
                currentPageIndex = index;
                settingsControl.changeSetting('lastTab', index);
              });
            },
            selectedIndex: currentPageIndex,
            destinations: [
              NavigationRailDestination(icon: Icon(Icons.library_music), label: Text('Library')),
              NavigationRailDestination(icon: Icon(Icons.music_note), label: Text('Player')),
              NavigationRailDestination(icon: Icon(Icons.queue_music), label: Text('Queue')),
              NavigationRailDestination(icon: Icon(Icons.search), label: Text("")),//works tho lol
              NavigationRailDestination(icon: Icon(Icons.settings), label: Text("")),//looks nice xD
            ],
            groupAlignment: -1,//in den einstellungen festlegen
            labelType: NavigationRailLabelType.all,
            //extended: true,das ding extendable machen (dazu musst du noch was anderes umstellen, sonst gibt es einen fehler
          ),
          const VerticalDivider(),
          Expanded(
            child: [
              LibraryScreen(viewModel: libraryScreenViewModel),
              const PlayerScreen(),
              const QueueScreen(),
              const SearchScreen(),
              SettingsScreen(viewModel: settingsScreenViewmodel),
              ][currentPageIndex],
            /*
            child: IndexedStack(
              index: currentPageIndex,
              children: [
                LibraryScreen(viewModel: libraryScreenViewModel),
                PlayerScreen(),
                QueueScreen(),
                SearchScreen(),
                SettingsScreen(viewModel: settingsScreenViewmodel),
              ],
            ),

             */
          ),
        ],
      ),
    );
  }
}