import 'package:material_ui/material_ui.dart';
//import 'package:s_packages/s_packages.dart';

//I don't know why this file also imports s_packages, all this did was 0.3.sec, which i just changed to Duration(milliseconds: 300). This package s_packages only caused problems, due to it being an amalgamation of multiple packages thoroughly intertwined without any benefit to intertwining them like this. Now finally I am free.

/// A grayscale color filter matrix for disabled state visual feedback.
const ColorFilter _grayscaleFilter = ColorFilter.matrix(<double>[
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
]);

class SDisabled extends StatelessWidget {
  final Widget child;
  final bool isDisabled, disableOpacityChange;
  final double? opacityWhenDisabled;
  final void Function(Offset offset)? onTappedWhenDisabled;

  /// When true, applies a grayscale filter to the child when disabled.
  final bool applyGrayscale;

  /// Semantic label announced by screen readers when the widget is disabled.
  final String? disabledSemanticLabel;

  /// Alternative widget to display when disabled.
  /// If provided, this widget replaces [child] when [isDisabled] is true.
  final Widget? disabledChild;

  const SDisabled({
    super.key,
    required this.child,
    required this.isDisabled,
    this.disableOpacityChange = false,
    this.opacityWhenDisabled,
    this.onTappedWhenDisabled,
    this.applyGrayscale = false,
    this.disabledSemanticLabel,
    this.disabledChild,
  });

  @override
  Widget build(BuildContext context) {
    Widget activeChild = (isDisabled && disabledChild != null)
        ? disabledChild!
        : child;

    if (isDisabled) {
      if (applyGrayscale) {
        activeChild = ColorFiltered(
          colorFilter: _grayscaleFilter,
          child: activeChild,
        );
      }

      activeChild = AbsorbPointer(absorbing: true, child: activeChild);

      if (onTappedWhenDisabled != null) {
        activeChild = GestureDetector(
          excludeFromSemantics: true,
          onTapDown: (details) => onTappedWhenDisabled!(details.globalPosition),
          child: activeChild,
        );
      }
    }

    return Semantics(
      enabled: !isDisabled,
      label: isDisabled ? disabledSemanticLabel : null,
      child: AnimatedOpacity(
        duration: Duration(milliseconds: 300),
        opacity: disableOpacityChange
            ? 1
            : isDisabled
            ? opacityWhenDisabled ?? 0.3
            : 1,
        child: activeChild,
      ),
    );
  }
}
