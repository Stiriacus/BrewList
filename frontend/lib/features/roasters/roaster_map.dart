import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/roaster.dart';
import '../../data/settings_store.dart';
import '../../l10n/l10n.dart';

/// Beige/Sepia-Farbfilter für OpenStreetMap-Kacheln.
const _sepia = ColorFilter.matrix(<double>[
  0.393 * 0.55 + 0.45, 0.769 * 0.55, 0.189 * 0.55, 0, 6, //
  0.349 * 0.55, 0.686 * 0.55 + 0.45, 0.168 * 0.55, 0, 2,
  0.272 * 0.55, 0.534 * 0.55, 0.131 * 0.55 + 0.45, 0, -6,
  0, 0, 0, 1, 0,
]);

/// Dunkle Karte: Helligkeit invertiert und warm getönt (Espresso-Palette).
/// Land (#F2EFE9) → #261F1B, Straßen (weiß) → #18140F, Wasser (#AAD3DF) → #483A33.
const _espresso = ColorFilter.matrix(<double>[
  -0.875 * 0.30, -0.875 * 0.59, -0.875 * 0.11, 0, 247, //
  -0.69 * 0.30, -0.69 * 0.59, -0.69 * 0.11, 0, 196,
  -0.625 * 0.30, -0.625 * 0.59, -0.625 * 0.11, 0, 176,
  0, 0, 0, 1, 0,
]);

class CopperPin extends StatelessWidget {
  const CopperPin({super.key, this.selected = false});
  final bool selected;

  @override
  Widget build(BuildContext context) => Icon(
        Icons.location_on,
        size: selected ? 46 : 36,
        color: selected ? KColors.text : KColors.copper,
        shadows: const [Shadow(color: Color(0x552D1E14), blurRadius: 4, offset: Offset(0, 2))],
      );
}

/// Stilisierte Karte mit kupfernen Pins; Klick auf Pin selektiert die Rösterei.
class RoasterMap extends ConsumerStatefulWidget {
  const RoasterMap({
    super.key,
    required this.roasters,
    this.selectedId,
    this.onSelect,
    this.onTapMap,
    this.picked,
  });

  final List<Roaster> roasters;
  final String? selectedId;
  final ValueChanged<Roaster>? onSelect;

  /// Für die Koordinaten-Auswahl im Formular.
  final ValueChanged<LatLng>? onTapMap;
  final LatLng? picked;

  @override
  ConsumerState<RoasterMap> createState() => _RoasterMapState();
}

class _RoasterMapState extends ConsumerState<RoasterMap> {
  final _controller = MapController();
  bool _ready = false;

  @override
  void didUpdateWidget(RoasterMap old) {
    super.didUpdateWidget(old);
    if (_ready && widget.selectedId != null && widget.selectedId != old.selectedId) {
      final r = widget.roasters.where((e) => e.id == widget.selectedId && e.hasLocation).firstOrNull;
      if (r != null) _controller.move(LatLng(r.latitude!, r.longitude!), _controller.camera.zoom < 6 ? 6 : _controller.camera.zoom);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  MapOptions _options() {
    final pts = [
      for (final r in widget.roasters)
        if (r.hasLocation) LatLng(r.latitude!, r.longitude!),
      ?widget.picked,
    ];
    if (pts.length >= 2) {
      return MapOptions(
        initialCameraFit: CameraFit.coordinates(coordinates: pts, padding: const EdgeInsets.all(48), maxZoom: 9),
        onTap: widget.onTapMap == null ? null : (_, p) => widget.onTapMap!(p),
        onMapReady: () => _ready = true,
        backgroundColor: KColors.sand,
      );
    }
    return MapOptions(
      initialCenter: pts.firstOrNull ?? const LatLng(51.2, 10.4),
      initialZoom: pts.isEmpty ? 4.5 : 10,
      onTap: widget.onTapMap == null ? null : (_, p) => widget.onTapMap!(p),
      onMapReady: () => _ready = true,
      backgroundColor: KColors.sand,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tileUrl = ref.watch(settingsProvider.select((s) => s.tileUrl));
    return ClipRRect(
      borderRadius: KRadius.surfaceBr,
      child: DecoratedBox(
        decoration: BoxDecoration(color: KColors.sand),
        child: Stack(children: [
          FlutterMap(
            mapController: _controller,
            options: _options(),
            children: [
              ColorFiltered(
                colorFilter: KColors.isDark ? _espresso : _sepia,
                child: TileLayer(urlTemplate: tileUrl, userAgentPackageName: 'de.brewlist.app', maxZoom: 19),
              ),
              MarkerLayer(markers: [
                for (final r in widget.roasters)
                  if (r.hasLocation)
                    Marker(
                      point: LatLng(r.latitude!, r.longitude!),
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: Tooltip(
                        message: r.name,
                        child: GestureDetector(
                          onTap: widget.onSelect == null ? null : () => widget.onSelect!(r),
                          child: CopperPin(selected: r.id == widget.selectedId),
                        ),
                      ),
                    ),
                if (widget.picked != null)
                  Marker(
                    point: widget.picked!,
                    width: 48,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: const CopperPin(selected: true),
                  ),
              ]),
            ],
          ),
          Positioned(
            right: 6,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: KColors.surface.withValues(alpha: 0.85), borderRadius: KRadius.controlBr),
              child: Text(context.l10n.roastersMapAttribution, style: TextStyle(fontSize: 10.5, color: KColors.muted)),
            ),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: Column(children: [
              _MapButton(icon: Icons.add, tooltip: context.l10n.roastersZoomIn, onTap: () => _controller.move(_controller.camera.center, _controller.camera.zoom + 1)),
              const SizedBox(height: 6),
              _MapButton(icon: Icons.remove, tooltip: context.l10n.roastersZoomOut, onTap: () => _controller.move(_controller.camera.center, _controller.camera.zoom - 1)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: KColors.surface,
        shape: RoundedRectangleBorder(borderRadius: KRadius.controlBr, side: BorderSide(color: KColors.border)),
        child: IconButton(tooltip: tooltip, onPressed: onTap, icon: Icon(icon)),
      );
}
