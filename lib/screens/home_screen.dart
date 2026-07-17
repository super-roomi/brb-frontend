import 'dart:async';

import 'package:flutter/material.dart';

import '../api/models.dart';
import '../api/repository.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/shop_card.dart';
import 'shop_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<City>? _cities;
  String? _cityId; // null = all cities
  late Future<List<ShopSummary>> _shopsFuture = _load();
  // Barber of the Week band (curated top picks); empty most of the time.
  late Future<List<ShopSummary>> _botwFuture = Repository.instance.shopsOfTheWeek();

  Future<List<ShopSummary>> _load() =>
      Repository.instance.shops(cityId: _cityId, search: _searchController.text.trim());

  @override
  void initState() {
    super.initState();
    Repository.instance.cities().then((cities) {
      if (mounted) setState(() => _cities = cities);
    }).catchError((_) {});
  }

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
                    Text(l.findYourBarber, style: text.displaySmall),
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
                    if (_cities != null)
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _cityChip(null, l.allCities),
                            for (final city in _cities!) _cityChip(city.id, city.name),
                          ],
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

  Widget _cityChip(String? id, String label) {
    final selected = _cityId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        labelStyle: TextStyle(color: selected ? Colors.white : Palette.ink),
        onSelected: (_) {
          setState(() => _cityId = id);
          _refresh();
        },
      ),
    );
  }
}
