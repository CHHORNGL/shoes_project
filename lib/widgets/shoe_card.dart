import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/collection.dart';
import '../models/shoe.dart';
import '../state/app_store.dart';
import 'store_shell.dart';
import 'store_style.dart';

class ShoeCard extends StatefulWidget {
  const ShoeCard({super.key, required this.shoe});
  final Shoe shoe;
  @override
  State<ShoeCard> createState() => _ShoeCardState();
}

class _ShoeCardState extends State<ShoeCard> {
  bool hovering = false;
  @override
  Widget build(BuildContext context) {
    final shoe = widget.shoe;
    final saved = context.select<AppStore, bool>(
      (store) => store.isFavourite(shoe),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: stone,
                child: InkWell(
                  onHover: (v) => setState(() => hovering = v),
                  onTap: () => visit(context, productRoute(shoe)),
                  child: Semantics(
                    label: 'View ${shoe.name}',
                    link: true,
                    linkUrl: Uri.parse('#${productRoute(shoe)}'),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                      child: AnimatedScale(
                        scale: hovering ? 1.065 : 1,
                        duration: motion(context),
                        child: ProductPhoto(shoe.image),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 3,
                right: 3,
                child: IconButton(
                  tooltip: saved ? 'Unsave ${shoe.name}' : 'Save ${shoe.name}',
                  onPressed: () =>
                      context.read<AppStore>().toggleFavourite(shoe),
                  icon: Icon(
                    saved ? Icons.favorite : Icons.favorite_border,
                    size: 19,
                    color: saved ? blue : ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => visit(context, productRoute(shoe)),
          child: Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  collectionOf(shoe).toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: label.copyWith(color: muted, fontSize: 9.5),
                ),
                const SizedBox(height: 5),
                Text(
                  shoe.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(money(shoe.price), style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ShoeGrid extends StatelessWidget {
  const ShoeGrid(this.shoes, {super.key});
  final List<Shoe> shoes;
  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final w = constraints.crossAxisExtent;
      final columns = w >= 900
          ? 4
          : w >= 580
          ? 3
          : 2;
      final gap = w < 580 ? 12.0 : 20.0;
      final cardWidth = (w - (columns - 1) * gap) / columns;
      return SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisExtent:
              cardWidth * .79 +
              102 * MediaQuery.textScalerOf(context).scale(14) / 14,
          crossAxisSpacing: gap,
          mainAxisSpacing: 18,
        ),
        itemCount: shoes.length,
        itemBuilder: (_, i) => _Reveal(
          key: ValueKey(shoes[i].name),
          child: ShoeCard(shoe: shoes[i]),
        ),
      );
    },
  );
}

// Built on demand by the sliver as each row approaches the viewport.
class _Reveal extends StatelessWidget {
  const _Reveal({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: motion(context, 260),
    curve: Curves.easeOut,
    child: child,
    builder: (_, value, child) => Transform.translate(
      offset: Offset(0, (1 - value) * 8),
      child: Opacity(opacity: .65 + .35 * value, child: child),
    ),
  );
}
