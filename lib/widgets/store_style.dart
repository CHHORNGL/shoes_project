import 'package:material_ui/material_ui.dart';

const ink = Color(0xff141615);
const blue = Color(0xff263fc7);
const lime = Color(0xffddff59);
const stone = Color(0xfff2f2ee);
const muted = Color(0xff59605b);
const hairline = Color(0xffd8dad3);
const canvas = Color(0xfffcfcf8);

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
Duration motion(BuildContext context, [int milliseconds = 220]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);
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
      Text('STRIDE', style: display(size, color: color)),
    ],
  );
}

class StoreAction extends StatelessWidget {
  const StoreAction(
    this.text,
    this.onTap, {
    super.key,
    this.light = false,
    this.icon = Icons.arrow_forward,
  });
  final String text;
  final VoidCallback? onTap;
  final bool light;
  final IconData icon;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      backgroundColor: light ? lime : ink,
      foregroundColor: light ? ink : Colors.white,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      shape: const RoundedRectangleBorder(),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: Text(text)),
        const SizedBox(width: 18),
        Icon(icon, size: 18),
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
  });
  final String path;
  final String? description;
  final BoxFit fit;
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
    return Image(
      image: provider,
      fit: fit,
      semanticLabel: description,
      excludeFromSemantics: description == null,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: muted,
          semanticLabel: 'Image unavailable',
        ),
      ),
    );
  }
}

class PageIntro extends StatelessWidget {
  const PageIntro(this.eyebrow, this.title, {super.key});
  final String eyebrow, title;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(eyebrow.toUpperCase(), style: label.copyWith(color: muted)),
      const SizedBox(height: 8),
      Semantics(
        header: true,
        child: Text(
          title,
          style: display(MediaQuery.sizeOf(context).width < 600 ? 44 : 64),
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 44),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        const SizedBox(height: 8),
        Text(message),
        const SizedBox(height: 20),
        StoreAction(action, onTap),
      ],
    ),
  );
}
