import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../capture/providers.dart';
import '../db/providers.dart';
import '../session/providers.dart';
import 'entry.dart';
import 'entry_draft.dart';
import 'entry_repository.dart';

final entryRepositoryProvider = Provider<EntryRepository>(
  (ref) => EntryRepository(
    ref.watch(databaseProvider),
    ref.watch(fileStoreProvider),
    ref.watch(clockProvider),
    ref.watch(personIdProvider) ?? '',
  ),
);

/// The message whose question is answered: its « Répondre » was touched.
final askedMessageProvider = NotifierProvider<AskedMessage, String?>(
  AskedMessage.new,
);

class AskedMessage extends Notifier<String?> {
  @override
  String? build() => null;

  void choose(String messageId) => state = messageId;
}

/// A shared voice that was never sent has no button on the home page.
final sharedWaitsProvider = StreamProvider<bool>(
  (ref) => ref.watch(entryRepositoryProvider).watchHasDraft(EntryKind.shared),
);

final myEntriesProvider = StreamProvider<List<Entry>>(
  (ref) => ref.watch(entryRepositoryProvider).watchMine(),
);

final waitingProvider = StreamProvider<Waiting>(
  (ref) => ref.watch(entryRepositoryProvider).watchWaiting(),
);
