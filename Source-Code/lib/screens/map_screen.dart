import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../data/heritage_data.dart';
import '../models/heritage_item.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../widgets/heritage_image.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final TransformationController _transform = TransformationController();
  String _selectedRegion = 'All Regions';
  String _selectedType = 'All Pins';
  MapPin? _selectedPin;

  @override
  void initState() {
    super.initState();
    if (HeritageData.mapPins.isNotEmpty) {
      _selectedPin = HeritageData.mapPins.first;
    }
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transform.value = Matrix4.identity();
  }

  void _zoomBy(double factor) {
    final current = _transform.value.clone();
    final nextScale = (current.getMaxScaleOnAxis() * factor).clamp(1.0, 4.5);
    final applied = nextScale / current.getMaxScaleOnAxis();
    if ((applied - 1.0).abs() < 0.001) return;
    current.scaleByDouble(applied, applied, 1.0, 1.0);
    _transform.value = current;
  }

  Color _pinColor(String type) => switch (type) {
        'Temple' => const Color(0xFFEA580C),
        'Monument' => const Color(0xFF2563EB),
        _ => const Color(0xFF0D9488),
      };

  List<MapPin> get _visiblePins => HeritageData.mapPins.where((p) {
        if (_selectedRegion != 'All Regions' && p.region != _selectedRegion) return false;
        if (_selectedType != 'All Pins' && p.type != _selectedType) return false;
        return true;
      }).toList();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final pins = _visiblePins;
    final activePin = (_selectedPin != null && pins.any((p) => p.id == _selectedPin!.id))
        ? _selectedPin
        : (pins.isNotEmpty ? pins.first : null);
    final linkedItem = activePin != null ? state.repository.findById(activePin.itemId) : null;

    return Column(
      children: [
        // Header & Filters
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.tr('mapTitle'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${pins.length} pins · ${state.tr('mapSub')}',
                      style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _resetZoom,
                icon: const Icon(Icons.my_location_rounded, size: 16),
                label: Text(state.tr('resetMap')),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: AppConstants.regions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final r = AppConstants.regions[index];
              final sel = r == _selectedRegion;
              return ChoiceChip(
                label: Text(r, style: const TextStyle(fontSize: 12)),
                selected: sel,
                onSelected: (_) => setState(() {
                  _selectedRegion = r;
                  _resetZoom();
                }),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 36,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: AppConstants.pinTypes.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final t = AppConstants.pinTypes[index];
              final sel = t == _selectedType;
              return FilterChip(
                avatar: t == 'All Pins'
                    ? null
                    : CircleAvatar(radius: 5, backgroundColor: _pinColor(t)),
                label: Text(t, style: const TextStyle(fontSize: 11.5)),
                selected: sel,
                onSelected: (_) => setState(() => _selectedType = t),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // Interactive Zoomable India Map Canvas
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  InteractiveViewer(
                    transformationController: _transform,
                    minScale: 1.0,
                    maxScale: 4.5,
                    boundaryMargin: const EdgeInsets.all(60),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 600 / 660,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final scaleX = constraints.maxWidth / 600;
                            final scaleY = constraints.maxHeight / 660;
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _IndiaOutlinePainter(
                                      fillColor: scheme.brightness == Brightness.dark
                                          ? const Color(0xFF1E3A5F)
                                          : const Color(0xFFDBEAFE),
                                      strokeColor: scheme.primary,
                                    ),
                                  ),
                                ),
                                for (final pin in pins)
                                  Positioned(
                                    left: pin.x * scaleX - 13,
                                    top: pin.y * scaleY - 13,
                                    child: GestureDetector(
                                      onTap: () => setState(() => _selectedPin = pin),
                                      child: Tooltip(
                                        message: '${pin.label} (${pin.place})',
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 180),
                                          width: activePin?.id == pin.id ? 26 : 18,
                                          height: activePin?.id == pin.id ? 26 : 18,
                                          decoration: BoxDecoration(
                                            color: _pinColor(pin.type),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: activePin?.id == pin.id ? 3 : 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.25),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: activePin?.id == pin.id
                                              ? const Icon(Icons.place_rounded, color: Colors.white, size: 14)
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  // Zoom controls overlay
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Column(
                      children: [
                        _MapControlButton(icon: Icons.add_rounded, tooltip: 'Zoom in', onTap: () => _zoomBy(1.35)),
                        const SizedBox(height: 6),
                        _MapControlButton(icon: Icons.remove_rounded, tooltip: 'Zoom out', onTap: () => _zoomBy(0.74)),
                        const SizedBox(height: 6),
                        _MapControlButton(icon: Icons.refresh_rounded, tooltip: 'Reset zoom', onTap: _resetZoom),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Selected Pin Details Card
        if (activePin != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    if (linkedItem != null)
                      HeritageImage(
                        assetPath: linkedItem.imagePath,
                        width: 74,
                        height: 74,
                        cacheWidth: 240,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _pinColor(activePin.type).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  activePin.type,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: _pinColor(activePin.type),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${activePin.lat.toStringAsFixed(2)}°N, ${activePin.lng.toStringAsFixed(2)}°E',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            activePin.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            activePin.place,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                          ),
                          if (linkedItem != null) ...[
                            const SizedBox(height: 6),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 28),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () => Navigator.of(context).pushNamed(
                                AppRoutes.photoDetail,
                                arguments: linkedItem,
                              ),
                              child: Text('${state.tr('openDetails')} →'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        onPressed: onTap,
        icon: Icon(icon, size: 19),
      ),
    );
  }
}

class _IndiaOutlinePainter extends CustomPainter {
  _IndiaOutlinePainter({required this.fillColor, required this.strokeColor});

  final Color fillColor;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = HeritageData.indiaOutlinePoints;
    if (pts.isEmpty) return;

    final sx = size.width / 600;
    final sy = size.height / 660;
    final path = Path()..moveTo(pts.first[0] * sx, pts.first[1] * sy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i][0] * sx, pts[i][1] * sy);
    }
    path.close();

    // Subtle ocean grid lines
    final gridPaint = Paint()
      ..color = strokeColor.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 60) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (double x = 0; x < size.width; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _IndiaOutlinePainter oldDelegate) =>
      oldDelegate.fillColor != fillColor || oldDelegate.strokeColor != strokeColor;
}
