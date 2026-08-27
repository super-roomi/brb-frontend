import 'package:flutter/foundation.dart';

/// Bumped whenever something changes the customer's bookings (a new booking, a
/// barber decision seen via notifications, or opening the Bookings tab). The
/// bookings screen listens and reloads — fixes new bookings not appearing until
/// a manual pull-to-refresh.
final ValueNotifier<int> bookingsRefresh = ValueNotifier<int>(0);

void notifyBookingsChanged() => bookingsRefresh.value++;

/// True when there's a booking update the user hasn't looked at yet — one they
/// just made, or a barber's accept/decline that arrived via push. Drives the
/// golden dot on the Bookings tab; cleared the moment they open that tab.
final ValueNotifier<bool> bookingsBadge = ValueNotifier<bool>(false);

void showBookingsBadge() => bookingsBadge.value = true;

void clearBookingsBadge() => bookingsBadge.value = false;

/// Bumped when a new booking request arrives for the signed-in barber, driven
/// by the NEW_RESERVATION push (see services/push_service.dart). The barber
/// dashboard listens and reloads its queue, so a request shows up on its own
/// instead of waiting for a manual pull-to-refresh.
final ValueNotifier<int> barberRequestsRefresh = ValueNotifier<int>(0);

void notifyBarberRequestsChanged() => barberRequestsRefresh.value++;
