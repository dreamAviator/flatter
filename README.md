# flatter

A cross platform Navidrome or OpenSubsonic client

---

flatter offers a **native** material design ui on all platforms. It is tailored for Navidrome and feature rich.

---
### Intel Mac Support Notice
This app will continue supporting Intel Macs at least until Flutter keeps support for intel Macs. Then I will wait with upgrading to the new flutter version, until I have access to a new Mac, due to my current one being Intel too. However, when I have access to one, I will probably very quickly stop supporting Intel Macs with new updates.

With this change, due to me not having regular access to a new Mac, there will be less frequent builds for MacOS. Maybe no beta builds for MacOS anymore, who knows. Time will tell.

Personally I am going to install Linux on my Mac.

For further information see:
- https://docs.flutter.dev/reference/supported-platforms
- https://flutter.dev/go/macos-intel-deprecation

Around April/May 2027 flutter will stop supporting Intel Macs with new Flutter versions.

---

## Screenshots:

### desktop:

| Playlists screen  | Queue screen  |
|---|---|
| <img width="1097" height="858" alt="image" src="https://github.com/user-attachments/assets/62f52aa4-3de7-449e-8bf8-5a0b51230ac8" />  | <img width="1097" height="858" alt="image" src="https://github.com/user-attachments/assets/1b653ec4-1161-4631-a195-6082fdadb827" />  |


### mobile:

| Player screen  | Queue screen  |
|---|---|
| <img width="1116" height="2484" alt="Screenshot_20260927-173046_flatter" src="https://github.com/user-attachments/assets/1bf41d69-1cda-4e0f-9c9b-cfcd16bcd65b" />  | <img width="1116" height="2484" alt="Screenshot_20260927-173229_flatter" src="https://github.com/user-attachments/assets/aa8437a4-6d8e-4541-90df-1a99e5b2ed8e" />  |
| **Playlist screen**  | **Select artist screen** <br> (when a song is made by multiple artists)  |
| <img width="1116" height="2484" alt="Screenshot_20260927-173009_flatter" src="https://github.com/user-attachments/assets/75fa5d64-8dbc-44c2-b74f-c77298236c50" />  | <img width="1116" height="2484" alt="Screenshot_20260927-173129_flatter" src="https://github.com/user-attachments/assets/9bd380f3-60aa-44e2-a9c0-cf5fa4d1bd5c" />  |

## security
- the passwords for the servers are stored in the operating systems key storage
- Service implementing org.freedesktop.secrets service has to be installed and running
  - most desktop environments satisfy this by default


### planned features

- automatically fetch Lyrics from the web
- implement Navidrome API





## other stuff
### Notice regarding the flutter_staggered_gridview_package
In this app, the [flutter_staggered_gridview](https://pub.dev/packages/flutter_staggered_grid_view) package is used. It contains a bug however, that was fixed in a different [branch](https://github.com/letsar/flutter_staggered_grid_view/tree/feature/masonry_cache?tab=readme-ov-file). Because this branch is not yet published on pub.dev, the whole branch is included in this project and repository (using a github url did not work for me).
### Regarding the Material 3 Switch
This app was made for material design 3. The option to disable material 3 is only present, because it is easy to add in flutter. The chance for me to make changes so that the app works better using the old material design, or to make changes so that the app is more in line with the old material guidelines, is low. If a new flutter version ever removes the easy version to use the old material design, then that switch will probably also be removed.
