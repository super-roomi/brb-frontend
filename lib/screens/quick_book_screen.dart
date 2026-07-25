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
import 'booking_screen.dart';

/// Search radius for the express flow: only shops this close are offered.
const double _radiusMeters = 3000;

/// Default target: tomorrow at 6:30 PM (minutes from shop-local midnight). If
/// that exact time isn't free we take the next available time.
const int _targetMinute = 18 * 60 + 30;

/// How many nearby shops the express flow offers.
const int _pickCount = 3;

/// How far ahead to look for the next free time when tomorrow 6:30 PM is taken.
/// Capped so the chosen day always falls inside the Customize screen's 14-day
/// strip (today … today+13).
const int _searchHorizonDays = 13;

/// A nearby shop and its distance from the user (null when location is off).
typedef Pick = ({ShopSummary shop, double? meters});

/// A chosen appointment time.
typedef Target = ({DateTime date, Slot slot});

/// Express booking. Taps → the 3 nearest shops within 3 km, the standard
/// "Haircut & Beard Trim" combo, and tomorrow 6:30 PM (or the next free time)
/// are all preselected. The highest-tier shop (closest on a tie) is shown
/// prominently as a ready-to-confirm summary; the other two sit below as
/// one-tap alternatives. "Book" confirms instantly; "Customize" opens the full
/// booking screen with the same choices carried over.
class QuickBookScreen extends StatefulWidget {
  const QuickBookScreen({super.key});

  @override
  State<QuickBookScreen> createState() => _QuickBookScreenState();
}

class _QuickBookScreenState extends State<QuickBookScreen> {
  bool _loading = true;
  Object? _error;

  List<Pick> _picks = const [];
  bool _locationDenied = false;
  String? _recommendedId;
  String? _selectedId;

  // Loaded state for the currently selected shop.
  ShopDetail? _detail;
  Service? _service;
  DateTime? _targetDate;
  Slot? _targetSlot;
  bool _summaryLoading = false;
  Object? _summaryError;

  final DateTime _today = DateTime.now();

  /// Guards against a slow shop-load landing after the user picked another.
  int _loadSeq = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Pick? get _selected {
    for (final p in _picks) {
      if (p.shop.id == _selectedId) return p;
    }
    return null;
  }

  // ---- Find nearby shops ----

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final shopsFuture = Repository.instance.shops(pageSize: 50);
      final position = await _locate();
      final shops = await shopsFuture;
      if (!mounted) return;

      List<Pick> picks;
      if (position != null) {
        const distance = Distance();
        final here = LatLng(position.latitude, position.longitude);
        // Only shops within the radius, nearest first.
        picks = <Pick>[
          for (final s in shops.where((s) => s.hasLocation))
            (
              shop: s,
              meters: distance.as(LengthUnit.Meter, here, LatLng(s.latitude!, s.longitude!)),
            ),
        ]
            .where((p) => p.meters! <= _radiusMeters)
            .toList()
          ..sort((a, b) => a.meters!.compareTo(b.meters!));
        picks = picks.take(_pickCount).toList();
      } else {
        // Location unavailable: can't measure a radius, so fall back to the
        // strongest placements (tier, then rating) and flag the banner.
        final sorted = [...shops]..sort((a, b) {
            final tier = b.tierRank.compareTo(a.tierRank);
            return tier != 0 ? tier : b.ratingAvg.compareTo(a.ratingAvg);
          });
        picks = [for (final s in sorted.take(_pickCount)) (shop: s, meters: null)];
      }

      final recommended = _pickRecommended(picks);
      setState(() {
        _picks = picks;
        _recommendedId = recommended?.shop.id;
        _selectedId = recommended?.shop.id;
        _loading = false;
      });
      if (recommended != null) await _selectShop(recommended.shop);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  /// Highest subscription tier wins; a tie goes to the closest shop (picks are
  /// already distance-sorted, so the first equal-tier entry is nearest). With
  /// no location, distances are null and rating breaks the tie.
  Pick? _pickRecommended(List<Pick> picks) {
    if (picks.isEmpty) return null;
    var best = picks.first;
    for (final p in picks.skip(1)) {
      final higherTier = p.shop.tierRank > best.shop.tierRank;
      final tie = p.shop.tierRank == best.shop.tierRank;
      final closer = p.meters != null && best.meters != null && p.meters! < best.meters!;
      final betterRated = p.meters == null && p.shop.ratingAvg > best.shop.ratingAvg;
      if (higherTier || (tie && (closer || betterRated))) best = p;
    }
    return best;
  }

  /// Best-effort position: last known first (instant), then a coarse fresh fix.
  /// Any denial/timeout returns null and flags the banner.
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
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {
      _locationDenied = true;
      return null;
    }
  }

  // ---- Preselect service + time for a shop ----

  Future<void> _selectShop(ShopSummary shop) async {
    final seq = ++_loadSeq;
    setState(() {
      _selectedId = shop.id;
      _detail = null;
      _service = null;
      _targetDate = null;
      _targetSlot = null;
      _summaryError = null;
      _summaryLoading = true;
    });
    try {
      final detail = await Repository.instance.shop(shop.id);
      if (!mounted || seq != _loadSeq) return;
      // The standard combo every shop carries; fall back to the first service.
      final service = detail.services.firstWhere(
        (s) => s.isStandard,
        orElse: () => detail.services.first,
      );
      final target = await _computeTarget(detail, service, seq);
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _detail = detail;
        _service = service;
        _targetDate = target?.date;
        _targetSlot = target?.slot;
        _summaryLoading = false;
      });
    } catch (e) {
      if (mounted && seq == _loadSeq) {
        setState(() {
          _summaryError = e;
          _summaryLoading = false;
        });
      }
    }
  }

  bool _isOpenDay(ShopDetail detail, DateTime day) {
    final weekday = day.weekday % 7; // DateTime: Mon=1..Sun=7 → 0=Sunday
    return detail.openingHours.any((h) => h.weekday == weekday);
  }

  /// Tomorrow at 6:30 PM if free, else the next free slot at/after 6:30 PM
  /// scanning forward; if no evening slot exists in the window, the earliest
  /// free time on the soonest open day. Null when nothing is bookable.
  Future<Target?> _computeTarget(ShopDetail detail, Service service, int seq) async {
    Target? firstAny;
    for (var offset = 1; offset <= _searchHorizonDays; offset++) {
      final day = _dayAfterToday(offset);
      if (!_isOpenDay(detail, day)) continue;
      final slots = await Repository.instance.availability(
        shopId: detail.id,
        serviceId: service.id,
        date: _dateParam(day),
      );
      if (!mounted || seq != _loadSeq) return null;
      if (slots.isEmpty) continue;
      firstAny ??= (date: day, slot: slots.first);

      // Tomorrow: prefer the exact 6:30 PM slot; otherwise the first at/after.
      Slot? candidate;
      if (offset == 1) {
        for (final s in slots) {
          if (s.startMinute == _targetMinute) {
            candidate = s;
            break;
          }
        }
      }
      candidate ??= _firstAtOrAfter(slots, _targetMinute);
      if (candidate != null) return (date: day, slot: candidate);
    }
    // No evening slot anywhere in the window — take the soonest free time.
    return firstAny;
  }

  Slot? _firstAtOrAfter(List<Slot> slots, int minute) {
    for (final s in slots) {
      if (s.startMinute >= minute) return s;
    }
    return null;
  }

  DateTime _dayAfterToday(int offset) =>
      DateTime(_today.year, _today.month, _today.day).add(Duration(days: offset));

  // ASCII YYYY-MM-DD — must not pick up locale digit shaping.
  String _dateParam(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// "Tomorrow · 6:30 PM" style label for the chosen date/time.
  String _whenLabel(AppLocalizations l, DateTime date, int minute) {
    final String day;
    if (DateUtils.isSameDay(date, _today)) {
      day = l.dayToday;
    } else if (DateUtils.isSameDay(date, _dayAfterToday(1))) {
      day = l.dayTomorrow;
    } else if (DateUtils.isSameDay(date, _dayAfterToday(2))) {
      day = l.dayAfterTomorrow;
    } else {
      day = weekdayName(l, date.weekday % 7);
    }
    return '$day · ${clockTime(l, l.localeName, minute)}';
  }

  // ---- Actions ----

  Future<void> _book() async {
    final detail = _detail;
    final service = _service;
    final date = _targetDate;
    final slot = _targetSlot;
    if (detail == null || service == null || date == null || slot == null) return;
    setState(() => _busy = true);
    try {
      final reservation = await Repository.instance.createReservation(
        shopId: detail.id,
        serviceId: service.id,
        date: _dateParam(date),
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
      // The chosen time was just taken — recompute the next free one in place.
      if (e.code == 'SLOT_TAKEN') {
        final shop = _selected?.shop;
        if (shop != null) _selectShop(shop);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).serverUnreachable)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _customize() async {
    final detail = _detail;
    if (detail == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingScreen(
          shop: detail,
          initialService: _service,
          initialDate: _targetDate,
          initialStartMinute: _targetSlot?.startMinute,
        ),
      ),
    );
    // A booking made on the customize screen pops itself; nothing to refresh
    // here since this screen holds no booking list.
  }

  // ---- UI ----

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.quickBookTitle)),
      body: _loading
          ? _LoadingState()
          : _error != null
              ? _ErrorRetry(onRetry: _load)
              : _picks.isEmpty
                  ? _EmptyState(
                      locationDenied: _locationDenied,
                      onBrowseAll: () => Navigator.of(context).pop(),
                    )
                  : _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final selected = _selected;
    final others = [for (final p in _picks) if (p.shop.id != _selectedId) p];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        if (_locationDenied) ...[
          _LocationBanner(onRetry: _load),
          const SizedBox(height: 16),
        ],
        Text(l.youreBooking, style: text.labelSmall),
        const SizedBox(height: 10),
        if (selected != null)
          _HeroCard(
            pick: selected,
            recommended: selected.shop.id == _recommendedId,
            detail: _detail,
            service: _service,
            whenLabel: (_targetDate != null && _targetSlot != null)
                ? _whenLabel(l, _targetDate!, _targetSlot!.startMinute)
                : null,
            loading: _summaryLoading,
            error: _summaryError != null,
            bookable: _targetSlot != null && !_summaryLoading && !_busy,
            busy: _busy,
            onBook: _book,
            onCustomize: _customize,
            onRetry: () {
              final shop = _selected?.shop;
              if (shop != null) _selectShop(shop);
            },
          ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text(l.otherShopsNearby, style: text.labelSmall),
          const SizedBox(height: 10),
          for (final p in others)
            _OtherShopCard(
              pick: p,
              recommended: p.shop.id == _recommendedId,
              onTap: () => _selectShop(p.shop),
            ),
        ],
      ],
    );
  }
}

// ---- Hero (selected shop summary) ----

class _HeroCard extends StatelessWidget {
  final Pick pick;
  final bool recommended;
  final ShopDetail? detail;
  final Service? service;
  final String? whenLabel;
  final bool loading;
  final bool error;
  final bool bookable;
  final bool busy;
  final VoidCallback onBook;
  final VoidCallback onCustomize;
  final VoidCallback onRetry;

  const _HeroCard({
    required this.pick,
    required this.recommended,
    required this.detail,
    required this.service,
    required this.whenLabel,
    required this.loading,
    required this.error,
    required this.bookable,
    required this.busy,
    required this.onBook,
    required this.onCustomize,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final shop = pick.shop;
    return Container(
      decoration: BoxDecoration(
        color: Palette.card,
        border: Border.all(color: Palette.charcoal, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(aspectRatio: 16 / 9, child: ShopImage(url: shop.imageUrl)),
              if (recommended)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: const BoxDecoration(color: Palette.charcoal),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 12, color: Palette.goldSoft),
                        const SizedBox(width: 4),
                        Text(
                          l.recommendedBadge,
                          style: text.labelSmall?.copyWith(color: Palette.goldSoft),
                        ),
                      ],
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
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shop.name, style: text.headlineSmall),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 15, color: Palette.inkFaint),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        pick.meters != null
                            ? '${distanceLabel(l, pick.meters!)} · ${shop.city.name}'
                            : shop.city.name,
                        style: text.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1),
                ),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (error)
                  Column(
                    children: [
                      Text(l.serverUnreachable, style: text.bodyMedium),
                      const SizedBox(height: 10),
                      OutlinedButton(onPressed: onRetry, child: Text(l.actionTryAgain)),
                    ],
                  )
                else ...[
                  _SummaryRow(
                    icon: Icons.content_cut,
                    text: service?.name ?? '',
                    trailing: service != null ? money(l, l.localeName, service!.price) : null,
                  ),
                  const SizedBox(height: 12),
                  _SummaryRow(
                    icon: Icons.schedule,
                    text: whenLabel ?? l.noFreeSlots,
                    muted: whenLabel == null,
                  ),
                  const SizedBox(height: 12),
                  _SummaryRow(icon: Icons.person_outline, text: l.anyAvailable),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: bookable ? onBook : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: Palette.gold,
                      foregroundColor: Palette.charcoal,
                      disabledBackgroundColor: Palette.border,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(busy ? l.booking : l.book),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      onPressed: (loading || busy) ? null : onCustomize,
                      icon: const Icon(Icons.tune, size: 18),
                      label: Text(l.customize),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Center(
                    child: Text(
                      l.quickBookHint,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(color: Palette.inkFaint),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? trailing;
  final bool muted;

  const _SummaryRow({
    required this.icon,
    required this.text,
    this.trailing,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: Palette.goldDark),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: t.bodyLarge?.copyWith(color: muted ? Palette.inkFaint : Palette.ink),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null) Text(trailing!, style: t.titleMedium),
      ],
    );
  }
}

// ---- Alternative shops ----

class _OtherShopCard extends StatelessWidget {
  final Pick pick;
  final bool recommended;
  final VoidCallback onTap;

  const _OtherShopCard({
    required this.pick,
    required this.recommended,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final shop = pick.shop;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Palette.card,
            border: Border.all(color: Palette.border),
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, size: 11, color: Palette.goldDark),
                          const SizedBox(width: 3),
                          Text(
                            l.recommendedBadge,
                            style: text.labelSmall?.copyWith(color: Palette.goldDark, fontSize: 9),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                    ],
                    Text(shop.name, style: text.titleMedium, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        RatingStars(rating: shop.ratingAvg, size: 12),
                        if (pick.meters != null) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.near_me_outlined, size: 12, color: Palette.inkFaint),
                          const SizedBox(width: 2),
                          Text(distanceLabel(l, pick.meters!), style: text.bodySmall),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, size: 22, color: Palette.borderStrong),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Shared bits ----

/// Localized distance: "850 m" under a km, else "1.2 km".
String distanceLabel(AppLocalizations l, double meters) {
  if (meters < 1000) {
    return l.distanceM(localizeDigits(meters.round().toString(), l.localeName));
  }
  final km = meters / 1000;
  final s = km >= 10 ? km.round().toString() : km.toStringAsFixed(1);
  return l.distanceKm(localizeDigits(s, l.localeName));
}

class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(l.findingNearby, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool locationDenied;
  final VoidCallback onBrowseAll;

  const _EmptyState({required this.locationDenied, required this.onBrowseAll});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_searching, size: 40, color: Palette.inkFaint),
            const SizedBox(height: 16),
            Text(
              locationDenied ? l.quickBookNoShops : l.noShopsInRadius,
              textAlign: TextAlign.center,
              style: text.bodyLarge,
            ),
            const SizedBox(height: 20),
            OutlinedButton(onPressed: onBrowseAll, child: Text(l.browseAllShops)),
          ],
        ),
      ),
    );
  }
}

class _LocationBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const _LocationBanner({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Container(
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
