import 'package:material_ui/material_ui.dart';

import '../models/collection.dart';
import '../models/shoe.dart';
import 'store_shell.dart';
import 'store_style.dart';

class CategoryLinks extends StatelessWidget {
  const CategoryLinks(this.shoes, {super.key});
  final List<Shoe> shoes;
  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Shoe>>{};
    for (final shoe in shoes) {
      (groups[collectionOf(shoe)] ??= []).add(shoe);
    }
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth < 620
            ? 1
            : box.maxWidth < 880
            ? 2
            : 3;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final entry in groups.entries)
              SizedBox(
                width: (box.maxWidth - (columns - 1) * 12) / columns,
                child: Material(
                  color: stone,
                  child: InkWell(
                    onTap: () => visit(
                      context,
                      '/shop/${Uri.encodeComponent(entry.key)}',
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 64,
                            height: 52,
                            child: ProductPhoto(entry.value.first.image),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 19,
                                  ),
                                ),
                                Text(
                                  '${entry.value.length} ${entry.value.length == 1 ? "pair" : "pairs"}',
                                  style: const TextStyle(color: muted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.north_east, size: 17),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
