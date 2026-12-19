import 'package:flatter/Services/subsonic_service.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key,this.songID,this.albumID,this.artistID,this.playlistID,this.onPressed});
  final String? songID;
  final String? albumID;
  final String? artistID;
  final String? playlistID;
  final Function? onPressed;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  final SubsonicService subsonicService = SubsonicService();
  late Future<bool> starred;

  @override
  void initState() {
    super.initState();
    print("hi");
    print(widget.songID);
    print(widget.albumID);
    print(widget.artistID);
    print("hello");
    starred = subsonicService.checkStarred(widget.songID, widget.albumID, widget.artistID, widget.playlistID);
  }

  Future<bool> checkStarred() {
    return subsonicService.checkStarred(widget.songID, widget.albumID, widget.artistID, widget.playlistID);
  }

  Icon decideIcon(bool? value) {
    if (value == true) {
      return const Icon(Icons.favorite);
    } else {
      return const Icon(Icons.favorite_border);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.songID == null && widget.albumID == null && widget.artistID == null && widget.playlistID == null) {
      ////print("error 1 or smth");
      return const IconButton(
        onPressed: null,
        icon: Icon(Icons.error),
      );
    }
    return FutureBuilder(
      future: starred,
      builder: (context,asyncSnapshot) {
        if (asyncSnapshot.hasData && asyncSnapshot.connectionState == ConnectionState.done) {
          if (asyncSnapshot.data == null) {
            return IconButton(
              onPressed: () {
                setState(() {
                  starred = checkStarred();
                });
              },
              icon: Icon(Icons.error_outline),
            );
          }
          return IconButton(
            onPressed: () {
              if (asyncSnapshot.data! == true) {
                ////print("was unstarred");
                subsonicService.starUnstar(false, widget.songID, widget.albumID, widget.artistID, widget.playlistID);
              } else {
                ////print("was starred");
                subsonicService.starUnstar(true, widget.songID, widget.albumID, widget.artistID, widget.playlistID);
              }
              if (widget.onPressed != null) {
                widget.onPressed!();
              }
              setState(() {
                starred = checkStarred();
              });
            },
            icon: decideIcon(asyncSnapshot.data!),
          );
        } else if (asyncSnapshot.hasError) {
          print("hewo");
          return IconButton(
            onPressed: () {
              setState(() {
                starred = checkStarred();
              });
            },
            icon: Icon(Icons.error_outline),
          );
        } else {
          return IconButton(
            onPressed: () {

            },
            icon: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
          );
        }
      },
    );
    /*
    return Consumer(
      builder: (context,ref,child) {
        final favoriteStatus = ref.watch(riverpodManager.favoriteStatusProvider(ids));
        return IconButton(
          onPressed: () {
            switch (favoriteStatus) {
              case(AsyncValue(:final value?)):
                if (value == true) {
                  ////print("was unstarred");
                  subsonicService.starUnstar(false, songID, albumID, artistID);
                } else {
                  ////print("was starred");
                  subsonicService.starUnstar(true, songID, albumID, artistID);
                }
                ref.invalidate(riverpodManager.favoriteStatusProvider(ids));
              case(AsyncValue(error: != null)):
                ////print("hier sollte eig eine richtige fehlermeldung kommen");
              case(AsyncValue()):
                //hier so eine toast notification
                ////print("boah mach mal nicht so schnell, wir sind noch nicht so weit");
            }
          },
          icon: switch (favoriteStatus) {
            AsyncValue(:final value?) => decideIcon(value),
            AsyncValue(error: != null) => const Icon(Icons.error),
            AsyncValue() => LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
          },
        );
      },
    );

     */
  }
}