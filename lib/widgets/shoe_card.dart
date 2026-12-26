import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/collection.dart';
import '../models/shoe.dart';
import '../state/app_store.dart';
import 'store_loading.dart';
import 'store_motion.dart';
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
  bool pressed = false;
  // Each occurrence has its own tag, including the same shoe in other grids.
  final flightTag = Object();

  void openProduct() =>
      visit(context, productRoute(widget.shoe), arguments: flightTag);

  @override
  Widget build(BuildContext context) {
    final shoe = widget.shoe;
    final surface = switch (collectionOf(shoe)) {
      'Basketball' => const Color(0xffe5e8dc),
      'Running' => const Color(0xffe2e8e8),
      _ => stone,
    };
    final raised = hovering && !prefersReducedMotion(context);
    final saved = context.select<AppStore, bool>(
      (store) => store.isFavourite(shoe),
    );
    return MouseRegion(
      onEnter: (event) {
        if (event.kind == PointerDeviceKind.mouse) {
          setState(() => hovering = true);
        }
      },
      onExit: (_) {
        if (hovering) setState(() => hovering = false);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Material(
                    color: hovering
                        ? Color.alphaBlend(const Color(0x0d202420), surface)
                        : surface,
                    borderRadius: BorderRadius.circular(10),
                    clipBehavior: Clip.antiAlias,
                    elevation: raised ? 3 : 0,
                    shadowColor: ink.withValues(alpha: .24),
                    animationDuration: motion(context, 180),
                    child: DecoratedBox(
                      decoration: photoSurface(surface),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                        child: AnimatedScale(
                          scale: prefersReducedMotion(context)
                              ? 1
                              : pressed
                              ? .975
                              : raised
                              ? 1.045
                              : 1,
                          duration: motion(context),
                          curve: Curves.easeOutCubic,
                          child: ProductPhoto(shoe.image, flightTag: flightTag),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        collectionOf(shoe).toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: label.copyWith(color: muted, fontSize: 10.5),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        shoe.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          letterSpacing: -.25,
                          height: 1.16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        money(shoe.price),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: Semantics(
              button: true,
              label: 'View ${shoe.name}',
              hint: '${collectionOf(shoe)}, ${money(shoe.price)}',
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onHighlightChanged: (down) => setState(() => pressed = down),
                onTap: openProduct,
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: IconButton(
              tooltip: saved ? 'Unsave ${shoe.name}' : 'Save ${shoe.name}',
              onPressed: () => context.read<AppStore>().toggleFavourite(shoe),
              style: IconButton.styleFrom(
                backgroundColor: saved ? lime : canvas,
                foregroundColor: ink,
                minimumSize: const Size(48, 48),
              ),
              icon: FeedbackIcon(
                saved ? Icons.favorite : Icons.favorite_border,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ShoeGrid extends StatelessWidget {
  const ShoeGrid(this.shoes, {super.key, this.loading = false});
  final List<Shoe> shoes;
  final bool loading;
  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final w = constraints.crossAxisExtent;
      final largeText = MediaQuery.textScalerOf(context).scale(16) >= 24;
      final columns = largeText && w < 460
          ? 1
          : w >= 900
          ? 4
          : w >= 580
          ? 3
          : 2;
      final gap = w < 580 ? 12.0 : 20.0;
      final cardWidth = (w - (columns - 1) * gap) / columns;
      final extent =
          cardWidth * .79 +
          102 * MediaQuery.textScalerOf(context).scale(14) / 14;
      const rowGap = 18.0;
      final placeholders = loading && shoes.isEmpty;
      return SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisExtent: extent,
          crossAxisSpacing: gap,
          mainAxisSpacing: rowGap,
        ),
        itemCount: placeholders ? columns : shoes.length,
        itemBuilder: (_, i) {
          if (placeholders) return LoadingCard(announce: i == 0);
          final top = (i ~/ columns) * (extent + rowGap);
          final start = constraints.scrollOffset;
          final visible =
              constraints.remainingPaintExtent > 0 &&
              top < start + constraints.remainingPaintExtent &&
              top + extent > start;
          return StoreEntrance(
            key: ObjectKey(shoes[i]),
            visible: visible,
            delayMs: (i % columns) * 30,
            child: ShoeCard(shoe: shoes[i]),
          );
        },
      );
    },
  );
}
