import 'package:flutter/foundation.dart';

/// Bumped whenever something changes the customer's bookings (a new booking, a
/// barber decision seen via notifications, or opening the Bookings tab). The
/// bookings screen listens and reloads — fixes new bookings not appearing until
/// a manual pull-to-refresh.
final ValueNotifier<int> bookingsRefresh = ValueNotifier<int>(0);

void notifyBookingsChanged() => bookingsRefresh.value++;
