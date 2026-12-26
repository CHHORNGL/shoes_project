import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/category_links.dart';
import '../../state/shoe_provider.dart';
import '../../widgets/shoe_card.dart';
import '../../widgets/store_loading.dart';
import '../../widgets/store_motion.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';
import 'spotlight.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoeProvider>();
    final shoes = provider.shoes;
    final w = MediaQuery.sizeOf(context).width;
    final side = gutter(w);
    final gridWidth = w - side * 2;
    final shots = shoes
        .take(gridWidth >= 580 && gridWidth < 900 ? 6 : 4)
        .toList();
    return StoreShell(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: CustomScrollView(
            scrollCacheExtent: const ScrollCacheExtent.pixels(100),
            slivers: [
              SliverToBoxAdapter(child: Spotlight(shoes: shoes)),
              SectionReveal(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    side,
                    w < 600 ? 30 : 42,
                    side,
                    20,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(
                        child: PageIntro('Selected footwear', 'THE ROTATION.'),
                      ),
                      TextButton.icon(
                        onPressed: () => visit(context, '/shop'),
                        label: const Text('View all'),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.east, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
              if (provider.isLoading && shoes.isNotEmpty)
                const SliverToBoxAdapter(child: CatalogRefreshIndicator()),
              if (provider.errorMessage != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(provider.errorMessage!),
                        TextButton(
                          onPressed: provider.loadShoes,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              if (shoes.isEmpty && !provider.isLoading)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: EmptyPanel(
                      'The catalog is empty.',
                      'Check back for the next collection.',
                      'Refresh catalog',
                      provider.loadShoes,
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: side),
                sliver: ShoeGrid(shots, loading: provider.isLoading),
              ),
              if (shoes.isNotEmpty)
                SectionReveal(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(side, 32, side, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        const SizedBox(height: 22),
                        const Text('SHOP BY CATEGORY', style: label),
                        const SizedBox(height: 12),
                        CategoryLinks(shoes),
                      ],
                    ),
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
