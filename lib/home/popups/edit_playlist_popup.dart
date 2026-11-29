import 'package:flatter/main.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:material_ui/material_ui.dart';

class EditPlaylistPopup {
  static void showEditPlaylistPopUp(BuildContext context,bool newCreate, [String? id,String? name,String? comment,bool? public,List<dynamic>? songIDsToAdd,UpdateNotifier? playlistChangedNotifier]) {
    if (newCreate == false && id == null) {
      return;
    }
    //print("builder executed");
    String title = "Create playlist";
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    TextEditingController playlistNameController = TextEditingController();
    TextEditingController playlistCommentController = TextEditingController();
    if (name != null) {
      playlistNameController.text = name;
      title = "Edit $name";
    }
    if (comment != null) {
      playlistCommentController.text = comment;
    }
    public ??= false;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context,setState) {
            return AlertDialog(
    constraints: BoxConstraints(maxWidth: 560),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /*
                  Expanded(
                    child: Marqueer(
                      intrinsicCrossAxisSize: true,
                      child: Text(title)
                    ),
                  ),

                   */
                  Text(title),//TODO:marqueetext(auch andere popups checken)
                  if (id != null) IconButton(
                    onPressed: () {
                      subsonicService.deletePlaylist(id);
                      if (playlistChangedNotifier != null) {
                        playlistChangedNotifier.notify();
                      }
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.delete),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      spacing: 8,
                      children: [
                        TextFormField(
                          decoration: const InputDecoration(
                            hintText: "Playlist Name",
                            border: OutlineInputBorder(),
                          ),
                          controller: playlistNameController,
                          validator: (String? value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter a name";
                            }
                            return null;
                          },
                        ),
                        if (newCreate == false)
                          TextFormField(
                            maxLines: null,
                            decoration: const InputDecoration(
                              hintText: "Comment",
                              border: OutlineInputBorder(),
                            ),
                            controller: playlistCommentController,
                          )
                        else
                          Tooltip(
                            message: "Not available while creating",
                            child: TextFormField(
                              maxLines: null,
                              decoration: const InputDecoration(
                                hintText: "Comment",
                                border: OutlineInputBorder(),
                              ),
                              controller: playlistCommentController,
                              enabled: false,

                            ),
                          ),
                        if (newCreate == false)
                          ListTile(
                            leading: const Text("Public"),
                            trailing: Switch(
                              value: public!,
                              onChanged: (bool value) {
                                setState(() {
                                  public = value;
                                });
                              },
                            )
                          )
                        else
                          ListTile(
                            leading: const Text("Public"),
                            trailing: Tooltip(
                              message: "Not available while creating",
                              child: Switch(
                                value: public!,
                                onChanged: null,
                              ),
                            )
                          ),
                        FilledButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              if (newCreate == false) {
                                subsonicService.updatePlaylist(id!, playlistNameController.text, playlistCommentController.text, public!.toString(), null, null);
                              } else {
                                subsonicService.createPlaylist(playlistNameController.text, songIDsToAdd);
                                if (playlistCommentController.text != "") {
                                  //hier den kommentar updaten irgendwie, idk warum das nicht im create request geht
                                }
                              }
                              if (playlistChangedNotifier != null) {
                                playlistChangedNotifier.notify();
                              }
                              Navigator.of(context).pop();
                            }
                          },
                          child: const Text("Save"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }
    );
  }
}