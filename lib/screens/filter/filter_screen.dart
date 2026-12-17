import 'package:material_ui/material_ui.dart';

import '../../widgets/store_style.dart';

typedef CatalogFilter = ({int? size, int? ceiling});
const CatalogFilter noFilters = (size: null, ceiling: null);

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key, required this.initial, required this.sizes});
  final CatalogFilter initial;
  final List<int> sizes;
  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late int? size = widget.initial.size;
  late int? ceiling = widget.initial.ceiling;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Filter shoes'),
    scrollable: true,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    shape: const RoundedRectangleBorder(),
    content: SizedBox(
      width: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Size', style: label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final v in widget.sizes)
                ChoiceChip(
                  label: Text('$v'),
                  selected: size == v,
                  onSelected: (on) => setState(() => size = on ? v : null),
                ),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Maximum price', style: label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final v in [100, 150, 200, 250])
                ChoiceChip(
                  label: Text('\$$v'),
                  selected: ceiling == v,
                  onSelected: (on) => setState(() => ceiling = on ? v : null),
                ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => setState(() {
          size = null;
          ceiling = null;
        }),
        child: const Text('Reset'),
      ),
      StoreAction(
        'Apply filters',
        () => Navigator.pop(context, (size: size, ceiling: ceiling)),
      ),
    ],
  );
}
