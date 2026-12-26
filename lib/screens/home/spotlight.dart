import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

import '../../models/collection.dart';
import '../../models/shoe.dart';
import '../../widgets/store_motion.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';

class Spotlight extends StatefulWidget {
  const Spotlight({super.key, required this.shoes});
  final List<Shoe> shoes;
  @override
  State<Spotlight> createState() => _SpotlightState();
}

class _SpotlightState extends State<Spotlight> {
  int index = 0;
  final flightTag = Object();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final small = w < 720;
      final side = gutter(w);
      final list = widget.shoes.take(3).toList();
      final active = list.isEmpty ? 0 : index % list.length;
      final item = list.isEmpty ? null : list[active];
      final textZoom = MediaQuery.textScalerOf(context).scale(16) / 16;
      final stacked = small || textZoom > 1.4;
      final heading = (stacked ? w * .17 : w * .087)
          .clamp(54, stacked ? 84 : 122)
          .toDouble();
      final copy = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(height: 2, width: 24, color: lime),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  'THE SNEAKER EDIT',
                  style: label.copyWith(
                    color: Colors.white,
                    letterSpacing: 2.3,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: stacked ? 12 : 20),
          Semantics(
            headingLevel: 1,
            label: 'Made to move.',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StoreEntrance(
                  child: Text(
                    'MADE TO',
                    style: display(heading, color: canvas),
                  ),
                ),
                StoreEntrance(
                  delayMs: 65,
                  child: Text('MOVE.', style: display(heading, color: lime)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Find your next pair for the court, the road or the everyday.',
            style: TextStyle(color: canvas, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 20),
          StoreAction(
            'Shop the collection',
            () => visit(context, '/shop'),
            light: true,
            icon: Icons.north_east,
          ),
        ],
      );
      final art = item == null
          ? const SizedBox.shrink()
          : CustomPaint(
              painter: const _CourtArtwork(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      stacked ? 12 : 0,
                      12,
                      stacked ? 16 : 25,
                      64,
                    ),
                    child: Semantics(
                      button: true,
                      label: 'View ${item.name}',
                      child: InkWell(
                        onTap: () => visit(
                          context,
                          productRoute(item),
                          arguments: flightTag,
                        ),
                        child: HeroMode(
                          enabled: !prefersReducedMotion(context),
                          child: Hero(
                            tag: flightTag,
                            child: _FloatingShoe(
                              image: item.image,
                              useParallax: !stacked && w >= 1024,
                              lift: stacked ? 4 : 7,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (list.length > 1)
                    Positioned(
                      top: 16,
                      right: side,
                      child: ExcludeSemantics(
                        child: Row(
                          children: [
                            for (var i = 0; i < list.length; i++)
                              AnimatedContainer(
                                duration: motion(context, 180),
                                width: i == active ? 26 : 10,
                                height: 3,
                                margin: const EdgeInsets.only(left: 4),
                                color: i == active
                                    ? ink
                                    : ink.withValues(alpha: .25),
                              ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    left: stacked ? side : 30,
                    right: stacked ? side : 30,
                    bottom: 12,
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              foregroundColor: ink,
                            ),
                            onPressed: () => visit(
                              context,
                              productRoute(item),
                              arguments: flightTag,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${collectionOf(item).toUpperCase()}   /   ${money(item.price)}',
                                  style: label.copyWith(
                                    color: ink,
                                    fontSize: 10,
                                  ),
                                ),
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: ink,
                                    fontSize: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (list.length > 1) ...[
                          _arrow(
                            Icons.arrow_back,
                            'Previous featured shoe',
                            () => setState(
                              () => index =
                                  (active + list.length - 1) % list.length,
                            ),
                          ),
                          const SizedBox(width: 5),
                          _arrow(
                            Icons.arrow_forward,
                            'Next featured shoe',
                            () => setState(
                              () => index = (active + 1) % list.length,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
      return ClipRect(
        child: ColoredBox(
          color: ink,
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(side, 24, side, 22),
                      child: copy,
                    ),
                    if (item != null)
                      SizedBox(
                        height: (w * .55 + 60).clamp(224, 352).toDouble(),
                        child: art,
                      ),
                  ],
                )
              : Stack(
                  children: [
                    SizedBox(
                      width: w * .46,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(side, 32, 26, 34),
                        child: copy,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      width: w * .54,
                      child: art,
                    ),
                  ],
                ),
        ),
      );
    },
  );
  Widget _arrow(IconData icon, String name, VoidCallback tap) =>
      IconButton.outlined(
        tooltip: name,
        onPressed: tap,
        style: IconButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: ink.withValues(alpha: .38)),
          minimumSize: const Size(48, 48),
        ),
        icon: Icon(icon, size: 17),
      );
}

class _FloatingShoe extends StatefulWidget {
  const _FloatingShoe({
    required this.image,
    required this.useParallax,
    required this.lift,
  });
  final String image;
  final bool useParallax;
  final double lift;

  @override
  State<_FloatingShoe> createState() => _FloatingShoeState();
}

class _FloatingShoeState extends State<_FloatingShoe> {
  final pointer = ValueNotifier(Offset.zero);

  @override
  void dispose() {
    pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = prefersReducedMotion(context);
    final interactive = widget.useParallax && !reduced;
    return LayoutBuilder(
      builder: (context, box) {
        return MouseRegion(
          onHover: interactive
              ? (event) {
                  if (event.kind != PointerDeviceKind.mouse) return;
                  final x = event.localPosition.dx / box.maxWidth - .5;
                  final y = event.localPosition.dy / box.maxHeight - .5;
                  pointer.value = Offset(x * 14, y * 8);
                }
              : null,
          onExit: (_) => pointer.value = Offset.zero,
          child: ValueListenableBuilder<Offset>(
            valueListenable: pointer,
            builder: (context, target, shoe) => TweenAnimationBuilder<Offset>(
              tween: Tween(
                begin: Offset.zero,
                end: interactive ? target : Offset.zero,
              ),
              duration: motion(context, 165),
              curve: Curves.easeOutCubic,
              builder: (_, offset, child) => Transform.translate(
                offset: interactive ? offset : Offset.zero,
                child: child,
              ),
              child: shoe,
            ),
            child: AnimatedSwitcher(
              duration: motion(context, 220),
              child: TweenAnimationBuilder<double>(
                key: ValueKey(widget.image),
                tween: Tween(begin: 0, end: 1),
                duration: motion(context, 1500),
                builder: (_, progress, child) {
                  // A single lift and landing keeps the resting storefront idle.
                  final lift = reduced
                      ? 0.0
                      : -widget.lift * math.sin(progress * math.pi);
                  return Transform.translate(
                    offset: Offset(0, lift),
                    child: child,
                  );
                },
                child: Transform.rotate(
                  angle: -.18,
                  child: RepaintBoundary(
                    child: SizedBox.expand(child: ProductPhoto(widget.image)),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CourtArtwork extends CustomPainter {
  const _CourtArtwork();
  @override
  void paint(Canvas c, Size s) {
    final bounds = Offset.zero & s;
    c.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xfff2f2d6), Color(0xffdce5bc), Color(0xffb1c2a0)],
          stops: [0, .54, 1],
        ).createShader(bounds),
    );
    c.save();
    c.clipRect(bounds);
    c.translate(s.width * .57, s.height * .39);
    c.rotate(-math.pi / 7);
    final radius = s.shortestSide * .47;
    final line = Paint()
      ..color = canvas.withValues(alpha: .66)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final scale in [.64, 1.65, 1.71]) {
      c.drawCircle(Offset.zero, radius * scale, line);
    }
    c.drawLine(Offset(0, -s.longestSide), Offset(0, s.longestSide), line);
    c.restore();
  }

  @override
  bool shouldRepaint(_CourtArtwork old) => false;
}
