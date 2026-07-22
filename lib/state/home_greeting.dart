import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Which of the home hero's greetings to show. Chosen once per app launch by
/// [initHomeGreeting] and then held fixed for the whole session — it must not
/// change as the user moves between tabs. The home screen takes it modulo the
/// greeting count.
final ValueNotifier<int> greetingIndex = ValueNotifier<int>(0);

const _storageKey = 'home_greeting_index';

/// Advances the greeting by one for this launch and remembers it for the next,
/// so successive app opens cycle through the greetings. Best-effort: if secure
/// storage is unavailable it just falls back to the first greeting. Call once
/// at startup, before the first frame, so the greeting is settled before the
/// home screen builds (no mid-session swap).
Future<void> initHomeGreeting() async {
  try {
    const storage = FlutterSecureStorage();
    final stored = int.tryParse(await storage.read(key: _storageKey) ?? '') ?? -1;
    final next = stored + 1;
    greetingIndex.value = next;
    await storage.write(key: _storageKey, value: next.toString());
  } catch (_) {
    greetingIndex.value = 0;
  }
}
