import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/aqari_dataset_locations.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class AqariMapSelectionResult {
  final double latitude;
  final double longitude;
  final String governorate;
  final String city;

  const AqariMapSelectionResult({
    required this.latitude,
    required this.longitude,
    required this.governorate,
    required this.city,
  });
}

/// Interactive Egypt real-estate OpenStreetMap popup allowing users to pan, zoom,
/// tap to drop a pin anywhere in Egypt, switch dataset cities, and Save.
Future<AqariMapSelectionResult?> showAqariInteractiveMapDialog(
  BuildContext context, {
  String initialGovernorate = 'Cairo',
  String initialCity = 'New Cairo',
  double? initialLat,
  double? initialLng,
}) {
  final fallback = AqariDatasetLocations.coordinatesFor(
    initialGovernorate,
    initialCity,
  );
  return showDialog<AqariMapSelectionResult>(
    context: context,
    builder: (ctx) => _AqariInteractiveMapDialog(
      initialGovernorate: initialGovernorate,
      initialCity: initialCity,
      initialCenter: LatLng(
        initialLat ?? fallback.latitude,
        initialLng ?? fallback.longitude,
      ),
    ),
  );
}

class _AqariInteractiveMapDialog extends StatefulWidget {
  final String initialGovernorate;
  final String initialCity;
  final LatLng initialCenter;

  const _AqariInteractiveMapDialog({
    required this.initialGovernorate,
    required this.initialCity,
    required this.initialCenter,
  });

  @override
  State<_AqariInteractiveMapDialog> createState() =>
      _AqariInteractiveMapDialogState();
}

class _AqariInteractiveMapDialogState
    extends State<_AqariInteractiveMapDialog> {
  final MapController _mapCtrl = MapController();
  late LatLng _pin = widget.initialCenter;
  late String _gov = widget.initialGovernorate;
  late String _city = widget.initialCity;
  double _zoom = 12.5;

  static const List<(String gov, String city)> _quickEgyptianHubs = [
    ('Cairo', 'New Cairo'),
    ('Cairo', 'New Capital City'),
    ('Giza', 'Sheikh Zayed'),
    ('Giza', '6th of October'),
    ('Alexandria', 'Smoha'),
    ('Matruh', 'North Coast'),
    ('Red Sea', 'Gouna'),
    ('Suez', 'Ain Sukhna'),
  ];

  void _jumpTo(String gov, String city) {
    final pos = AqariDatasetLocations.coordinatesFor(gov, city);
    setState(() {
      _gov = gov;
      _city = city;
      _pin = pos;
      _zoom = 13.0;
    });
    _mapCtrl.move(pos, _zoom);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 560,
        height: 540,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              color: AqariColors.primaryContainer,
              child: Row(
                children: [
                  const Icon(
                    Icons.map_outlined,
                    color: AqariColors.secondaryFixed,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'Egypt Interactive Property Map',
                            'خريطة مصر التفاعلية للعقار',
                          ),
                          style: AqariTypography.labelLg
                              .copyWith(color: Colors.white),
                        ),
                        Text(
                          tr(
                            'Tap anywhere on the map or pick a city, then press Save',
                            'اضغط على الخريطة أو اختر مدينة ثم اضغط حفظ',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                scrollDirection: Axis.horizontal,
                itemCount: _quickEgyptianHubs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, i) {
                  final hub = _quickEgyptianHubs[i];
                  final active = _city == hub.$2;
                  return ChoiceChip(
                    label: Text(
                      AqariDatasetLocations.localizedCity(hub.$2),
                      style: AqariTypography.labelSm.copyWith(
                        color: active ? Colors.white : AqariColors.primary,
                      ),
                    ),
                    selected: active,
                    selectedColor: AqariColors.primaryContainer,
                    backgroundColor: AqariColors.surfaceContainerLow,
                    onSelected: (_) => _jumpTo(hub.$1, hub.$2),
                  );
                },
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapCtrl,
                    options: MapOptions(
                      initialCenter: _pin,
                      initialZoom: _zoom,
                      minZoom: 5.0,
                      maxZoom: 18.0,
                      onTap: (_, latLng) {
                        setState(() => _pin = latLng);
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.aqari.app',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _pin,
                            width: 44,
                            height: 44,
                            child: const Icon(
                              Icons.location_on,
                              size: 40,
                              color: AqariColors.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  PositionedDirectional(
                    end: 10,
                    bottom: 12,
                    child: Column(
                      children: [
                        FloatingActionButton.small(
                          heroTag: 'map_zoom_in',
                          backgroundColor: AqariColors.surfaceContainerLowest,
                          foregroundColor: AqariColors.primary,
                          onPressed: () {
                            setState(() => _zoom = (_zoom + 1).clamp(5.0, 18.0));
                            _mapCtrl.move(_pin, _zoom);
                          },
                          child: const Icon(Icons.add),
                        ),
                        const SizedBox(height: 6),
                        FloatingActionButton.small(
                          heroTag: 'map_zoom_out',
                          backgroundColor: AqariColors.surfaceContainerLowest,
                          foregroundColor: AqariColors.primary,
                          onPressed: () {
                            setState(() => _zoom = (_zoom - 1).clamp(5.0, 18.0));
                            _mapCtrl.move(_pin, _zoom);
                          },
                          child: const Icon(Icons.remove),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              color: AqariColors.surfaceContainerLow,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${AqariDatasetLocations.localizedCity(_city)}, ${AqariDatasetLocations.localizedGovernorate(_gov)}',
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'GPS: ${_pin.latitude.toStringAsFixed(5)}, ${_pin.longitude.toStringAsFixed(5)}',
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(tr('Cancel', 'إلغاء')),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AqariColors.primaryContainer,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(
                        AqariMapSelectionResult(
                          latitude: _pin.latitude,
                          longitude: _pin.longitude,
                          governorate: _gov,
                          city: _city,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check, size: 17),
                    label: Text(tr('Save', 'حفظ')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Embedded live map preview card used inside Property Location & Filters screens.
class AqariEmbeddedMapPreview extends StatelessWidget {
  final LatLng center;
  final double height;
  final String label;
  final VoidCallback onTap;

  const AqariEmbeddedMapPreview({
    super.key,
    required this.center,
    required this.label,
    required this.onTap,
    this.height = 148,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AqariColors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: FlutterMap(
                key: ValueKey('${center.latitude}_${center.longitude}'),
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 12.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.aqari.app',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: center,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          size: 36,
                          color: AqariColors.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AqariColors.primaryContainer.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.pin_drop,
                            size: 16,
                            color: AqariColors.secondaryFixed,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              label,
                              style: AqariTypography.labelSm.copyWith(
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tr('Open Map', 'افتح الخريطة'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondaryFixed,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
