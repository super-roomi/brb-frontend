import 'package:flutter/material.dart';

import '../api/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'rating_stars.dart';
import 'shop_image.dart';

class ShopCard extends StatelessWidget {
  final ShopSummary shop;
  final VoidCallback onTap;

  const ShopCard({super.key, required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ShopImage(url: shop.imageUrl),
                ),
                if (shop.isFeatured)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      color: Palette.charcoal,
                      child: Text(
                        AppLocalizations.of(context).featured,
                        style: text.labelSmall?.copyWith(color: Palette.goldSoft),
                      ),
                    ),
                  ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: RatingStars(rating: shop.ratingAvg, size: 13),
                  ),
                ),
                // "Bring a friend" deal badge — bottom-left over the image, so
                // it reads as a promotion on the shop without crowding the
                // FEATURED tag or the rating.
                if (shop.hasReferralDeal)
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Palette.gold,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.group, size: 13, color: Palette.charcoal),
                          const SizedBox(width: 5),
                          Text(
                            AppLocalizations.of(context).friendDeal,
                            style: text.labelSmall?.copyWith(
                              color: Palette.charcoal,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(shop.name, style: text.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    shop.description,
                    style: text.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 15, color: Palette.inkFaint),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${shop.address} · ${shop.city.name}'.toUpperCase(),
                          style: text.labelSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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
