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
        if (value == true) {
          return IconButton(
            icon: LoadingAnimationWidget.fourRotatingDots(color: Theme.of(context).colorScheme.primary, size: 25),
            onPressed: () {

            },
          );
        }
        return IconButton(
          icon: Icon(Icons.check_circle_outline),
          onPressed: () {
        
          },
        );
      }
    );
  }
}