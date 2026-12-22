import 'package:flatter/home/item_widgets/marquee_text.dart';
import 'package:flatter/home/item_widgets/subsonic_image.dart';
import 'package:flatter/home/popups/add_to_playlist_popup.dart';
import 'package:flatter/home/item_widgets/item_menus.dart';
import 'package:flatter/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import 'package:flatter/useful_scripts.dart';
import 'package:flatter/home/other_screens/album_screen.dart';
import 'package:flatter/home/other_screens/artist_screen.dart';
import 'package:flatter/home/popups/artist_select_popup.dart';

class SongTile extends StatelessWidget {
  const SongTile({super.key,required this.song,this.playlistID, this.usecase,this.updateNotifier,this.indexInPlaylist});
  final Map song;
  final String? playlistID;
  final String? usecase;//um je nach usecase verschiedene einstellungen (bspw zu item menüs bzw slidables) zu holen
  final UpdateNotifier? updateNotifier;
  final int? indexInPlaylist;

  @override
  Widget build(BuildContext context) {
    Widget? subtitleText;
    if (usecase == "artist") {
      subtitleText = MarqueeText(text: song['album']);
    } else if (usecase == "album" || usecase == "songs_tab" || usecase == "playlist") {
      subtitleText = MarqueeText(text: song['artist']);
    } else if (usecase == "search") {//TODO:in search einstellbar machen
      subtitleText = MarqueeText(text: song['artist']);
    }
    final SubsonicJustAudioCompatibility usefulScripts = SubsonicJustAudioCompatibility();
    void goToAlbum(BuildContext context, String id) {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => AlbumScreen(albumID: id,)));
    }
    void goToArtist(BuildContext context, String id,List? artists) {
      if (artists?.length == 1 || artists == null) {
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => ArtistScreen(artistID: id)));
      } else {
        ArtistSelectWindow.showArtistSelectWindow(context, artists);
      }
    }
    Widget? leading;
    if (usecase == "album") {
      leading = Text(song['track'].toString(),);//TODO:größer oder so aussehen
    } else {
      leading = LayoutBuilder(
        builder: (context,constraints) {
          return SubsonicImage(coverArtID: song['coverArt'],height: constraints.maxHeight,width: constraints.maxHeight,);
        }
      );
    }
    return Slidable(
      startActionPane: ActionPane(
        motion: DrawerMotion(),//einstellbar
        children: [//einstellbar
          SlidableAction(
            onPressed: (_) => (playerControl.customAction('addNext',{'addNext': {
              'tracks':[usefulScripts.subsonicSongToMediaItem(song)]
            }})),
            icon: Icons.list,//ich glaube anderes icon
            label: "Play next",
          ),
          SlidableAction(
            onPressed: (_) => AddToPlaylistPopup.showAddToPlaylistPopup(context, [song['id']]),
            icon: Icons.playlist_add,
            label: "Add to playlist",
          )
        ],
      ),
      endActionPane: ActionPane(
        motion: DrawerMotion(),//einstellbar
        children: [
          SlidableAction(
            onPressed: (_) => (goToAlbum(context, song['albumId'])),
            icon: Icons.album,
            label: 'Album',
          ),
          SlidableAction(
            onPressed: (_) => (goToArtist(context, song['artistId'], song['artists'])),
            icon: Icons.person,
            label: 'Artist',
          )
        ],
      ),
      child: ListTile(
        //leading: Text(song['duration'].toString()),
        leading: leading,
        title: Row(
          spacing: 8,
          children: [
            if (song['starred'] != null) Icon(Icons.favorite),
            Expanded(child: MarqueeText(text: song['title'])),
          ],
        ),
        subtitle: subtitleText,
        trailing: ItemMenus(context).songMenu(song,updateNotifier,playlistID,indexInPlaylist),
        onTap: () {
          playerControl.addQueueItem(usefulScripts.subsonicSongToMediaItem(song));
        },
      ),
    );
  }
}