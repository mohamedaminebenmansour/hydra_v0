import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../api/hydra_api.dart';
import '../api/models/evening_answer.dart';
import '../api/providers.dart';
import '../entries/providers.dart';
import '../session/providers.dart';
import 'providers.dart';

/// The day of a fact, on the clock of the person.
String dayOf(DateTime at) =>
    DateFormat('yyyy-MM-dd', 'en').format(at.toLocal());

/// What the office holds today of this site, after this phone sent what it
/// can. Null: no network, or a server that does not know the evening. Read
/// again when nothing waits any more.
final eveningProvider = FutureProvider.autoDispose
    .family<Evening?, ({String siteId, String day})>((ref, asked) async {
      ref.watch(waitingProvider.select((w) => (w.value?.total ?? 0) == 0));
      final person = ref.read(sessionProvider);
      final api = ref.read(hydraApiProvider);
      final sync = ref.read(syncProvider.notifier);
      if (person == null) return null;
      // Not while the page is being drawn: the sending changes its state.
      await Future<void>.value();
      // Many photos take minutes: what is there is shown before.
      await sync.now().timeout(_sending, onTimeout: () => null);
      try {
        return await api.evening(person.token, asked.siteId, asked.day);
      } on HydraUnreachable {
        return null;
      } on HydraRefusal {
        return null;
      }
    });

const _sending = Duration(seconds: 8);
