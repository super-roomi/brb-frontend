import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:simple_icons/simple_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/models.dart';
import '../api/repository.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/rating_stars.dart';
import '../widgets/shop_image.dart';
import '../widgets/shop_map.dart';
import '../widgets/sign_in_gate.dart';
import 'booking_screen.dart';
import 'double_booking_screen.dart';
import 'review_screen.dart';

class ShopDetailScreen extends StatefulWidget {
  final String shopId;

  const ShopDetailScreen({super.key, required this.shopId});

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen> {
  late Future<ShopDetail> _shopFuture = Repository.instance.shop(widget.shopId);
  late Future<List<Review>> _reviewsFuture = Repository.instance.reviews(widget.shopId);

  void _reload() {
    setState(() {
      _shopFuture = Repository.instance.shop(widget.shopId);
      _reviewsFuture = Repository.instance.reviews(widget.shopId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<ShopDetail>(
        future: _shopFuture,
        builder: (context, snapshot) => AsyncView<ShopDetail>(
          snapshot: snapshot,
          onRetry: _reload,
          builder: (shop) => _ShopDetailBody(
            shop: shop,
            reviewsFuture: _reviewsFuture,
            onReviewSubmitted: _reload,
          ),
        ),
      ),
    );
  }
}

class _ShopDetailBody extends StatelessWidget {
  final ShopDetail shop;
  final Future<List<Review>> reviewsFuture;
  final VoidCallback onReviewSubmitted;

  const _ShopDetailBody({
    required this.shop,
    required this.reviewsFuture,
    required this.onReviewSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                // Solid dark bar so the white title stays readable once the
                // image scrolls away and the bar collapses.
                backgroundColor: Palette.charcoal,
                foregroundColor: Colors.white,
                leading: const _CircleBack(),
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: false,
                  // Clears the back button when collapsed; the title scales up
                  // over the image when expanded and shrinks into the bar as the
                  // page scrolls, so the shop name is always in view.
                  titlePadding: const EdgeInsetsDirectional.only(start: 54, bottom: 15, end: 16),
                  title: Text(
                    shop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      ShopImage(url: shop.imageUrl),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black54],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (shop.isFeatured) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          color: Palette.charcoal,
                          child: Text(
                            l.featured,
                            style: text.labelSmall?.copyWith(color: Palette.goldSoft),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          const Icon(Icons.place_outlined, size: 16, color: Palette.inkFaint),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${shop.address}, ${shop.city.name}',
                              style: text.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      if (shop.locationLabel != null && shop.locationLabel!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.near_me_outlined, size: 16, color: Palette.inkFaint),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                shop.locationLabel!,
                                style: text.bodyMedium?.copyWith(color: Palette.inkFaint),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      RatingStars(rating: shop.ratingAvg, count: shop.ratingCount, size: 18),
                      const SizedBox(height: 28),
                      Text(l.aboutShop, style: text.labelSmall),
                      const SizedBox(height: 10),
                      Text(shop.description, style: text.bodyLarge),
                      if (shop.hasLocation) ...[
                        const SizedBox(height: 28),
                        Text(l.locationLabel, style: text.labelSmall),
                        const SizedBox(height: 12),
                        ShopMap(
                          latitude: shop.latitude!,
                          longitude: shop.longitude!,
                        ),
                      ],
                      if (shop.social.hasAny) ...[
                        const SizedBox(height: 28),
                        Text(l.followUs, style: text.labelSmall),
                        const SizedBox(height: 12),
                        _SocialLinks(social: shop.social),
                      ],
                      const SizedBox(height: 28),
                      Text(l.openingHours, style: text.labelSmall),
                      const SizedBox(height: 10),
                      _OpeningHours(hours: shop.openingHours),
                      const SizedBox(height: 28),
                      Text(l.servicesLabel, style: text.labelSmall),
                      const SizedBox(height: 4),
                      for (final service in shop.services) _ServiceRow(service: service),
                      if (shop.barbers.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Text(l.barbersLabel, style: text.labelSmall),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final b in shop.barbers)
                              Chip(
                                avatar: const Icon(Icons.person, size: 16, color: Palette.inkSoft),
                                label: Text(b.name),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l.reviewsLabel, style: text.labelSmall),
                          TextButton(
                            onPressed: () async {
                              // Reviewing writes as the signed-in user, so a
                              // guest is asked to sign in first. This one can't
                              // use pushGated: it needs the route's result.
                              if (!await ensureSignedIn(context)) return;
                              if (!context.mounted) return;
                              final submitted = await Navigator.of(context).push<bool>(
                                MaterialPageRoute(
                                  builder: (_) => ReviewScreen(shop: shop),
                                ),
                              );
                              if (submitted == true) onReviewSubmitted();
                            },
                            child: Text(l.writeReview),
                          ),
                        ],
                      ),
                      FutureBuilder<List<Review>>(
                        future: reviewsFuture,
                        builder: (context, snapshot) => AsyncView<List<Review>>(
                          snapshot: snapshot,
                          isEmpty: (r) => r.isEmpty,
                          emptyMessage: l.noReviews,
                          builder: (reviews) => Column(
                            children: [
                              for (final review in reviews) _ReviewTile(review: review),
                            ],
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
        DecoratedBox(
          decoration: const BoxDecoration(
            color: Palette.paper,
            border: Border(top: BorderSide(color: Palette.border)),
          ),
          child: BookNowBar(shop: shop),
        ),
      ],
    );
  }
}

class _CircleBack extends StatelessWidget {
  const _CircleBack();

  @override
  Widget build(BuildContext context) {
    // Fully const: this subtree is canonicalized once and never rebuilt.
    return const Padding(
      padding: EdgeInsets.all(8),
      child: CircleAvatar(
        backgroundColor: Colors.white,
        child: BackButton(color: Palette.ink),
      ),
    );
  }
}

class _OpeningHours extends StatelessWidget {
  final List<OpeningHour> hours;

  const _OpeningHours({required this.hours});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final byDay = {for (final h in hours) h.weekday: h};
    return Column(
      children: [
        for (var day = 0; day < 7; day++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(weekdayName(l, day), style: text.bodyMedium),
                Text(
                  byDay.containsKey(day)
                      ? '${clockTime(l, l.localeName, byDay[day]!.openMinute)} – ${clockTime(l, l.localeName, byDay[day]!.closeMinute)}'
                      : l.closed,
                  style: text.bodyMedium?.copyWith(
                    color: byDay.containsKey(day) ? Palette.ink : Palette.inkFaint,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ServiceRow extends StatelessWidget {
  final Service service;

  const _ServiceRow({required this.service});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Palette.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service.name, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(l.minutesShort(service.durationMin), style: text.bodySmall),
              ],
            ),
          ),
          Text(money(l, l.localeName, service.price), style: text.titleMedium),
        ],
      ),
    );
  }
}

class _SocialLinks extends StatelessWidget {
  final SocialLinks social;

  const _SocialLinks({required this.social});

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Real brand glyphs from Simple Icons instead of generic Material stand-ins.
    final entries = <(IconData, String)>[
      if (social.instagram != null) (SimpleIcons.instagram, social.instagram!),
      if (social.facebook != null) (SimpleIcons.facebook, social.facebook!),
      if (social.tiktok != null) (SimpleIcons.tiktok, social.tiktok!),
      if (social.snapchat != null) (SimpleIcons.snapchat, social.snapchat!),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (icon, url) in entries)
          InkWell(
            onTap: () => _open(url),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Palette.borderStrong),
              ),
              child: Icon(icon, size: 20, color: Palette.ink),
            ),
          ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final Review review;

  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Palette.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(review.authorName, style: text.titleMedium),
              RatingStars(rating: review.rating.toDouble(), size: 14),
            ],
          ),
          const SizedBox(height: 6),
          Text(review.comment, style: text.bodyMedium),
          const SizedBox(height: 6),
          Text(localizedDateShort(l, review.createdAt), style: text.bodySmall),
        ],
      ),
    );
  }
}

/// Gold booking bar pinned to the bottom of the detail screen.
class BookNowBar extends StatelessWidget {
  final ShopDetail shop;

  const BookNowBar({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Offer "book for two" only where the shop runs the bring-a-friend promo,
    // so the option never appears when it could not earn a discount.
    final showDouble = shop.referralDiscount > 0;
    // top:false — this bar sits at the BOTTOM of the screen, but SafeArea reads
    // the whole screen's padding, so with the default top:true it would pad the
    // bar by the status-bar height (~47px) and give it a "large forehead". We
    // only want the bottom inset (home indicator) guarded here.
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The bring-a-friend offer is a limited deal, so it gets its own
          // promo banner rather than a second button that reads as permanent
          // chrome — a dark card, a "LIMITED DEAL" tag, and the saving spelled
          // out on its own line so nothing is clipped.
          if (showDouble) ...[
            _DoubleDealBanner(shop: shop),
            const SizedBox(height: 10),
          ],
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              pushGated(context, (_) => BookingScreen(shop: shop));
            },
            style: FilledButton.styleFrom(
              backgroundColor: Palette.gold,
              foregroundColor: Palette.charcoal,
              minimumSize: const Size.fromHeight(50),
            ),
            icon: const Icon(Icons.calendar_month_outlined, size: 20),
            label: Text(l.bookNow),
          ),
        ],
      ),
    );
  }
}

/// The "book for two" bring-a-friend offer, styled as a temporary promotion.
class _DoubleDealBanner extends StatelessWidget {
  final ShopDetail shop;

  const _DoubleDealBanner({required this.shop});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final amount = money(l, l.localeName, shop.referralDiscount);
    return Material(
      color: Palette.charcoal,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          pushGated(context, (_) => DoubleBookingScreen(shop: shop));
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Palette.gold,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.group, color: Palette.charcoal, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          l.bookForTwo,
                          style: text.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Palette.gold,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            l.limitedDeal,
                            style: text.labelSmall?.copyWith(
                              color: Palette.charcoal,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l.bookForTwoBanner(amount),
                      style: text.bodySmall?.copyWith(color: Palette.goldSoft),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Palette.goldSoft),
            ],
          ),
        ),
      ),
    );
  }
}
