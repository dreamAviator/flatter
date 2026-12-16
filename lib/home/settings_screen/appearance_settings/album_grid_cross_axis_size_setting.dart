import 'package:flatter/main.dart';
import 'package:flutter_number_picker/flutter_number_picker.dart';
import 'package:material_ui/material_ui.dart';

class AlbumGridCrossAxisSizeSetting extends StatelessWidget {
  const AlbumGridCrossAxisSizeSetting({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomNumberPicker<num>(
      initialValue: settingsControl.loadSetting('albumGridCrossAxisSize'),
      minValue: 1,
      step: 1,
      maxValue: 50,
      onValue: (num value) {
        if (value.runtimeType == int) {
          settingsControl.changeSetting('albumGridCrossAxisSize', value);
        }
      },
    );
  }
}