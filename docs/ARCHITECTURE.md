# Architecture

> Target of `PLAN.md` step 2. Follows the [official Flutter guide](https://docs.flutter.dev/app-architecture/guide): views, view models, repositories, services.

## 1. In one picture
```
 view (what is seen)          features/<name>/view/
   | reads state, calls a method
 view model (what happens)    features/<name>/<name>_view_model.dart
   | knows no widget, no SQL, no HTTP
 repository (the facts)       features/<name>/<name>_repository.dart, core/entries/
   | reads and writes the LOCAL database only
 local database  <---->  sync engine  <---->  HYDRA server
   core/db/               core/sync/            core/api/
```
**A screen never waits for the network.** It reads the local database, which tells it when something changed. Only the sync engine talks to the server.
Exceptions, both online only: sign-in, and decisions in Gestion mode.

## 2. Folders
```
lib/
  main.dart            starts the app, nothing else
  app/                 router, theme, start, which face for which role
  core/
    api/               HTTP client, server models, error words
    db/                Drift tables, one file per table, migrations
    entries/           Entry, EntryDraft, EntryRepository: the one way to save a fact
    sync/              outbox, sender, puller, background job
    capture/           camera, voice, position, file store
    session/           person, rights, company settings, device
    ui/                buttons, cards, number pad, status, sync bar, icons
    l10n/              app_fr.arb, app_ar.arb
  features/
    home/  work/  delivery/  problem/  paper/  team/  money/  outbox/
    (later) workers/  decide/  map/
test/                  same tree as lib/
testing/               fakes shared by the tests
contract/examples/     JSON shared with the server tests
tools/                 guards.dart, also.dart, links.json: a package of its own
```

## 3. Who may use whom
| From | May import | May not import |
|---|---|---|
| `app/` | everything | |
| `features/x/` | `core/` | **another feature**, a plugin, Drift, `dio` or `http` |
| `core/ui/` | Flutter, `l10n` | database, network, features |
| `core/sync/` | `api`, `db`, `entries`, `capture` (files), `session` | features, `ui` |
| the rest of `core/` | `core/` below it: exact list in `tools/src/architecture.dart` | features |

Two features need the same thing? It goes down into `core/`. A feature needs to open another? It asks the router by name.
GitHub checks this table (`tools/guards.dart`), so it does not depend on memory. A new file outside `app/`, `core/` and `features/` is refused: the prototype only gets smaller.

## 4. The patterns, and where each is used
| Pattern | Where | Why |
|---|---|---|
| **Repository** | One per kind of fact | The screen does not know where data comes from |
| **Outbox** | `core/sync` | Saving and « to be sent » are written in one transaction: no fact without its sending |
| **State machine** | Life of an entry (`SYNC.md` §2) | One list of allowed changes, tested |
| **Registry of actions** | `app/actions.dart` | A new action is one folder and one line. Home, rights and touch test read the list |
| **Port and adapter** | `CameraPort`, `VoicePort`, `LocationPort`, `Clock`, `HydraApi` | A plugin can be replaced in one file; tests use fakes |
| **Append only** | Entries | Nothing to merge, history kept |

No other pattern without a reason in the pull request. No base classes « for later », no event bus, no service locator.

## 5. Packages chosen
| Need | Choice | Why | Not |
|---|---|---|---|
| State and dependencies | `flutter_riverpod` 3, plain `Notifier`, no generator | Tests replace any part without a screen | `setState` across screens; two state libraries |
| Database | `drift` | Transactions, migrations, streams, active | Isar: the original stopped in 2023, the community copy only gets corrections |
| Navigation | `go_router` | Advised by Flutter | |
| Camera | `camera` (flutter.dev) | Opens at once, no second confirmation, app is not closed behind it | `image_picker`: opens another app; Android may then close ours |
| Voice | `record` | Already used and works | |
| Position | `geolocator` | Already used | |
| Background | `workmanager` | Uses Android's own scheduler | A permanent service |
| Secret storage | `flutter_secure_storage` | Token outside the database | |

Generated code: Drift only. A new package needs one line in the pull request: maintained since when, size added, what it replaces.
Check versions on pub.dev on the day of step 2.

## 6. Small files
| | Aim | Refused |
|---|---|---|
| Any file | 250 lines | more than 400 |
| Function | 30 lines | more than 60 |
| `build` method | 40 lines | more than 80: extract a widget **class**, not a function |

Old files above the limit may only shrink. Largest on 24/12/2026: `report_sheet_actions.dart` 1,110, `save_report_screen.dart` 893, `owner_map_screen.dart` 847, `sync_service.dart` 744.
Generated files do not count.

## 7. What a feature looks like
```
features/work/
  work_action.dart        name, icon, colour, right, touch budget, kind
  work_view_model.dart    draft → save
  view/work_screen.dart
  view/article_field.dart
```
```dart
class WorkViewModel extends Notifier<WorkState> {
  @override
  WorkState build() => WorkState(article: ref.read(lastArticleProvider));

  Future<void> send() async {
    await ref.read(entryRepositoryProvider).save(state.toDraft()); // local, one transaction
    state = state.copyWith(sent: true);                            // the screen closes now
  }
}
```
No `await` on the network, no widget, no text for the user in this file.

## 8. Tests
| What | How |
|---|---|
| View model | Fakes from `testing/`, no widget |
| Repository, outbox | Drift in memory |
| Each action | Widget test that **counts the touches** and compares with the budget |
| Contract | Each file of `contract/examples/` is read and written by the app, and by a server test |
| Database change | Opens a saved copy of the version before |
| Airplane story | 40 entries, 60 photos, cut in the middle, app killed: all arrive once |
| Real phone | By hand before each release: list in `PERFORMANCE.md` §5 |

## 9. From the prototype
| Keep | Rebuild | Remove |
|---|---|---|
| Voice recorder and player, thread of answers, delivery with a dispute, map with groups, position rules, ideas of the tests | Saving, sending, sign-in, home, capture screen | Direct calls to the old database, local counter used as identity, role chosen when building, `fix_report_detail*.py` |
