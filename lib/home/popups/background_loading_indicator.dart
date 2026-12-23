import 'dart:developer';

import 'package:arrow_popup/arrow_popup.dart';
import 'package:flatter/main.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

class BackgroundLoadingIndicator extends StatelessWidget {
  const BackgroundLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: backgroundLoadingIndicator,
      builder: (context, value, child) {
        if (value.isEmpty) {
          return IconButton(
            icon: Icon(null),
            onPressed: null,
          );
        }
        List<Widget> widgetList = [];
        for (String task in value) {
          if (task == "createPlaylist") {
            widgetList.add(
              ListTile(
                title: Text("Creating playlist"),
              ),
            );
          } else if (task == "updatePlaylist") {
            widgetList.add(
              ListTile(
                title: Text("Updating playlist"),
              ),
            );
          } else if (task == "deletePlaylist") {
            widgetList.add(
              ListTile(
                title: Text("Deleting playlist"),
              ),
            );
          } else if (task == "buildingQueue") {
            widgetList.add(
              ListTile(
                title: Text("Building queue"),
                subtitle: Text("Getting the songs to build the queue"),
              ),
            );
          }
        }
        return ArrowPopup(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: widgetList
          ),
          child: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
        );
        /*
        return IconButton(
          icon: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
          onPressed: () {

          },
        );
        
         */
      }
    );
  }
}