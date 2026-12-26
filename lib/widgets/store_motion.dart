import 'package:material_ui/material_ui.dart';

bool prefersReducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    MediaQuery.reduceMotionOf(context);

Duration motion(BuildContext context, [int milliseconds = 220]) =>
    prefersReducedMotion(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

/// A single short entrance. Cached sliver children wait for their first
/// visible layout. Content stays hit-testable and readable throughout.
class StoreEntrance extends StatefulWidget {
  const StoreEntrance({
    super.key,
    required this.child,
    this.visible = true,
    this.delayMs = 0,
    this.distance = 7,
  });

  final Widget child;
  final bool visible;
  final int delayMs;
  final double distance;

  @override
  State<StoreEntrance> createState() => _StoreEntranceState();
}

class _StoreEntranceState extends State<StoreEntrance> {
  bool entered = false;

  @override
  Widget build(BuildContext context) {
    final reduced = prefersReducedMotion(context);
    entered = entered || widget.visible || reduced;
    const travelMs = 240;
    final total = travelMs + widget.delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: entered ? 1 : 0),
      duration: motion(context, total),
      curve: Interval(widget.delayMs / total, 1, curve: Curves.easeOutCubic),
      child: widget.child,
      builder: (_, value, child) {
        final progress = reduced ? 1.0 : value;
        return Transform.translate(
          offset: Offset(0, widget.distance * (1 - progress)),
          child: Opacity(
            opacity: .82 + .18 * progress,
            alwaysIncludeSemantics: true,
            child: child,
          ),
        );
      },
    );
  }
}

class SectionReveal extends StatelessWidget {
  const SectionReveal({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (_, constraints) => SliverToBoxAdapter(
      child: StoreEntrance(
        visible: constraints.remainingPaintExtent > 0,
        child: child,
      ),
    ),
  );
}

/// The first icon is static. A change of state springs the new glyph into place.
class FeedbackIcon extends StatelessWidget {
  const FeedbackIcon(this.icon, {super.key, this.size});
  final IconData icon;
  final double? size;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: motion(context, 190),
    reverseDuration: motion(context, 105),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(
          begin: .78,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOutBack)).animate(animation),
        child: child,
      ),
    ),
    child: Icon(icon, key: ValueKey(icon), size: size),
  );
}
