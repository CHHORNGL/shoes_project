import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../widgets/shoe_card.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';

class FavouriteScreen extends StatelessWidget {
  const FavouriteScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final shoes = context.watch<AppStore>().favourites;
    final side = gutter(MediaQuery.sizeOf(context).width);
    return StoreShell(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(side, 32, side, 20),
                  child: PageIntro(
                    shoes.isEmpty
                        ? 'Your collection'
                        : '${shoes.length} saved ${shoes.length == 1 ? "pair" : "pairs"}',
                    'SAVED PAIRS.',
                  ),
                ),
              ),
              if (shoes.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: EmptyPanel(
                      'Keep a pair in mind.',
                      'Tap the heart on a shoe to find it here.',
                      'Explore footwear',
                      () => visit(context, '/shop'),
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 0, side, 32),
                sliver: ShoeGrid(shoes),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
