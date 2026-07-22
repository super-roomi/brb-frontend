import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/refresh.dart';
import '../theme.dart';
import '../widgets/rating_stars.dart';
import '../widgets/shop_image.dart';

/// Evening cutoff: quick booking suggests the first free times from 5 PM on,
/// when most customers want a chair. Minutes from the shop's local midnight.
const int _eveningStartMinute = 17 * 60;

/// How many nearby shops the express flow offers.
const int _pickCount = 3;

/// One-screen express booking: the 3 nearest shops, the next three days, and
/// the free evening times — everything preselected so the fastest path is
/// open → glance → confirm. The recommended shop is the highest subscription
/// tier among the three (the paid placement), its cheapest service is chosen,
/// and the first free slot after 5 PM on the first day that has one.
class QuickBookScreen extends StatefulWidget {
  const QuickBookScreen({super.key});

  @override
  State<QuickBookScreen> createState() => _QuickBookScreenState();
}

class _QuickBookScreenState extends State<QuickBookScreen> {
  bool _loading = true;
  Object? _error;

  /// Nearest shops (nearest first) with their distance in meters; distance is
  /// null when the user's location is unknown (fallback: top-tier shops).
  List<(ShopSummary, double?)> _picks = const [];
  bool _locationDenied = false;
  ShopSummary? _recommended;

  // Selection state. The detail fetch brings services + opening hours.
  ShopSummary? _shop;
  ShopDetail? _detail;
  Service? _service;
  late final DateTime _today = DateTime.now();
  List<DateTime> get _days =>
      List.generate(3, (i) => _today.add(Duration(days: i)));
  int? _dayIndex;
  List<Slot> _slots = const [];
  Slot? _slot;
  bool _slotsLoading = false;
  Object? _slotsError;

  /// True when the selected day has no evening slot and the full day is shown.
  bool _showingAllTimes = false;

  /// Guards stale async results after the user changes shop/service/day.
  int _loadSeq = 0;

  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ---- Nearest shops ----

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Fire the shops fetch and the location lookup together.
      final shopsFuture = Repository.instance.shops(pageSize: 50);
      final position = await _locate();
      final shops = await shopsFuture;
      if (!mounted) return;

      var picks = <(ShopSummary, double?)>[];
      if (position != null) {
        const distance = Distance();
        final here = LatLng(position.latitude, position.longitude);
        picks = [
          for (final s in shops.where((s) => s.hasLocation))
            (s, distance.as(LengthUnit.Meter, here, LatLng(s.latitude!, s.longitude!))),
        ]..sort((a, b) => a.$2!.compareTo(b.$2!));
        picks = picks.take(_pickCount).toList();
      }
      if (picks.isEmpty) {
        // No location (denied/unset) or no shop has coordinates: fall back to
        // the strongest placements so the screen still works.
        final sorted = [...shops]..sort((a, b) {
            final tier = b.tierRank.compareTo(a.tierRank);
            return tier != 0 ? tier : b.ratingAvg.compareTo(a.ratingAvg);
          });
        picks = [for (final s in sorted.take(_pickCount)) (s, null)];
      }

      // Recommend the highest paid tier among the nearby three; rating breaks
      // ties. This is the subscription placement the backend's tierRank funds.
      ShopSummary? recommended;
      for (final (s, _) in picks) {
        if (recommended == null ||
            s.tierRank > recommended.tierRank ||
            (s.tierRank == recommended.tierRank && s.ratingAvg > recommended.ratingAvg)) {
          recommended = s;
        }
      }

      setState(() {
        _picks = picks;
        _recommended = recommended;
        _loading = false;
      });
      if (recommended != null) await _selectShop(recommended);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  /// Best-effort user position: last known first (instant), then a coarse
  /// fresh fix. Any denial/timeout returns null and flags the banner.
  Future<Position?> _locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _locationDenied = true;
        return null;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationDenied = true;
        return null;
      }
      _locationDenied = false;
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return last;
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // city-block accuracy is plenty
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {
      _locationDenied = true;
      return null;
    }
  }

  // ---- Selection & slots ----

  Future<void> _selectShop(ShopSummary shop) async {
    final seq = ++_loadSeq;
    setState(() {
      _shop = shop;
      _detail = null;
      _service = null;
      _dayIndex = null;
      _slots = const [];
      _slot = null;
      _slotsError = null;
      _slotsLoading = true;
    });
    try {
      final detail = await Repository.instance.shop(shop.id);
      if (!mounted || seq != _loadSeq) return;
      // Services arrive cheapest-first from the API — the default pick.
      final service = detail.services.isNotEmpty ? detail.services.first : null;
      setState(() {
        _detail = detail;
        _service = service;
      });
      if (service == null) {
        setState(() => _slotsLoading = false);
        return;
      }
      await _autoPickDay(seq);
    } catch (e) {
      if (mounted && seq == _loadSeq) {
        setState(() {
          _slotsError = e;
          _slotsLoading = false;
        });
      }
    }
  }

  bool _isOpen(DateTime day) {
    final detail = _detail;
    if (detail == null) return false;
    final weekday = day.weekday % 7; // DateTime: Mon=1..Sun=7 → 0=Sunday
    return detail.openingHours.any((h) => h.weekday == weekday);
  }

  /// Scan today → +2 for the first open day with a free evening slot and land
  /// there preselected. If no evening slot exists in the window, fall back to
  /// the first open day showing its full availability.
  Future<void> _autoPickDay(int seq) async {
    int? firstOpen;
    List<Slot>? firstOpenSlots;
    for (var i = 0; i < _days.length; i++) {
      if (!_isOpen(_days[i])) continue;
      final slots = await _fetchSlots(_days[i]);
      if (!mounted || seq != _loadSeq) return;
      if (slots == null) return; // fetch failed; error state already set
      firstOpen ??= i;
      firstOpenSlots ??= slots;
      final evening = _eveningOf(slots);
      if (evening.isNotEmpty) {
        setState(() {
          _dayIndex = i;
          _slots = slots;
          _slot = evening.first;
          _showingAllTimes = false;
          _slotsLoading = false;
        });
        return;
      }
    }
    if (!mounted || seq != _loadSeq) return;
    setState(() {
      _dayIndex = firstOpen;
      _slots = firstOpenSlots ?? const [];
      _slot = null;
      _showingAllTimes = true; // no evening slot → show whatever is free
      _slotsLoading = false;
    });
  }

  Future<void> _selectDay(int index) async {
    final seq = ++_loadSeq;
    setState(() {
      _dayIndex = index;
      _slots = const [];
      _slot = null;
      _slotsError = null;
      _slotsLoading = true;
    });
    final slots = await _fetchSlots(_days[index]);
    if (!mounted || seq != _loadSeq || slots == null) return;
    final evening = _eveningOf(slots);
    setState(() {
      _slots = slots;
      _slot = evening.isNotEmpty ? evening.first : null;
      _showingAllTimes = evening.isEmpty;
      _slotsLoading = false;
    });
  }

  Future<void> _selectService(Service service) async {
    setState(() => _service = service);
    final day = _dayIndex;
    if (day != null) {
      await _selectDay(day); // reload times: durations differ per service
    }
  }

  /// Fetches availability for one day; on failure records the error and
  /// returns null.
  Future<List<Slot>?> _fetchSlots(DateTime day) async {
    final shop = _shop;
    final service = _service;
    if (shop == null || service == null) return null;
    try {
      return await Repository.instance.availability(
        shopId: shop.id,
        serviceId: service.id,
        date: _dateParam(day),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _slotsError = e;
          _slotsLoading = false;
        });
      }
      return null;
    }
  }

  List<Slot> _eveningOf(List<Slot> slots) =>
      [for (final s in slots) if (s.startMinute >= _eveningStartMinute) s];

  // ASCII YYYY-MM-DD — must not pick up locale digit shaping.
  String _dateParam(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  // ---- Booking ----

  Future<void> _confirm() async {
    final shop = _shop;
    final service = _service;
    final day = _dayIndex;
    final slot = _slot;
    if (shop == null || service == null || day == null || slot == null) return;
    setState(() => _busy = true);
    try {
      final reservation = await Repository.instance.createReservation(
        shopId: shop.id,
        serviceId: service.id,
        date: _dateParam(_days[day]),
        startMinute: slot.startMinute,
      );
      notifyBookingsChanged();
      showBookingsBadge();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => _BookedDialog(reservation: reservation),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      if (e.code == 'SLOT_TAKEN') {
        final d = _dayIndex;
        if (d != null) _selectDay(d);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).serverUnreachable)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---- UI ----

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.quickBookTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _ErrorRetry(onRetry: _load)
              : _picks.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(l.quickBookNoShops, textAlign: TextAlign.center),
                      ),
                    )
                  : _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              if (_locationDenied) _LocationBanner(onRetry: _load),
              Text(l.nearestToYou, style: text.labelSmall),
              const SizedBox(height: 10),
              for (final (shop, meters) in _picks)
                _ShopPick(
                  shop: shop,
                  meters: meters,
                  recommended: shop.id == _recommended?.id,
                  selected: shop.id == _shop?.id,
                  onTap: () {
                    if (shop.id != _shop?.id) _selectShop(shop);
                  },
                ),
              if (_detail != null && _detail!.services.length > 1) ...[
                const SizedBox(height: 20),
                Text(l.selectService, style: text.labelSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in _detail!.services)
                      _PillChip(
                        label: '${s.name} · ${money(l, l.localeName, s.price)}',
                        selected: s.id == _service?.id,
                        onTap: () => _selectService(s),
                      ),
                  ],
                ),
              ],
              if (_detail != null) ...[
                const SizedBox(height: 20),
                Text(l.selectDate, style: text.labelSmall),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < _days.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _DayChip(
                          label: switch (i) {
                            0 => l.dayToday,
                            1 => l.dayTomorrow,
                            _ => l.dayAfterTomorrow,
                          },
                          sublabel: weekdayName(l, _days[i].weekday % 7),
                          open: _isOpen(_days[i]),
                          selected: _dayIndex == i,
                          onTap: _isOpen(_days[i]) ? () => _selectDay(i) : null,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
                Text(l.eveningTimes, style: text.labelSmall),
                const SizedBox(height: 10),
                _timesSection(context),
              ],
            ],
          ),
        ),
        if (_shop != null && _service != null) _bottomBar(context),
      ],
    );
  }

  Widget _timesSection(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    if (_slotsLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_slotsError != null) {
      return _ErrorRetry(
        onRetry: () {
          final shop = _shop;
          if (shop != null) _selectShop(shop);
        },
      );
    }
    if (_dayIndex == null) {
      return Text(l.noFreeSlots, style: text.bodyMedium);
    }
    final evening = _eveningOf(_slots);
    final shown = _showingAllTimes ? _slots : evening;
    if (shown.isEmpty) {
      return Text(l.noFreeSlots, style: text.bodyMedium);
    }
    final hasEarlier = _slots.length > evening.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_showingAllTimes && evening.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(l.noEveningSlots, style: text.bodySmall),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final slot in shown)
              _PillChip(
                label: clockTime(l, l.localeName, slot.startMinute),
                selected: _slot?.startMinute == slot.startMinute,
                onTap: () => setState(() => _slot = slot),
              ),
          ],
        ),
        if (hasEarlier && evening.isNotEmpty)
          TextButton(
            onPressed: () => setState(() => _showingAllTimes = !_showingAllTimes),
            child: Text(_showingAllTimes ? l.hideEarlierTimes : l.showEarlierTimes),
          ),
      ],
    );
  }

  Widget _bottomBar(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final service = _service!;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Palette.paper,
        border: Border(top: BorderSide(color: Palette.border)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${_shop!.name} · ${service.name}',
                    style: text.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Text(money(l, l.localeName, service.price), style: text.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _slot == null || _busy ? null : _confirm,
              style: FilledButton.styleFrom(
                backgroundColor: Palette.gold,
                foregroundColor: Palette.charcoal,
                disabledBackgroundColor: Palette.border,
              ),
              child: Text(
                _busy
                    ? l.booking
                    : _slot == null
                        ? l.pickTime
                        : l.confirmAt(clockTime(l, l.localeName, _slot!.startMinute)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Widgets ----

class _LocationBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const _LocationBanner({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Palette.goldSoft.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_off_outlined, size: 20, color: Palette.goldDark),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l.locationOffBanner,
              style: text.bodySmall?.copyWith(color: Palette.goldDark),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              l.useMyLocation,
              style: text.labelSmall?.copyWith(color: Palette.goldDark),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact selectable shop row; the recommended pick carries a gold badge.
class _ShopPick extends StatelessWidget {
  final ShopSummary shop;
  final double? meters;
  final bool recommended;
  final bool selected;
  final VoidCallback onTap;

  const _ShopPick({
    required this.shop,
    required this.meters,
    required this.recommended,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Palette.card,
            border: Border.all(
              color: selected ? Palette.charcoal : Palette.border,
              width: selected ? 2 : 1,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(8)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: ShopImage(url: shop.imageUrl, displayWidth: 56),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (recommended) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        color: Palette.charcoal,
                        child: Text(
                          l.recommendedBadge,
                          style: text.labelSmall?.copyWith(
                            color: Palette.goldSoft,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      shop.name,
                      style: text.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        RatingStars(rating: shop.ratingAvg, size: 12),
                        if (meters != null) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.near_me_outlined, size: 12, color: Palette.inkFaint),
                          const SizedBox(width: 2),
                          Text(_distanceLabel(l, meters!), style: text.bodySmall),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                size: 22,
                color: selected ? Palette.gold : Palette.borderStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _distanceLabel(AppLocalizations l, double meters) {
    if (meters < 1000) {
      return l.distanceM(localizeDigits(meters.round().toString(), l.localeName));
    }
    final km = meters / 1000;
    final s = km >= 10 ? km.round().toString() : km.toStringAsFixed(1);
    return l.distanceKm(localizeDigits(s, l.localeName));
  }
}

class _DayChip extends StatelessWidget {
  final String label;
  final String sublabel;
  final bool open;
  final bool selected;
  final VoidCallback? onTap;

  const _DayChip({
    required this.label,
    required this.sublabel,
    required this.open,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Palette.charcoal : Palette.card,
          border: Border.all(color: selected ? Palette.charcoal : Palette.border),
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        // Closed days are dimmed with a translucent veil (see booking screen —
        // cheaper than an Opacity widget).
        foregroundDecoration: open
            ? null
            : const BoxDecoration(
                color: Color(0xA6FAFAFA),
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
        child: Column(
          children: [
            Text(
              label,
              style: text.titleMedium?.copyWith(
                color: selected ? Colors.white : Palette.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              open ? sublabel : l.closed,
              style: text.bodySmall?.copyWith(
                color: selected ? Palette.goldSoft : Palette.inkFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PillChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Palette.charcoal : Palette.card,
          border: Border.all(color: selected ? Palette.charcoal : Palette.borderStrong),
          borderRadius: const BorderRadius.all(Radius.circular(999)),
        ),
        child: Text(
          label,
          style: text.labelLarge?.copyWith(
            color: selected ? Palette.goldSoft : Palette.ink,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorRetry({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.serverUnreachable, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: Text(l.actionTryAgain)),
          ],
        ),
      ),
    );
  }
}

class _BookedDialog extends StatelessWidget {
  final Reservation reservation;

  const _BookedDialog({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final pending = reservation.status == 'PENDING';
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: Palette.gold,
              child: Icon(Icons.check, size: 32, color: Palette.charcoal),
            ),
            const SizedBox(height: 16),
            Text(l.booked, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(
              '${reservation.service.name}\n${reservation.shop.name}\n'
              '${reservation.barber != null ? '${l.withBarber(reservation.barber!.name)}\n' : ''}'
              '${formatShopTime(reservation.startsAt, reservation.shop.utcOffsetMinutes)}',
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
            if (pending) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Palette.goldSoft.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  l.awaitingApproval,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: Palette.goldDark),
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.actionDone),
            ),
          ],
        ),
      ),
    );
  }
}
