import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/repository.dart';
import '../l10n/app_localizations.dart';
import '../services/location.dart';
import '../state/auth_controller.dart';
import '../state/home_greeting.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/shop_card.dart';
import 'quick_book_screen.dart';
import 'shop_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  // The user's city, resolved once from GPS on first load (the nearest shop's
  // city). Null means location was unavailable — the list then falls back to
  // all cities, exactly as before the pills were removed.
  String? _cityId;
  late Future<List<ShopSummary>> _shopsFuture = _loadForCity();
  // Barber of the Week band (curated top picks); empty most of the time.
  late Future<List<ShopSummary>> _botwFuture = Repository.instance.shopsOfTheWeek();

  // First load: figure out which city the user is in from their location, then
  // fetch that city's shops. Search and pull-to-refresh reuse the resolved
  // city via _load(), so GPS is only read once.
  Future<List<ShopSummary>> _loadForCity() async {
    final pos = await currentPosition();
    if (pos != null) {
      try {
        // The nearest live shop's city is the user's city. radiusKm is at the
        // server's max so a user far from any shop still resolves to the
        // closest city rather than nothing.
        final nearest = await Repository.instance.nearbyShops(
          lat: pos.latitude,
          lng: pos.longitude,
          radiusKm: 100,
          limit: 1,
        );
        if (nearest.isNotEmpty) _cityId = nearest.first.city.id;
      } catch (_) {
        // Resolution failed — leave _cityId null and show all cities.
      }
    }
    return _load();
  }

  Future<List<ShopSummary>> _load() => Repository.instance
      .shops(cityId: _cityId, search: _searchController.text.trim());

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {
        _shopsFuture = _load();
        _botwFuture = Repository.instance.shopsOfTheWeek();
      });

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _refresh);
  }

  // The rotating hero greeting: first name if we have one, else a neutral
  // localized fallback so the sentence still reads naturally.
  String _greeting(AppLocalizations l, int i) {
    final full = context.read<AuthController>().user?.name?.trim() ?? '';
    final name = full.isEmpty ? l.homeGreetingGuest : full.split(' ').first;
    switch (i % 5) {
      case 0:
        return l.homeGreeting1(name);
      case 1:
        return l.homeGreeting2(name);
      case 2:
        return l.homeGreeting3(name);
      case 3:
        return l.homeGreeting4(name);
      default:
        return l.homeGreeting5(name);
    }
  }

  void _openShop(String shopId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ShopDetailScreen(shopId: shopId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.appName.toUpperCase())),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting is fixed for the session (chosen at launch), so
                    // it just renders — no cross-fade to jitter.
                    ValueListenableBuilder<int>(
                      valueListenable: greetingIndex,
                      builder: (context, i, _) =>
                          Text(_greeting(l, i), style: text.displaySmall),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l.searchHint,
                        prefixIcon: const Icon(Icons.search, color: Palette.inkFaint),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Express path: nearest shops + tonight's free slots,
                    // everything preselected. The gold accent marks it as a
                    // booking action (see theme notes).
                    _QuickBookBanner(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const QuickBookScreen()),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            // Barber of the Week — curated picks below the search, above the
            // main list. Hidden when there are none.
            FutureBuilder<List<ShopSummary>>(
              future: _botwFuture,
              builder: (context, snap) {
                final picks = snap.data;
                if (picks == null || picks.isEmpty) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.star, size: 16, color: Palette.goldDark),
                            const SizedBox(width: 6),
                            Text(l.barberOfWeek, style: text.labelSmall),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // ≤3 curated picks — a plain Column is fine here.
                        for (final shop in picks) ...[
                          ShopCard(shop: shop, onTap: () => _openShop(shop.id)),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(l.curatedForYou, style: text.labelSmall),
              ),
            ),
            FutureBuilder<List<ShopSummary>>(
              future: _shopsFuture,
              builder: (context, snapshot) {
                final shops = snapshot.data;
                // Loading / error / empty stay box-based via AsyncView…
                if (shops == null || shops.isEmpty) {
                  return SliverToBoxAdapter(
                    child: AsyncView<List<ShopSummary>>(
                      snapshot: snapshot,
                      onRetry: _refresh,
                      isEmpty: (shops) => shops.isEmpty,
                      emptyMessage: l.noShopsFound,
                      builder: (_) => const SizedBox.shrink(),
                    ),
                  );
                }
                // …but the real list is a lazy sliver: cards (and their
                // images) are built only as they scroll into view, instead of
                // materializing every ShopCard inside one SliverToBoxAdapter.
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverList.separated(
                    itemCount: shops.length,
                    itemBuilder: (context, i) => ShopCard(
                      shop: shops[i],
                      onTap: () => _openShop(shops[i].id),
                    ),
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

}

/// Charcoal banner card that opens the express quick-booking flow.
class _QuickBookBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _QuickBookBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Palette.charcoal,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Palette.gold,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bolt, size: 24, color: Palette.charcoal),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.quickBook,
                    style: text.titleMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.quickBookSubtitle,
                    style: text.bodySmall?.copyWith(color: Palette.goldSoft),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, size: 20, color: Palette.goldSoft),
          ],
        ),
      ),
    );
  }
}
