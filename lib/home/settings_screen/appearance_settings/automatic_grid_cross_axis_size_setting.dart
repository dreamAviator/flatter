import 'package:material_ui/material_ui.dart';

import 'package:flatter/main.dart';

class AutomaticGridCrossAxisSizeSetting extends StatefulWidget {
  const AutomaticGridCrossAxisSizeSetting({super.key,required this.valueNotifier});
  final ValueNotifier<bool> valueNotifier;

  @override
  State<AutomaticGridCrossAxisSizeSetting> createState() => _AutomaticGridCrossAxisSizeSettingState();
}

class _AutomaticGridCrossAxisSizeSettingState extends State<AutomaticGridCrossAxisSizeSetting> {
  @override
  Widget build(BuildContext context) {
    bool setGridCrossAxisSizeAutomatically = settingsControl.loadSetting('setGridCrossAxisSizeAutomatically');
    return Switch(
      value: setGridCrossAxisSizeAutomatically,
      onChanged: (bool value) {
        settingsControl.changeSetting('setGridCrossAxisSizeAutomatically', value);
        setState(() {
          setGridCrossAxisSizeAutomatically = value;
          widget.valueNotifier.value = value;
        });
      },
    );
  }
}