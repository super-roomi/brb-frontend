import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/refresh.dart';
import '../theme.dart';

/// "Book for two" — the same-visit bring-a-friend flow.
///
/// One person picks a service for themselves and one for a friend, and books
/// both back-to-back in a single tap. Both cuts are discounted, and because the
/// whole visit is committed up front, the discount is settled at booking time —
/// there is no "one paid before the other arrived" problem.
class DoubleBookingScreen extends StatefulWidget {
  final ShopDetail shop;

  const DoubleBookingScreen({super.key, required this.shop});

  @override
  State<DoubleBookingScreen> createState() => _DoubleBookingScreenState();
}

class _DoubleBookingScreenState extends State<DoubleBookingScreen> {
  late Service _yourService = _bookable.first;
  late Service _friendService = _bookable.first;
  final _guestController = TextEditingController();
  late DateTime _date = _firstOpenDate();
  Slot? _slot;
  Future<List<Slot>>? _slotsFuture;
  bool _busy = false;

  List<Service> get _bookable => widget.shop.services;
  int get _discount => widget.shop.referralDiscount;
  // The discount is per person, so a double saves twice.
  int get _totalSaved => _discount * 2;
  int get _totalPayable =>
      (_yourService.price - _discount).clamp(0, 1 << 30) +
      (_friendService.price - _discount).clamp(0, 1 << 30);

  late final Set<int> _openWeekdays =
      widget.shop.openingHours.map((h) => h.weekday).toSet();

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  @override
  void dispose() {
    _guestController.dispose();
    super.dispose();
  }

  DateTime _firstOpenDate() {
    var day = DateTime.now();
    for (var i = 0; i < 8; i++) {
      if (_openWeekdaysContains(day)) return day;
      day = day.add(const Duration(days: 1));
    }
    return DateTime.now();
  }

  bool _openWeekdaysContains(DateTime d) =>
      widget.shop.openingHours.any((h) => h.weekday == d.weekday % 7);

  String get _dateParam =>
      '${_date.year.toString().padLeft(4, '0')}-'
      '${_date.month.toString().padLeft(2, '0')}-'
      '${_date.day.toString().padLeft(2, '0')}';

  void _loadSlots() {
    final future = Repository.instance.doubleAvailability(
      shopId: widget.shop.id,
      date: _dateParam,
      firstServiceId: _yourService.id,
      secondServiceId: _friendService.id,
    );
    setState(() {
      _slot = null;
      _slotsFuture = future;
    });
  }

  Future<void> _confirm() async {
    final slot = _slot;
    if (slot == null) return;
    HapticFeedback.lightImpact();
    setState(() => _busy = true);
    try {
      await Repository.instance.createDoubleBooking(
        shopId: widget.shop.id,
        date: _dateParam,
        startMinute: slot.startMinute,
        firstServiceId: _yourService.id,
        secondServiceId: _friendService.id,
        guestName: _guestController.text.trim().isEmpty
            ? null
            : _guestController.text.trim(),
      );
      notifyBookingsChanged();
      showBookingsBadge();
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, size: 44, color: Palette.goldDark),
              const SizedBox(height: 12),
              Text(l.doubleBooked, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.actionDone),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar(localizedError(AppLocalizations.of(context), e));
      if (e.code == errCodeSlotTaken) _loadSlots();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).serverUnreachable)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final today = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: Text(l.bookForTwo)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(widget.shop.name, style: text.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  l.bookForTwoSub(money(l, l.localeName, _discount)),
                  style: text.bodyMedium?.copyWith(color: Palette.goldDark),
                ),
                const SizedBox(height: 24),
                Text(l.pickTwoServices, style: text.labelSmall),
                const SizedBox(height: 10),
                _ServicePicker(
                  label: l.yourCut,
                  services: _bookable,
                  selected: _yourService,
                  onChanged: (s) {
                    setState(() => _yourService = s);
                    _loadSlots();
                  },
                ),
                const SizedBox(height: 12),
                _ServicePicker(
                  label: l.friendsCut,
                  services: _bookable,
                  selected: _friendService,
                  onChanged: (s) {
                    setState(() => _friendService = s);
                    _loadSlots();
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _guestController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l.friendsName,
                    hintText: l.friendsNameHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 28),
                Text(l.selectDate, style: text.labelSmall),
                const SizedBox(height: 10),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 14,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final day = DateTime(today.year, today.month, today.day)
                          .add(Duration(days: i));
                      final open = _openWeekdays.contains(day.weekday % 7);
                      final selected = day.year == _date.year &&
                          day.month == _date.month &&
                          day.day == _date.day;
                      return _DateChip(
                        day: day,
                        open: open,
                        selected: selected,
                        onTap: open
                            ? () {
                                setState(() => _date = day);
                                _loadSlots();
                              }
                            : null,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
                Text(l.selectTime, style: text.labelSmall),
                const SizedBox(height: 10),
                FutureBuilder<List<Slot>>(
                  future: _slotsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    // A failed request must never render the same as "no slots
                    // today" — that reads as a scheduling problem when it's
                    // actually a server/network one, and hides the real cause.
                    if (snapshot.hasError) {
                      final message = snapshot.error is ApiException
                          ? (snapshot.error as ApiException).message
                          : l.serverUnreachable;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message,
                              style: text.bodyMedium?.copyWith(color: Palette.error),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: _loadSlots,
                              child: Text(l.actionTryAgain),
                            ),
                          ],
                        ),
                      );
                    }
                    final slots = snapshot.data ?? const <Slot>[];
                    if (slots.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(l.noFreeSlots, style: text.bodyMedium),
                      );
                    }
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in slots)
                          _SlotChip(
                            label: clockTime(l, l.localeName, s.startMinute),
                            selected: _slot?.startMinute == s.startMinute,
                            onTap: () => setState(() => _slot = s),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          _ConfirmBar(
            enabled: _slot != null && !_busy,
            busy: _busy,
            label: l.confirmDouble(money(l, l.localeName, _totalPayable)),
            summary: l.doubleSummary(
              money(l, l.localeName, _totalPayable),
              money(l, l.localeName, _totalSaved),
            ),
            onPressed: _confirm,
          ),
        ],
      ),
    );
  }
}

class _ServicePicker extends StatelessWidget {
  final String label;
  final List<Service> services;
  final Service selected;
  final ValueChanged<Service> onChanged;

  const _ServicePicker({
    required this.label,
    required this.services,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Service>(
          isExpanded: true,
          value: selected,
          items: [
            for (final s in services)
              DropdownMenuItem(
                value: s,
                child: Text(
                  '${s.name} · ${money(l, l.localeName, s.price)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (s) {
            if (s != null) onChanged(s);
          },
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final DateTime day;
  final bool open;
  final bool selected;
  final VoidCallback? onTap;

  const _DateChip({required this.day, required this.open, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      child: Opacity(
        opacity: open ? 1 : 0.35,
        child: Container(
          width: 60,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Palette.charcoal : Palette.card,
            border: Border.all(color: selected ? Palette.charcoal : Palette.border),
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
          child: Column(
            children: [
              Text(
                localizedWeekday(l, day).toUpperCase(),
                style: text.labelSmall?.copyWith(
                  color: selected ? Palette.goldSoft : Palette.inkFaint,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${day.day}',
                style: text.titleLarge?.copyWith(
                  color: selected ? Colors.white : Palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SlotChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Palette.gold : Palette.card,
          border: Border.all(color: selected ? Palette.gold : Palette.border),
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        child: Text(
          label,
          style: text.bodyMedium?.copyWith(
            color: selected ? Palette.charcoal : Palette.ink,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _ConfirmBar extends StatelessWidget {
  final bool enabled;
  final bool busy;
  final String label;
  final String summary;
  final VoidCallback onPressed;

  const _ConfirmBar({
    required this.enabled,
    required this.busy,
    required this.label,
    required this.summary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: Palette.card,
        border: Border(top: BorderSide(color: Palette.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(summary, style: text.bodySmall?.copyWith(color: Palette.goldDark)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: enabled ? onPressed : null,
            style: FilledButton.styleFrom(
              backgroundColor: Palette.gold,
              foregroundColor: Palette.charcoal,
              minimumSize: const Size.fromHeight(50),
            ),
            child: busy
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Palette.charcoal),
                  )
                : Text(label),
          ),
        ],
      ),
    );
  }
}
