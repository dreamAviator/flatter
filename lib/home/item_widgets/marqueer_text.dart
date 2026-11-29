import 'package:marqueer/marqueer.dart';
import 'package:material_ui/material_ui.dart';

class MarqueerText extends StatelessWidget {
  const MarqueerText({super.key,required this.text,this.itemKey,this.intrinsicCrossAxisSize});
  final String text;
  final Key? itemKey;
  final bool? intrinsicCrossAxisSize;

  @override
  Widget build(BuildContext context) {
    return Marqueer(
      intrinsicCrossAxisSize: intrinsicCrossAxisSize ?? true,
      infinity: false,
      child: Text(
        text,
        maxLines: 1,
      ),
      key: itemKey,
    );
  }
}