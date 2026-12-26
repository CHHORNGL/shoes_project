import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/collection.dart';
import '../../models/shoe.dart';
import '../../state/app_store.dart';
import '../../widgets/store_motion.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.shoe, this.available = true});
  final Shoe shoe;
  final bool available;
  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  int? selected;
  bool justAdded = false;
  bool zoomed = false;
  Timer? feedbackTimer;

  @override
  void didUpdateWidget(DetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.available ||
        oldWidget.shoe.name != widget.shoe.name ||
        (selected != null && !widget.shoe.sizes.contains(selected))) {
      feedbackTimer?.cancel();
      selected = null;
      justAdded = false;
    }
  }

  @override
  void dispose() {
    feedbackTimer?.cancel();
    super.dispose();
  }

  void addToBag() {
    final size = selected;
    if (size == null || !widget.available) return;
    context.read<AppStore>().addToCart(widget.shoe, size);
    feedbackTimer?.cancel();
    setState(() => justAdded = true);
    feedbackTimer = Timer(const Duration(milliseconds: 1250), () {
      setState(() => justAdded = false);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          showCloseIcon: false,
          content: Text('Size $size added to your bag'),
          action: SnackBarAction(
            label: 'View bag',
            onPressed: () => visit(context, '/bag'),
          ),
        ),
        snackBarAnimationStyle: prefersReducedMotion(context)
            ? AnimationStyle.noAnimation
            : null,
      );
  }

  @override
  Widget build(BuildContext context) {
    final shoe = widget.shoe;
    final sizes = shoe.sizes.toSet().toList()..sort();
    final saved = context.select<AppStore, bool>((s) => s.isFavourite(shoe));
    final w = MediaQuery.sizeOf(context).width;
    final side = gutter(w);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        PageIntro(collectionOf(shoe), shoe.name.toUpperCase()),
        const SizedBox(height: 16),
        Text(
          money(shoe.price),
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const Divider(height: 44),
        const Text(
          'Select size',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        const SizedBox(height: 8),
        if (!widget.available)
          const Text('This pair is no longer in the collection.')
        else if (sizes.isEmpty)
          const Text('Sizes are currently unavailable.')
        else
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final size in sizes)
                ChoiceChip(
                  label: Text('$size'),
                  selected: selected == size,
                  onSelected: (_) => setState(() {
                    selected = size;
                    justAdded = false;
                  }),
                ),
            ],
          ),
        const SizedBox(height: 22),
        StoreAction(
          !widget.available || sizes.isEmpty
              ? 'Currently unavailable'
              : selected == null
              ? 'Select a size to add'
              : 'Add to bag',
          selected == null ? null : addToBag,
          icon: justAdded ? Icons.check : Icons.shopping_bag_outlined,
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          icon: FeedbackIcon(saved ? Icons.favorite : Icons.favorite_border),
          label: Text(saved ? 'Remove from saved' : 'Save pair'),
          onPressed: () => context.read<AppStore>().toggleFavourite(shoe),
        ),
      ],
    );
    final image = AspectRatio(
      aspectRatio: 1.28,
      child: DecoratedBox(
        decoration: photoSurface(stone),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: AnimatedScale(
                duration: motion(context),
                scale: zoomed ? 1.45 : 1,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: ProductPhoto(
                    shoe.image,
                    description: shoe.name,
                    flightTag: ModalRoute.settingsOf(context)?.arguments,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: IconButton.filledTonal(
                tooltip: zoomed ? 'Reset image zoom' : 'Zoom product image',
                style: IconButton.styleFrom(
                  backgroundColor: canvas,
                  foregroundColor: ink,
                ),
                icon: Icon(zoomed ? Icons.zoom_out : Icons.zoom_in),
                onPressed: () => setState(() => zoomed = !zoomed),
              ),
            ),
          ],
        ),
      ),
    );
    return StoreShell(
      body: ListView(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1440),
              child: Padding(
                padding: EdgeInsets.fromLTRB(side, 14, side, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.west, size: 17),
                      label: Text(
                        ModalRoute.settingsOf(context)?.arguments != null
                            ? 'Back'
                            : 'Collection',
                      ),
                      onPressed: () {
                        if (ModalRoute.settingsOf(context)?.arguments != null &&
                            Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          visit(context, '/shop');
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    if (w >= 800 &&
                        MediaQuery.textScalerOf(context).scale(16) < 24)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: image),
                          const SizedBox(width: 48),
                          Expanded(flex: 4, child: info),
                        ],
                      )
                    else ...[
                      image,
                      const SizedBox(height: 25),
                      info,
                    ],
                  ],
                ),
              ),
            ),
          ),
          const StoreFooter(),
        ],
      ),
    );
  }
}
