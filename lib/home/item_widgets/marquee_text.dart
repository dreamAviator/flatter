import 'package:marqueer/marqueer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_scroll/text_scroll.dart';

class MarqueeText extends StatelessWidget {
  const MarqueeText({super.key,required this.text,this.itemKey,this.intrinsicCrossAxisSize});
  final String text;
  final Key? itemKey;
  final bool? intrinsicCrossAxisSize;

  @override
  Widget build(BuildContext context) {
    return TextScroll(
      text,
      delayBefore: Duration(seconds: 2),
      pauseBetween: Duration(seconds: 1),
      intervalSpaces: 10,
      velocity: Velocity(pixelsPerSecond: Offset(35, 0)),
    );
    /*
    return Marqueer(
      intrinsicCrossAxisSize: intrinsicCrossAxisSize ?? true,
      infinity: false,
      key: itemKey,
      child: Text(
        text,
        maxLines: 1,
      ),
    );

     */
  }
}