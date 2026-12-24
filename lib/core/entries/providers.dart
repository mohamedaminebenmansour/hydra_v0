import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../capture/providers.dart';
import '../db/providers.dart';
import '../session/providers.dart';
import 'entry.dart';
import 'entry_repository.dart';

final entryRepositoryProvider = Provider<EntryRepository>(
  (ref) => EntryRepository(
    ref.watch(databaseProvider),
    ref.watch(fileStoreProvider),
    ref.watch(clockProvider),
    ref.watch(personIdProvider) ?? '',
  ),
);

final myEntriesProvider = StreamProvider<List<Entry>>(
  (ref) => ref.watch(entryRepositoryProvider).watchMine(),
);

final waitingProvider = StreamProvider<Waiting>(
  (ref) => ref.watch(entryRepositoryProvider).watchWaiting(),
);
