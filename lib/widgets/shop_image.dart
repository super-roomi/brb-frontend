import 'package:flutter/material.dart';

import '../theme.dart';

/// Network image with a quiet placeholder/fallback so missing images never
/// break the layout.
///
/// Decodes only to the size actually shown: `cacheWidth` caps the decoded
/// bitmap at the display width × device pixel ratio, so a 4000px photo shown
/// as a 64px thumbnail no longer costs a full-size decode + megabytes of
/// image-cache memory.
class ShopImage extends StatelessWidget {
  final String? url;

  /// Logical (dp) width the image is displayed at. Defaults to the screen
  /// width, which matches the full-bleed card/header usages.
  final double? displayWidth;

  const ShopImage({super.key, required this.url, this.displayWidth});

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return const _Fallback();
    final logicalWidth = displayWidth ?? MediaQuery.sizeOf(context).width;
    final cacheWidth =
        (logicalWidth * MediaQuery.devicePixelRatioOf(context)).round();
    return Image.network(
      u,
      fit: BoxFit.cover,
      // ResizeImage under the hood; never upscales past the source size.
      cacheWidth: cacheWidth,
      // Keep the last frame during a re-fetch instead of flashing the fallback.
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const _Fallback(),
      errorBuilder: (context, error, stack) => const _Fallback(),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE9E8E7),
      alignment: Alignment.center,
      child: const Icon(Icons.content_cut, size: 36, color: Palette.inkFaint),
    );
  }
}
