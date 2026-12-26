import 'package:material_ui/material_ui.dart';

import 'store_motion.dart';

const ink = Color(0xff202420);
const olive = Color(0xff4f5b4b);
const lime = Color(0xffd9f274);
const stone = Color(0xfff0eee7);
const muted = Color(0xff666960);
const hairline = Color(0xffe3e0d7);
const canvas = Color(0xfffbf9f3);

BoxDecoration photoSurface(Color tone) => BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.lerp(tone, canvas, .56)!,
      tone,
      Color.lerp(tone, olive, .13)!,
    ],
  ),
  borderRadius: BorderRadius.circular(10),
);

TextStyle display(double size, {Color color = ink}) => TextStyle(
  fontFamily: 'Track',
  fontStyle: FontStyle.italic,
  fontWeight: FontWeight.w700,
  height: .98,
  fontSize: size,
  letterSpacing: -size * .044,
  color: color,
);
const label = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.6,
  height: 1.4,
);
String money(double value) => '\$${value.toStringAsFixed(2)}';
double gutter(double width) =>
    width < 600 ? 18 : (width * .046).clamp(28, 84).toDouble();

class Brand extends StatelessWidget {
  const Brand({super.key, this.color = ink, this.size = 30});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Transform(
        transform: Matrix4.skewX(-.35),
        alignment: Alignment.center,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final h in [.36, .55, .76])
              Container(
                width: size * .16,
                height: size * h,
                margin: EdgeInsets.only(right: size * .055),
                color: color,
              ),
          ],
        ),
      ),
      SizedBox(width: size * .18),
      Text(
        'STRIDE',
        textScaler: TextScaler.noScaling,
        style: display(size, color: color),
      ),
    ],
  );
}

class StoreAction extends StatelessWidget {
  const StoreAction(
    this.text,
    this.onTap, {
    super.key,
    this.light = false,
    this.icon,
  });
  final String text;
  final VoidCallback? onTap;
  final bool light;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      backgroundColor: light ? lime : ink,
      foregroundColor: light ? ink : Colors.white,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      animationDuration: motion(context, 140),
      foregroundBuilder: (context, states, child) {
        final scale = states.contains(WidgetState.pressed)
            ? .966
            : states.contains(WidgetState.hovered)
            ? 1.018
            : 1.0;
        return AnimatedScale(
          scale: prefersReducedMotion(context) ? 1 : scale,
          duration: motion(context, 120),
          curve: Curves.easeOutCubic,
          child: child,
        );
      },
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: Text(text)),
        if (icon case final value?) ...[
          const SizedBox(width: 14),
          FeedbackIcon(value, size: 18),
        ],
      ],
    ),
  );
}

class ProductPhoto extends StatelessWidget {
  const ProductPhoto(
    this.path, {
    super.key,
    this.description,
    this.fit = BoxFit.contain,
    this.flightTag,
  });
  final String path;
  final String? description;
  final BoxFit fit;
  final Object? flightTag;
  static const _webp = {
    'assets/images/shoe2.png': 'assets/catalog/shoe2.webp',
    'assets/images/shoe4.png': 'assets/catalog/shoe4.webp',
    'assets/images/shoe5.webp': 'assets/catalog/shoe5.webp',
  };
  @override
  Widget build(BuildContext context) {
    final remote = Uri.tryParse(path);
    final provider = remote != null && {'https', 'http'}.contains(remote.scheme)
        ? NetworkImage(path) as ImageProvider
        : AssetImage(_webp[path] ?? path);
    final image = Image(
      image: provider,
      fit: fit,
      semanticLabel: description,
      excludeFromSemantics: description == null,
      filterQuality: FilterQuality.medium,
      frameBuilder: provider is NetworkImage
          ? (context, child, frame, cached) {
              if (cached) return child;
              return AnimatedSwitcher(
                duration: motion(context, 160),
                child: frame == null
                    ? const FractionallySizedBox(
                        widthFactor: .68,
                        heightFactor: .32,
                        child: ColoredBox(color: Color(0x20777b70)),
                      )
                    : child,
              );
            }
          : null,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: muted,
          semanticLabel: 'Image unavailable',
        ),
      ),
    );
    final tag = flightTag;
    return tag != null && !prefersReducedMotion(context)
        ? Hero(tag: tag, child: image)
        : image;
  }
}

class PageIntro extends StatelessWidget {
  const PageIntro(this.eyebrow, this.title, {super.key});
  final String eyebrow, title;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const SizedBox(width: 22, height: 3, child: ColoredBox(color: olive)),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              eyebrow.toUpperCase(),
              style: label.copyWith(color: muted),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Semantics(
        header: true,
        label: title,
        child: ExcludeSemantics(
          child: Text(
            title,
            style: display(MediaQuery.sizeOf(context).width < 600 ? 44 : 64),
          ),
        ),
      ),
    ],
  );
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel(
    this.title,
    this.message,
    this.action,
    this.onTap, {
    super.key,
  });
  final String title, message, action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => StoreEntrance(
    distance: 5,
    child: Container(
      width: double.infinity,
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 20 : 32),
      decoration: const BoxDecoration(
        color: stone,
        border: Border(left: BorderSide(color: olive, width: 3)),
      ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              label: title,
              child: ExcludeSemantics(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              label: message,
              child: ExcludeSemantics(child: Text(message)),
            ),
            const SizedBox(height: 20),
            StoreAction(action, onTap),
          ],
        ),
      ),
    ),
  );
}
