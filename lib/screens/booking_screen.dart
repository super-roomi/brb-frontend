import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/refresh.dart';
import '../theme.dart';

class BookingScreen extends StatefulWidget {
  final ShopDetail shop;
  // Optional preselection carried in from quick booking's "Customize" action,
  // so the customize screen opens exactly where the express flow left off.
  final Service? initialService;
  final DateTime? initialDate;
  final int? initialStartMinute;

  const BookingScreen({
    super.key,
    required this.shop,
    this.initialService,
    this.initialDate,
    this.initialStartMinute,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late Service _service = widget.initialService ?? widget.shop.services.first;
  late DateTime _date = widget.initialDate ?? _firstOpenDate();
  // null = any available barber.
  String? _barberId;
  Slot? _slot;
  Future<List<Slot>>? _slotsFuture;
  bool _busy = false;
  // One-shot: preselect this start time once the first slot list loads.
  int? _pendingStartMinute;

  /// Days the shop opens at all, used to disable closed dates in the strip.
  late final Set<int> _openWeekdays =
      widget.shop.openingHours.map((h) => h.weekday).toSet();

  @override
  void initState() {
    super.initState();
    _pendingStartMinute = widget.initialStartMinute;
    _loadSlots();
  }

  DateTime _firstOpenDate() {
    var day = DateTime.now();
    for (var i = 0; i < 8; i++) {
      final weekday = day.weekday % 7; // DateTime: Mon=1..Sun=7 → 0=Sunday
      if (widget.shop.openingHours.any((h) => h.weekday == weekday)) return day;
      day = day.add(const Duration(days: 1));
    }
    return DateTime.now();
  }

  // ASCII YYYY-MM-DD for the API — must not pick up locale digit shaping
  // (e.g. Arabic-Indic numerals) from Intl.defaultLocale.
  String get _dateParam =>
      '${_date.year.toString().padLeft(4, '0')}-'
      '${_date.month.toString().padLeft(2, '0')}-'
      '${_date.day.toString().padLeft(2, '0')}';

  void _loadSlots() {
    final future = Repository.instance.availability(
      shopId: widget.shop.id,
      serviceId: _service.id,
      date: _dateParam,
      barberId: _barberId,
    );
    // If quick booking handed us a start time, preselect it once its slot list
    // arrives (one-shot — cleared so later reloads don't re-apply it).
    final pending = _pendingStartMinute;
    if (pending != null) {
      future.then((slots) {
        if (!mounted) return;
        for (final s in slots) {
          if (s.startMinute == pending) {
            setState(() => _slot = s);
            break;
          }
        }
      }).catchError((_) {});
      _pendingStartMinute = null;
    }
    setState(() {
      _slot = null;
      _slotsFuture = future;
    });
  }

  Future<void> _confirm() async {
    final slot = _slot;
    if (slot == null) return;
    setState(() => _busy = true);
    try {
      final reservation = await Repository.instance.createReservation(
        shopId: widget.shop.id,
        serviceId: _service.id,
        date: _dateParam,
        startMinute: slot.startMinute,
        barberId: _barberId,
      );
      notifyBookingsChanged();
      showBookingsBadge();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => _ConfirmedDialog(reservation: reservation),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      if (e.code == 'SLOT_TAKEN') _loadSlots();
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
    // One clock read per rebuild instead of one per date chip.
    final today = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: Text(l.bookAppointment)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(widget.shop.name, style: text.headlineSmall),
                const SizedBox(height: 24),
                Text(l.selectService, style: text.labelSmall),
                const SizedBox(height: 10),
                for (final service in widget.shop.services)
                  _ServiceOption(
                    service: service,
                    selected: service.id == _service.id,
                    onTap: () {
                      _service = service;
                      _loadSlots();
                    },
                  ),
                if (widget.shop.barbers.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(l.selectBarber, style: text.labelSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _BarberChip(
                        label: l.anyAvailable,
                        selected: _barberId == null,
                        onTap: () {
                          _barberId = null;
                          _loadSlots();
                        },
                      ),
                      for (final b in widget.shop.barbers)
                        _BarberChip(
                          label: b.name,
                          selected: _barberId == b.id,
                          onTap: () {
                            _barberId = b.id;
                            _loadSlots();
                          },
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 28),
                Text(l.selectDate, style: text.labelSmall),
                const SizedBox(height: 10),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 14,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final day = today.add(Duration(days: i));
                      final open = _openWeekdays.contains(day.weekday % 7);
                      final selected = DateUtils.isSameDay(day, _date);
                      return _DateChip(
                        day: day,
                        open: open,
                        selected: selected,
                        onTap: open
                            ? () {
                                _date = day;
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
                    if (snapshot.hasError) {
                      return Text(
                        snapshot.error.toString(),
                        style: text.bodyMedium?.copyWith(color: Palette.error),
                      );
                    }
                    final slots = snapshot.data ?? const [];
                    if (slots.isEmpty) {
                      return Text(
                        l.noFreeSlots,
                        style: text.bodyMedium,
                      );
                    }
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final slot in slots)
                          _SlotChip(
                            label: clockTime(l, l.localeName, slot.startMinute),
                            selected: _slot?.startMinute == slot.startMinute,
                            onTap: () => setState(() => _slot = slot),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          DecoratedBox(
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
                      Text(
                        '${_service.name} · ${l.minutesShort(_service.durationMin)}',
                        style: text.bodyMedium,
                      ),
                      Text(money(l, l.localeName, _service.price), style: text.titleMedium),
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
          ),
        ],
      ),
    );
  }
}

class _ServiceOption extends StatelessWidget {
  final Service service;
  final bool selected;
  final VoidCallback onTap;

  const _ServiceOption({
    required this.service,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? Palette.charcoal : Palette.card,
            border: Border.all(
              color: selected ? Palette.charcoal : Palette.border,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: text.titleMedium?.copyWith(
                        color: selected ? Colors.white : Palette.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.minutesShort(service.durationMin),
                      style: text.bodySmall?.copyWith(
                        color: selected ? Colors.white70 : Palette.inkFaint,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                money(l, l.localeName, service.price),
                style: text.titleMedium?.copyWith(
                  color: selected ? Palette.goldSoft : Palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarberChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BarberChip({required this.label, required this.selected, required this.onTap});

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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_outline, size: 16, color: selected ? Palette.goldSoft : Palette.inkSoft),
            const SizedBox(width: 6),
            Text(
              label,
              style: text.labelLarge?.copyWith(
                color: selected ? Colors.white : Palette.ink,
                letterSpacing: 0.2,
              ),
            ),
          ],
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

  const _DateChip({
    required this.day,
    required this.open,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Closed days are dimmed with a translucent paper-colored veil
    // (foregroundDecoration) instead of an Opacity widget — Opacity forces an
    // offscreen saveLayer per chip on every scroll frame; a veil is one rect.
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      child: Container(
        width: 62,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Palette.charcoal : Palette.card,
          border: Border.all(color: selected ? Palette.charcoal : Palette.border),
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        foregroundDecoration: open
            ? null
            : const BoxDecoration(
                color: Color(0xA6FAFAFA), // paper @ 65% ≈ old 0.35 opacity
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
        child: Column(
          children: [
            Text(
              DateFormat('EEE').format(day).toUpperCase(),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Palette.charcoal : Palette.card,
          border: Border.all(color: selected ? Palette.charcoal : Palette.borderStrong),
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        child: Text(
          label,
          style: text.labelLarge?.copyWith(
            color: selected ? Palette.goldSoft : Palette.ink,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}

class _ConfirmedDialog extends StatelessWidget {
  final Reservation reservation;

  const _ConfirmedDialog({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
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
