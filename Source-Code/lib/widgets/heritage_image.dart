import 'package:material_ui/material_ui.dart';

/// Memory-safe local asset photograph with loading indicator and graceful error fallback.
class HeritageImage extends StatelessWidget {
  const HeritageImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.cacheWidth = 640,
    this.borderRadius,
  });

  final String assetPath;
  final BoxFit fit;
  final double? width;
  final double? height;
  final int? cacheWidth;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final img = Image.asset(
      assetPath,
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSync) {
        if (wasSync || frame != null) {
          return child;
        }
        return Container(
          width: width,
          height: height,
          color: scheme.surfaceContainerHighest,
          child: Center(
            child: Icon(
              Icons.photo_outlined,
              size: 26,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.45),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stack) => Container(
        width: width,
        height: height,
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant, size: 28),
            const SizedBox(height: 4),
            Text(
              'Image unavailable',
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}
