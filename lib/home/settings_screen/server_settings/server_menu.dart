import 'package:flatter/main.dart';
import 'package:flatter/home/popups/add_server_popup.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:material_ui/material_ui.dart';

class ServerMenu {
  final BuildContext context;
  final int id;
  final UpdateNotifier updateNotifier;
  ServerMenu(this.context,this.id,this.updateNotifier);

  Widget serverMenu() {
    return PopupMenuButton(
      itemBuilder: (BuildContext context) => <PopupMenuEntry> [
        PopupMenuItem(
          child: const Text("Edit"),
          onTap: () {
            Map serverInfo = databaseControl.getServerByID(id);
            AddServerPopup.showAddServerPopUp(context, serverInfo['name'], serverInfo['url'], serverInfo['username'], serverInfo['password'], id, updateNotifier);
          },
        ),
        PopupMenuItem(
          child: const Text("Remove/Delete"),//entscheiden
          onTap: () {
            databaseControl.deleteServer(id);
            updateNotifier.notify();
          },
        )
      ],
      child: const Icon(Icons.more_vert),
    );
  }
}