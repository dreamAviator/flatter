import 'package:material_ui/material_ui.dart';

class SearchStringFilterWidget extends StatelessWidget {
  const SearchStringFilterWidget({super.key,required this.filterNotifier});
  final ValueNotifier<String> filterNotifier;

  @override
  Widget build(BuildContext context) {
    TextEditingController controller = TextEditingController(text: filterNotifier.value);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Filter"
              ),
              controller: controller,
              onChanged: (String value) {
                filterNotifier.value = value;
              },
            ),
          ),
          IconButton(
            icon: Icon(Icons.backspace),
            onPressed: () {
              controller.clear();
              filterNotifier.value = "";
            },
          )
        ],
      ),
    );
  }
}