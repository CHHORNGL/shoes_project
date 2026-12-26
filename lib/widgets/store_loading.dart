import 'package:material_ui/material_ui.dart';

import 'store_motion.dart';
import 'store_style.dart';

class _Bone extends StatelessWidget {
  const _Bone({this.width, this.height});
  final double? width, height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: const ColoredBox(color: stone),
  );
}

class LoadingCard extends StatelessWidget {
  const LoadingCard({super.key, required this.announce});
  final bool announce;

  @override
  Widget build(BuildContext context) => Semantics(
    label: announce ? 'Loading footwear' : null,
    liveRegion: announce,
    excludeSemantics: true,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SizedBox.expand(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: stone,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
          ),
        ),
        SizedBox(height: 12),
        _Bone(width: 64, height: 8),
        SizedBox(height: 8),
        FractionallySizedBox(widthFactor: .66, child: _Bone(height: 15)),
        SizedBox(height: 8),
        _Bone(width: 40, height: 10),
        SizedBox(height: 16),
      ],
    ),
  );
}

class LoadingProduct extends StatelessWidget {
  const LoadingProduct({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    const image = AspectRatio(aspectRatio: 1.28, child: _Bone());
    const details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Bone(width: 72, height: 10),
        SizedBox(height: 12),
        FractionallySizedBox(widthFactor: .76, child: _Bone(height: 38)),
        SizedBox(height: 18),
        _Bone(width: 68, height: 20),
      ],
    );
    return Semantics(
      liveRegion: true,
      label: 'Loading product details',
      excludeSemantics: true,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                gutter(width),
                68,
                gutter(width),
                32,
              ),
              child: width >= 800
                  ? const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: image),
                        SizedBox(width: 48),
                        Expanded(flex: 4, child: details),
                      ],
                    )
                  : const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [image, SizedBox(height: 25), details],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class CatalogRefreshIndicator extends StatelessWidget {
  const CatalogRefreshIndicator({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Refreshing footwear',
    liveRegion: true,
    excludeSemantics: true,
    child: prefersReducedMotion(context)
        ? const _Bone(width: double.infinity, height: 4)
        : const LinearProgressIndicator(),
  );
}
