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

  const ShopMap({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  Future<void> _openExternal() async {
    final ll = '$latitude,$longitude';
    // Preference order — the first the device can actually open wins:
    //   1. Waze (both platforms) — the default.
    //   2. Google Maps' own iOS scheme. canLaunchUrl is false for it on Android
    //      (no such scheme there), so this is skipped and the universal link
    //      below handles Android.
    //   3. Google Maps universal link — opens the Google Maps app when it's
    //      installed (an app link on Android, a universal link on iOS) and its
    //      website otherwise, so there's always somewhere to land.
    //
    // canLaunchUrl only reports the app schemes correctly because the platform
    // manifests declare them (Android <queries>, iOS LSApplicationQueriesSchemes);
    // without those it returns false even when the app is installed.
    for (final uri in [
      Uri.parse('waze://?ll=$ll&navigate=yes'),
      Uri.parse('comgooglemaps://?q=$ll'),
    ]) {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }
    await launchUrl(
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$ll'),
      mode: LaunchMode.externalApplication,
    );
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
