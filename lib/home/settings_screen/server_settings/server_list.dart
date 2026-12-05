import 'package:flatter/main.dart';
import 'package:flatter/home/settings_screen/server_settings/server_menu.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flatter/home/popups/add_server_popup.dart';

class ServerList extends StatelessWidget {
  const ServerList({super.key, required this.updateNotifier});
  final UpdateNotifier updateNotifier;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: updateNotifier,
      builder: (context, child) {
        List<Map> serverList = databaseControl.getServers();
        return ListView.builder(
          itemCount: serverList.length,
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          primary: false,
          itemBuilder: (BuildContext context, int index) {
            void deleteServer(int id) {
              databaseControl.deleteServer(id);
              updateNotifier.notify();
            }
            void editServer(int id) {
              Map serverInfo = databaseControl.getServerByID(id);
              AddServerPopup.showAddServerPopUp(context, serverInfo['name'], serverInfo['url'], serverInfo['username'], serverInfo['password'], id, updateNotifier);
            }
            int currentlySelectedServer = settingsControl.loadSetting('selectedServer');
            if (currentlySelectedServer == serverList[index]['id']) {
              return Slidable(
                startActionPane: ActionPane(
                  motion: DrawerMotion(),
                  children: [
                    SlidableAction(//farbe noch festlegen
                      onPressed: (_) => (editServer(serverList[index]['id'])),
                      icon: Icons.edit,
                      label: 'Edit',
                    ),
                  ],
                ),
                endActionPane: ActionPane(
                  motion: DrawerMotion(),
                  children: [
                    SlidableAction(//stattdessen vielleicht dismissible machen und nicht mit bestätigung. oder aber in den einstellungen festlegen lassen
                      onPressed: (_) => (deleteServer(serverList[index]['id'])),
                      icon: Icons.delete,
                      label: 'Delete',
                      backgroundColor: Colors.red,
                    ),
                  ],
                ),
                child: ListTile(
                  leading: const Icon(Icons.check),
                  title: Text(serverList[index]['name']),
                  subtitle: Text(serverList[index]['url']),
                  trailing: ServerMenu(context,serverList[index]['id'],updateNotifier).serverMenu(),
                  onTap: () {
                    databaseControl.selectServer(serverList[index]['id']);
                    Navigator.of(context).pop();
                  },
                ),
              );
            } else {
              return Slidable(
                startActionPane: ActionPane(
                  motion: DrawerMotion(),
                  children: [
                    SlidableAction(//farbe noch festlegen
                      onPressed: (_) => (editServer(serverList[index]['id'])),
                      icon: Icons.edit,
                      label: 'Edit',
                    ),
                  ],
                ),
                endActionPane: ActionPane(
                  motion: DrawerMotion(),
                  children: [
                    SlidableAction(//stattdessen vielleicht dismissible machen und nicht mit bestätigung. oder aber in den einstellungen festlegen lassen
                      onPressed: (_) => (deleteServer(serverList[index]['id'])),
                      icon: Icons.delete,
                      label: 'Delete',
                      backgroundColor: Colors.red,
                    ),
                  ],
                ),
                child: ListTile(
                  leading: const Icon(Icons.storage),
                  title: Text(serverList[index]['name']),
                  subtitle: Text(serverList[index]['url']),
                  trailing: ServerMenu(context,serverList[index]['id'],updateNotifier).serverMenu(),
                  onTap: () {
                    databaseControl.selectServer(serverList[index]['id']);
                    Navigator.of(context).pop();
                  },
                ),
              );
            }
          },
        );
      }
    );
  }
}