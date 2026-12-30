import 'dart:developer';
import 'dart:io';

import 'package:async_value_notifier/async_value_notifier.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
//import 'package:dynamic_color/dynamic_color.dart';
import 'package:flatter/extended_dynamic_color_builder.dart';//my "extension" of the dynamic color builder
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
//import 'package:permission_handler/permission_handler.dart';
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
//final ValueNotifier<bool> backgroundLoadingIndicator = ValueNotifier(false);
final AsyncValueNotifier<List<String>> backgroundLoadingIndicator = AsyncValueNotifier([]);//TODO:schauen wo man ddas ding noch einfügen muss (also wo man das updaten muss) außerdem in die anderen screens einfügen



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
  WidgetsFlutterBinding.ensureInitialized();
  /*
  if (Platform.isAndroid) {
    print("hihihi");
    final status = await Permission.notification.status;
    print("bruh");
    if (status.isDenied) {
      await Permission.notification.request();
    }
  }

   */
  playerControl = await AudioService.init(
    builder: () => PlayerControls(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'me.dreamaviator.flutter.channel.audio',
      androidNotificationChannelName: 'flatter Music Playback',
      androidNotificationIcon:"drawable/ic_notification",
      //artDownscaleHeight: 512,
      //artDownscaleWidth: 512,
      //androidNotificationChannelDescription: "The music playback for flatter"
      androidNotificationOngoing: true
    ),
  );
  session = await AudioSession.instance;
  await session.configure(AudioSessionConfiguration.music());
  packageInfo = await PackageInfo.fromPlatform();
  appVersionNumber = packageInfo.version;
  appBuildNumber = packageInfo.buildNumber;
  appInstallerStore = packageInfo.installerStore;
  //CachedNetworkImage.logLevel = CacheManagerLogLevel.verbose;
  settingsControl.changeSetting('securePasswordStorage',true);
  cachedSimpleSecureStorage = await CachedSimpleSecureStorage.getInstance(InitializationOptions(appName: "flatter",prefix: "flatter_"));
  /*
  if (Platform.isWindows == "bleh") {//was fixed
    settingsControl.changeSetting('securePasswordStorage',false);
  } else {
    print("changing secure storage to true");
    settingsControl.changeSetting('securePasswordStorage',true);
    cachedSimpleSecureStorage = await CachedSimpleSecureStorage.getInstance(InitializationOptions(appName: "flatter",prefix: "flatter_"));
  }
  */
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
          builder: (ColorScheme? lightDynamic,ColorScheme? darkDynamic,bool? loaded) {//AHA HIER IST EIN REBUILD
            final bool useMaterial3 = settingsControl.loadSetting('useMaterial3');
            late final ColorScheme lightScheme;
            late final ColorScheme darkScheme;
            if (lightDynamic != null && darkDynamic != null) {
              settingsControl.changeSetting('isAutomaticColorAvailable', true);
            } else if (loaded == true) {
              settingsControl.changeSetting('automaticColorOverride', true);
            }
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
