import 'package:flatter/main.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';

class LoadingIndicatorWidget extends StatelessWidget {
  const LoadingIndicatorWidget({super.key,required this.postFrame});
  final bool postFrame;

  @override
  Widget build(BuildContext context) {
    if (postFrame == true) {
      return ValueListenableBuilder(
        valueListenable: loadingNotifier,
        builder: (context, value,child) {
          if (value == true) {
            return IconButton(
              icon: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
              onPressed: () {

              },
            );
          } else {
            return IconButton(
              icon: Icon(Icons.check_circle_outline),
              onPressed: () {

              },
            );
          }
        },
      );
    } else {
      return IconButton(
        icon: Icon(Icons.check_circle_outline),
        onPressed: () {

        },
      );
    }
  }
}