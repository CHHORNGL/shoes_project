import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/collection.dart';
import '../../state/shoe_provider.dart';
import '../../widgets/shoe_card.dart';
import '../../widgets/store_loading.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';
import '../filter/filter_screen.dart';

enum _Sort {
  featured('Featured'),
  low('Price: low to high'),
  high('Price: high to low'),
  name('Name: A to Z');

  const _Sort(this.label);
  final String label;
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.category = '', this.focusSearch = false});
  final String category;
  final bool focusSearch;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final field = TextEditingController();
  late String category = widget.category;
  CatalogFilter filters = noFilters;
  _Sort sort = _Sort.featured;
  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  void reset() {
    setState(() {
      field.clear();
      category = '';
      filters = noFilters;
      sort = _Sort.featured;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoeProvider>();
    final shoes = provider.shoes;
    final categories = {
      ...shoes.map(collectionOf),
      if (category.isNotEmpty) category,
    };
    final sizes = shoes.expand((s) => s.sizes).toSet().toList()..sort();
    final query = field.text.trim().toLowerCase();
    final result = shoes
        .where(
          (s) =>
              (category.isEmpty || collectionOf(s) == category) &&
              s.name.toLowerCase().contains(query) &&
              (filters.size == null || s.sizes.contains(filters.size)) &&
              (filters.ceiling == null || s.price <= filters.ceiling!),
        )
        .toList();
    switch (sort) {
      case _Sort.low:
        result.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.high:
        result.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.name:
        result.sort((a, b) => a.name.compareTo(b.name));
      case _Sort.featured:
        break;
    }
    final side = gutter(MediaQuery.sizeOf(context).width);
    return StoreShell(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: CustomScrollView(
            scrollCacheExtent: const ScrollCacheExtent.pixels(100),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(side, 30, side, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PageIntro(
                        'Footwear collection',
                        category.isEmpty
                            ? 'ALL SHOES.'
                            : '${category.toUpperCase()}.',
                      ),
                      const SizedBox(height: 20),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 580),
                        child: TextField(
                          controller: field,
                          autofocus: widget.focusSearch,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Search by shoe name',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: field.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close),
                                    onPressed: () {
                                      field.clear();
                                      setState(() {});
                                    },
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 3,
                        children: [
                          for (final name in ['', ...categories])
                            ChoiceChip(
                              label: Text(name.isEmpty ? 'All shoes' : name),
                              selected: category == name,
                              onSelected: (_) =>
                                  setState(() => category = name),
                            ),
                        ],
                      ),
                      const Divider(height: 30),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              '${result.length} ${result.length == 1 ? "pair" : "pairs"}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.tune, size: 16),
                            label: Text(
                              filters == noFilters
                                  ? 'Filters'
                                  : 'Filters (${[filters.size, filters.ceiling].whereType<int>().length})',
                            ),
                            onPressed: () async {
                              final next = await showDialog<CatalogFilter>(
                                context: context,
                                builder: (_) => FilterScreen(
                                  initial: filters,
                                  sizes: sizes,
                                ),
                              );
                              if (mounted && next != null) {
                                setState(() => filters = next);
                              }
                            },
                          ),
                          SizedBox(
                            width: 220,
                            child: DropdownButton<_Sort>(
                              isExpanded: true,
                              value: sort,
                              underline: const SizedBox(),
                              items: [
                                for (final v in _Sort.values)
                                  DropdownMenuItem(
                                    value: v,
                                    child: Text(
                                      v.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => sort = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      if (provider.isLoading && shoes.isNotEmpty)
                        const CatalogRefreshIndicator(),
                      if (provider.errorMessage != null)
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(provider.errorMessage!),
                            TextButton(
                              onPressed: provider.loadShoes,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      if (shoes.isEmpty &&
                          !provider.isLoading &&
                          provider.errorMessage == null)
                        EmptyPanel(
                          'The catalog is empty.',
                          'Check back for the next collection.',
                          'Refresh catalog',
                          provider.loadShoes,
                        )
                      else if (result.isEmpty &&
                          shoes.isNotEmpty &&
                          !provider.isLoading)
                        EmptyPanel(
                          'No pairs found.',
                          'Try another name, category or size.',
                          'Clear filters',
                          reset,
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 0, side, 36),
                sliver: ShoeGrid(
                  result,
                  loading: provider.isLoading && shoes.isEmpty,
                ),
              ),
              const SliverToBoxAdapter(child: StoreFooter()),
            ],
          ),
        ),
      ),
    );
  }
}
