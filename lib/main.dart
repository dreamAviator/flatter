import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flatter/Services/subsonic_service.dart';
import 'package:flatter/home/home_navigation_bar.dart';
import 'package:flatter/home/home_navigation_rail.dart';
import 'package:flatter/player_related/player_controls.dart';
import 'package:flatter/storage/database/database_controller.dart';
import 'package:flatter/storage/settings_controller.dart';
import 'package:flatter/storage/paths.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:simple_secure_storage/simple_secure_storage.dart';

late final PlayerControls playerControl;
//DirectoryManager directoryControl = DirectoryManager();
//SafUtil safutil = SafUtil();
final SubsonicService subsonicService = SubsonicService();
final themeUpdateNotifier = UpdateNotifier();
late DatabaseController databaseControl;
late SettingsController settingsControl;
late PathProvider pathProvider;
late final AudioSession session;
late final DefaultCacheManager cacheManager;
late final PackageInfo packageInfo;
late final String appVersionNumber;
late final String appBuildNumber;
late final String? appInstallerStore;
late final CachedSimpleSecureStorage cachedSimpleSecureStorage;



void main() async {
  pathProvider = PathProvider();
  databaseControl = DatabaseController();
  settingsControl = SettingsController();
  await pathProvider.initialize();
  await databaseControl.initialize();
  await settingsControl.initialize();
  cacheManager = DefaultCacheManager(
    stalePeriod: Duration(seconds: settingsControl.loadSetting('cacheStalePeriod')),
    //TODO:getCacheSize für einstellung kommt in neuerer version (das dann in den einstellungen auch anzeigen)
    //limit by size (neue version schon geholt
  );
  playerControl = await AudioService.init(
    builder: () => PlayerControls(),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'me.dreamaviator.flutter.channel.audio',
      androidNotificationChannelName: 'flatter Music Playback',
      androidNotificationIcon:"drawable/ic_notification"
    ),
  );
  session = await AudioSession.instance;
  await session.configure(AudioSessionConfiguration.music());
  WidgetsFlutterBinding.ensureInitialized();
  packageInfo = await PackageInfo.fromPlatform();
  appVersionNumber = packageInfo.version;
  appBuildNumber = packageInfo.buildNumber;
  appInstallerStore = packageInfo.installerStore;
  //CachedNetworkImage.logLevel = CacheManagerLogLevel.verbose;
  cachedSimpleSecureStorage = await CachedSimpleSecureStorage.getInstance(InitializationOptions(appName: "flatter",prefix: "flatter_"));
  settingsControl.changeSetting('appVersion', appVersionNumber);
  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    return ListenableBuilder(
      listenable: themeUpdateNotifier,
      builder: (context, child) {
        return DynamicColorBuilder(
          builder: (ColorScheme? lightDynamic,ColorScheme? darkDynamic) {//AHA HIER IST EIN REBUILD
            final bool useMaterial3 = settingsControl.loadSetting('useMaterial3');
            late final ColorScheme lightScheme;
            late final ColorScheme darkScheme;
            print("hihi start");
            print(lightDynamic);
            print(darkDynamic);
            print("these were the color schemes");
            print(settingsControl.loadSetting('isAutomaticColorAvailable'));
            print(settingsControl.loadSetting('automaticColorOverride'));
            print("these were the settings before");
            print("---");
            if (lightDynamic != null && darkDynamic != null) {
              print("both not null");
              settingsControl.changeSetting('isAutomaticColorAvailable', true);
            } else {
              settingsControl.changeSetting('automaticColorOverride', true);
              print("one of them is null");
            }
            print(settingsControl.loadSetting('isAutomaticColorAvailable'));
            print(settingsControl.loadSetting('automaticColorOverride'));
            print("these were the settings after");
            final int seedColorARGB = settingsControl.loadSetting('accentSeedColor');
            final Color seedColor = Color(seedColorARGB);
            if (settingsControl.loadSetting('automaticColorOverride') == false) {
              lightScheme = lightDynamic ?? ColorScheme.fromSeed(seedColor: seedColor);//package zum farben auswählen ist schon drin
              darkScheme = darkDynamic ?? ColorScheme.fromSeed(seedColor: seedColor,brightness: Brightness.dark);
            } else {
              lightScheme = ColorScheme.fromSeed(seedColor: seedColor);
              darkScheme = ColorScheme.fromSeed(seedColor: seedColor,brightness: Brightness.dark);
            }
            if (settingsControl.loadSetting('automaticRotationOverride') == false) {
              if (screenSize.width >= screenSize.height) {
                settingsControl.changeSetting('landscapeMode', true);
                return MaterialApp(
                  title: 'flatter',
                  theme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: lightScheme,
                  ),
                  darkTheme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: darkScheme,
                  ),
                  home: const HomeAppLandscape(),
                );
              } else {
                settingsControl.changeSetting('landscapeMode', false);
                return MaterialApp(
                  title: 'flatter',
                  theme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: lightScheme,
                  ),
                  darkTheme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: darkScheme,
                  ),
                  home: const HomeAppPortrait(),
                );
              }
            } else {
              if (settingsControl.loadSetting('landscapeMode') == true) {
                return MaterialApp(
                  title: 'flatter',
                  theme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: lightScheme,
                  ),
                  darkTheme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: darkScheme,
                  ),
                  home: const HomeAppLandscape(),
                );
              } else {
                return MaterialApp(
                  title: 'flatter',
                  theme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: lightScheme,
                  ),
                  darkTheme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: darkScheme,
                  ),
                  home: const HomeAppPortrait(),
                );
              }
            }
            /*//altes mit festgelegter seed color
            if (settingsControl.loadSetting('automaticRotationOverride') == false) {
              if (screenSize.width >= screenSize.height) {
                settingsControl.changeSetting('landscapeMode', true);
                return MaterialApp(
                  title: 'flatter',
                  theme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
                  ),
                  home: const HomeNavigationRail(),
                );
              } else {
                settingsControl.changeSetting('landscapeMode', false);
                return MaterialApp(
                  title: 'flatter',
                  theme: ThemeData(
                    useMaterial3: true,
                    colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
                  ),
                  home: const HomeNavigationBar(),
                );
              }
            } else {
              if (settingsControl.loadSetting('landscapeMode') == true) {
                return MaterialApp(
                  title: 'flatter',
                  theme: ThemeData(
                    useMaterial3: useMaterial3,
                    colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
                  ),
                  home: const HomeNavigationRail(),
                );
              } else {
                return MaterialApp(
                  title: 'flatter',
                  theme: ThemeData(
                    useMaterial3: true,
                    colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
                  ),
                  home: const HomeNavigationBar(),
                );
              }
            }
            */
          },
        );
      }
    );
  }
}

class HomeAppPortrait extends StatelessWidget {
  const HomeAppPortrait({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeNavigationBar();
  }
}

class HomeAppLandscape extends StatelessWidget {
  const HomeAppLandscape({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeNavigationRail();
  }
}