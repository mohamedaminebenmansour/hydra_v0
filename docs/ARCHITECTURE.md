# Architecture

> Follows the [official Flutter guide](https://docs.flutter.dev/app-architecture/guide): views, view models, repositories, services.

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
    session/           person, token, sites, rights, company settings, language
    form/              the shared form: camera, draft, voice, « Envoyer »
    ui/                buttons, cards, photos, status, colours, sizes
    l10n/              app_fr.arb, app_ar.arb, app_en.arb; languages, numbers, dates
  features/
    home/  work/  delivery/  problem/  paper/  team/  money/  manage/  his/  outbox/
    sign_in/  me/
    (later) workers/  decide/  map/
test/                  same tree as lib/
testing/               fakes shared by the tests; `live/play.dart` touches the real app on a real server, by hand
contract/examples/     JSON shared with the server tests
tools/                 guards.dart, also.dart, links.json: a package of its own
```

**One switch: `HYDRA_SHARE_IN`** (T197, D304), off by default. Off, HYDRA is absent from « Partager » of Android: the filter is on the alias `.ShareDoor` of the manifest, disabled at the build, and `shareInProvider` reads nothing. A sound that already waits as a draft is still shown, and can be sent. On: `flutter build apk --dart-define=HYDRA_SHARE_IN=true`; `android/app/build.gradle.kts` reads the same word, so the two cannot differ.

**Another switch: `HYDRA_TEST`** (T368), off by default: the version tried by hand on invented data. On: a line at the top of every page (`app/test_strip.dart`), the number of the build in « Moi », and on Android another name and another place (`.essai`), so that it never replaces the real app. Built by GitHub: `TEST-VERSION.md`.

## 3. Who may use whom
| From | May import | May not import |
|---|---|---|
| `app/` | everything | |
| `features/x/` | `core/` | **another feature**, a plugin, Drift, `dio` or `http` |
| `core/form/` | the other folders of `core/` except `db` | features |
| `core/ui/` | Flutter, `l10n`, `flutter_svg` (`pictures.dart` only) | database, network, features |
| `core/sync/` | `api`, `db`, `entries`, `capture` (files), `session` | features, `ui` |
| the rest of `core/` | `core/` below it: exact list in `tools/src/architecture.dart` | features |

Two features need the same thing? It goes down into `core/`. A feature needs to open another? It asks the router by name.
GitHub checks this table (`tools/guards.dart`), so it does not depend on memory. A new file outside `app/`, `core/` and `features/` is refused.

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
| Voice | `record` | AAC in the size we need | |
| Code of the office | `zxing2` | An ordinary algorithm in Dart on the pictures of `camera`. Not `mobile_scanner`: on Android it reads with a learned model (D160) | |
| Voice of the office | `just_audio` | Plays AAC and Opus, what browsers record. The phone never speaks by itself (D160) | |
| Position | `geolocator` | Already used | |
| Background | `workmanager` | Uses Android's own scheduler | A permanent service |
| Weight and proof of a photo | `flutter_image_compress`, `crypto` | The phone's own code, outside the drawing thread; SHA-256 | |
| Evening reminder | `flutter_local_notifications`, `timezone` | No server and no exact alarm permission needed | |
| Network | `connectivity_plus` | Wi-Fi or not, network back | |
| Secret storage | `flutter_secure_storage` | Token outside the database | |
| Our drawings | `flutter_svg` | The same SVG files as the website, two colours chosen in the code; published since 2018, 0.9 MB in the Android file | PNG: one file for each size and colour |
| Lock of the phone | `local_auth` | Before « Mon argent »: finger, face or code | |

Generated code: Drift (in git) and the texts (not in git, made by `flutter pub get`). A new package needs one line in the pull request: maintained since when, size added, what it replaces.

## 6. Small files
| | Aim | Refused |
|---|---|---|
| Any file | 250 lines | more than 400 |
| Function | 30 lines | more than 60 |
| `build` method | 40 lines | more than 80: extract a widget **class**, not a function |

Generated files do not count.

## 7. What a feature looks like
An action that records a fact is **one file**: its name, picture, colour, right, touch budget, and the fields it asks beside photo, voice and note.
```dart
final workAction = EntryAction(
  kind: EntryKind.work, path: '/work', pic: Pic.work, tone: Tone.work,
  right: 'FIELD_CREATE', touches: 3,
  label: (words) => words.work, photoHint: (words) => words.hintWork,
  fields: const WorkFields(),   // article, quantity
);
```
A field calls `change`, and nothing else: `ref.read(entryFormProvider(kind).notifier).change((d) => d.copyWith(…))`.
Camera, voice, position, draft, « Envoyer », « Annuler » and « Corriger » are in `core/form/` and `core/entries/`, once for all.

A page that only reads (`home`, `outbox`, `money`) watches a provider of `core/`. A page with its own logic (`sign_in`) has a view model beside it: no widget, no text, no `await` on the network except sign-in.

## 8. Tests
| What | How |
|---|---|
| View model | Fakes from `testing/`, no widget |
| Repository, outbox | Drift in memory |
| Each action | Widget test that **counts the touches** and compares with the budget |
| Contract | Each file of `contract/examples/` is read and written by the app, and by a server test |
| Database change | Opens a saved copy of the version before |
| Airplane story | 40 entries, 60 photos, then 20 messages; cut in the middle, app killed: all arrive once |
| Real phone | By hand before each release: list in `PERFORMANCE.md` §5 |

## 9. The prototype
Removed at step 2 with its database, its connection and its local counters. Its map, voice player and thread of answers can be read in git (`git show 7e28656 -- lib`) when a step needs the idea.
