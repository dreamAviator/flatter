import 'package:flatter/main.dart';
import 'package:flutter_number_picker/flutter_number_picker.dart';
import 'package:material_ui/material_ui.dart';

class PlaylistGridCrossAxisSizeSetting extends StatelessWidget {
  const PlaylistGridCrossAxisSizeSetting({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomNumberPicker<num>(
      initialValue: settingsControl.loadSetting('playlistGridCrossAxisSize'),
      minValue: 1,
      step: 1,
      maxValue: 50,
      onValue: (num value) {
        if (value.runtimeType == int) {
          settingsControl.changeSetting('playlistGridCrossAxisSize', value);
        }
      },
    );
  }
}