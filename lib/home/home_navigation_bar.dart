import 'package:flatter/home/library_screen/library_screen.dart';
import 'package:flatter/home/library_screen/library_screen_ViewModel.dart';
import 'package:flatter/home/player_screen/player_screen.dart';
import 'package:flatter/home/popups/first_start_popup.dart';
import 'package:flatter/home/queue_screen/queue_screen.dart';
import 'package:flatter/home/search_screen/search_screen.dart';
import 'package:flatter/main.dart';
import 'package:flatter/home/settings_screen/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_screen/settings_screen_ViewModel.dart';

class HomeNavigationBar extends StatefulWidget {
  const HomeNavigationBar({super.key});

  @override
  State<HomeNavigationBar> createState() => _HomeNavigationBarState();
}

class _HomeNavigationBarState extends State<HomeNavigationBar> {
  int currentPageIndex = settingsControl.loadSetting('startTab');
  final LibraryScreenViewModel libraryScreenViewModel = LibraryScreenViewModel();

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
    if (currentPageIndex <= -1) {
      currentPageIndex = settingsControl.loadSetting('lastTab');
    } else if (currentPageIndex == 3) {
      currentPageIndex = 0;
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => SearchScreen()));
    } else if (currentPageIndex > 3) {
      currentPageIndex = 1;
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => SettingsScreen(viewModel: SettingsScreenViewmodel())));
    }
    //print(MaterialLocalizations.of(context));
//print(context.widget.runtimeType);
    //print("home navigation bar");
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          if (currentPageIndex == index) {
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => SearchScreen()));
            return;//vlt, wenn man das von nem anderen fenster aus macht so machen, dass man nicht den tab wechselt
          }
          setState(() {
            if (currentPageIndex <= 2) {
              currentPageIndex = index;
            }
            settingsControl.changeSetting('lastTab', index);
          });
        },
        selectedIndex: currentPageIndex,
        destinations: [
          NavigationDestination(icon: Icon(Icons.library_music), label: 'Library',),
          NavigationDestination(icon: Icon(Icons.music_note), label: 'Player'),
          NavigationDestination(icon: Icon(Icons.queue_music), label: 'Queue'),
        ],
      ),
      body: [
        LibraryScreen(viewModel: libraryScreenViewModel,),
        const PlayerScreen(),
        const QueueScreen(),
      ][currentPageIndex],
      /*
      body: IndexedStack(
        index: currentPageIndex,
        children: <Widget>[
          LibraryScreen(viewModel: libraryScreenViewModel,),
          PlayerScreen(),
          QueueScreen(),
        ],
      ),

       */
    );
  }
}