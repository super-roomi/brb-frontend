import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';

/// OpenStreetMap card with a gold pin on the shop, plus an "Open in Maps"
/// action that hands off to the platform's map app.
class ShopMap extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String shopName;

  const ShopMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.shopName,
  });

  Future<void> _openExternal() async {
    // geo: works on Android; Apple Maps URL covers iOS. Try geo first, fall
    // back to the universal Apple/Google links.
    final geo = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude(${Uri.encodeComponent(shopName)})');
    if (await canLaunchUrl(geo)) {
      await launchUrl(geo);
      return;
    }
    final apple = Uri.parse(
        'https://maps.apple.com/?q=${Uri.encodeComponent(shopName)}&ll=$latitude,$longitude');
    await launchUrl(apple, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final point = LatLng(latitude, longitude);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 180,
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: point,
                    initialZoom: 15.5,
                    interactionOptions: const InteractionOptions(
                      // Scroll stays with the page; pinch-zoom still works.
                      flags: InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.barberapp.barberMobile',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: point,
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: const Icon(
                            Icons.location_pin,
                            size: 44,
                            color: Palette.goldDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // Border overlay to match the card language.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: Palette.border),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _openExternal,
          icon: const Icon(Icons.map_outlined, size: 18),
          label: Text(l.openInMaps.toUpperCase()),
        ),
      ],
    );
  }
}
