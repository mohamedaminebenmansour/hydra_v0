# What is linked to what

**Read before changing anything.** Find the line of what you change. Each item on the right is changed too, or the pull request says « not concerned, because… ».
« Server » is the repository `hydraManagmnet`; there, also run `python tools/hydra/hydra.py also <files>`.

> `dart run tools/also.dart` gives the links of the files you changed, from `tools/links.json`. GitHub refuses a forgotten MUST of that file; the lines marked ● here have one, or a test, as soon as their code exists.
> A MUST that is not concerned is answered in the commit message: `Not concerned (table): reason`. A link nobody wrote goes here, and into `tools/links.json` when a path can show it.

## 1. App and server
| If you change… | Look at… | |
|---|---|---|
| A field of an entry | `contract/examples/`, `EntryDraft` (what older phones wrote must still be read), `terrain-mobile.md` on the server, `SiteEntryService.NewEntry`, the office screen that shows it, its Excel | ● |
| A kind of entry | `ADD-AN-ACTION.md`; on the server: list of kinds, what « Accepter » does, rights, history, the page « Saisies de terrain » | ● |
| A status or its word | State machine and its test, `StatusChip`, `StepsTrack`, the three languages, the server list of changes, the words of the office | ● |
| A right | Which button is shown, **and** the refusal of the server. Hiding a button protects nothing | ● |
| A limit (files, size, seconds) | App setting, server limit, message in the three languages | ● |
| Sign-in, length, revocation | Outbox of another person, entries kept after the end, page of the users in HYDRA | |
| An article is stopped or renamed on the server | Last article used, drafts, list on the phone. An entry already recorded keeps its article | |

## 2. Inside the app
| If you change… | Look at… | |
|---|---|---|
| A table | Migration, test from the version before, cleaning of old data, size of the outbox | ● |
| Saving an entry | All actions, « Corriger », drafts, the airplane story | ● |
| The shared form (`core/form`) | Every action, « Corriger », touch test | ● |
| The sentence of a photo on the server (`common/PhotoProof`) | `photo_proof.dart`, words `proof*` in three languages, `photo_proof_test.dart` has the same sentences | |
| Keeping a photo (`FileStore.keepPhoto`) | `UnreadablePhoto` is said by `CapturePage`; `see_photo_test.dart` with the drawn `testing/photo.jpg` | ● |
| The kinds of big work (`place/WorkKind` on the server) | `WorkKind` in `places_answer.dart`, `big_work.dart`, a picture and a word in three languages, `big_work_test.dart` | |
| The pictures of a step (`guard/StepPictures.KNOWN` on the server) | A file with this name in `assets/pictures` and in `frontend/public/pictures`; `stepPic` in `place_steps.dart` | |
| `place.workKind`, `bigWorks` (work without a plan) | `EntryPlace`, `FreeSteps`, `work-without-plan-request.json` in both repositories, `big_work_test.dart` | |
| `place.rock`, `sites[].rocks` (T398) | `EntryPlace.rock`, `RockField`, the bar of « Accueil », `rock-entries-request.json` in both repositories, `rock_test.dart` | |
| `step = NOTED` of a WORK still `PENDING` (T415) | `EntryState.ofServer` (it does not wait), `EntryStates` (its word), three languages, `NotedEntry` on the server; `rock_test.dart` | |
| The place at the head of a note (`place/PhoneWork.say` on the server: « Conduite 1 — Pose de P2 à P3 ») | `EntryRepository.save`: a correction with another place does not repeat it (T420), `entry_repository_test.dart` | |
| `sites[].rockToMeasure`, `steps[].hidesRock`, `place.why` (T400) | `RockOver`, `EntryPlace.why`, `PhoneWork.WHY` on the server: the three codes, `rock_test.dart` | |
| Camera, voice or position | Every action, permission texts for Android and iPhone, `PERFORMANCE.md` | |
| A shared piece of `core/ui` | Every screen that uses it, large text, the three languages | |
| The text of a button | The three languages, recorded name, help page, touch test | ● |
| « Gestion » (`mobile/manage` on the server: codes of `looks`, `why`, `figures`) | `manage_words.dart` and the three languages (an unknown code gets a general sentence), `manage-response.json` in both repositories, `manage_test.dart` | |
| The warnings of « Gestion » (`warning/WarningQuery` on the server: a kind, its figures) | `ManageWarning`, `warning_card.dart` and the three languages (an unknown kind shows the `reason` of the server), `manage-warning-request.json` in both repositories; what a press opens: « Il me faut » and « Équipe » | |
| The account of a subcontractor (`subaccess/` on the server, `/api/sub/`) | `HydraPage.his`, `hisWork` and `hisMine`, `HisAnswer`, `HisWork`, `features/his/` (`his_disagree.dart`: « Je ne suis pas d'accord », `sayNo`, needs the network, its reasons are a list and go to the office in French), `SignedIn.his`, the redirection of `app/router.dart`, `SyncEngine(his:)`, `SubFacts`; `sub-*.json` in both repositories, `his_test.dart` | |
| What a subcontractor proposes (`SubProposals`, `SubAnswers` on the server) | `SubFacts`, `EntryKind.proposal`, `SubProposal`, `features/home/sub_bar.dart`, `features/his/his_day_page.dart`, `his_problem_page.dart`, `his_sent.dart`; `core/form/machine_fields.dart` and `hours_card.dart` serve « Équipe » too; `proposal-*.json` in both repositories, `sub_bar_test.dart` | |
| The home page | Budget of five buttons, rights, both faces | |
| A setting of the company | Default in the app, server setting, screen « Entreprise », what an old app does | |
| A package | Its adapter only. If a feature changes too, the adapter was wrong | |

| The code of the office on the server (`PhoneCodes`: `HYDRA-` and 8 digits, never a 9 first; `SubTokens`: `HYDRA-ST-` and 10 digits, always a 9 first) | `scan_view.dart`, `office_code.dart` | |
| What a message became on the server (`VoiceMine`), its subjects (`MATERIAL`, `DANGER`…) | `office_message.dart`, `message_card.dart`, `say_action.dart`; a subject the phone does not know is not shown | |
| The hours of notices on the server (`PushService.siteHours`, `news` of the start) | `NewsHours`, `openingAfter`; null = the company wants none | ● |
| What the phone tells by itself (`OfficeNews`) | `newsOf`, its words in three languages, `start.dart`; never a name, an amount or a site | ● |
| What Android may share into the app (`AndroidManifest.xml`) | `ShareReceiver.kt`, `SharedSound.isSound`, the types that the server takes (`PhoneFile`), rule C1 | ● |
| A reason of refusal on the server (`RefuseReason`) | `refusal_card.dart`: its picture and its words in three languages; until then the words of the office | |
| A picture name given by the server (`WorkPictures`) | `Pic`, and `looks.dart` for the word of a kind of work; until then the general picture | ● |
| A picture (`assets/pictures`) | `Pic`, the same drawing on the website | ● |
| A kind of problem on the server | `problem_action.dart`: its picture and its words in three languages; until then the words of the office and the picture « autre » | |
| Lines, pieces and messages of the map on the server (`PhonePlaces`, `PhoneWork`) | `places_answer.dart`, `EntryPlace`, `place_choice.dart`; `contract/examples/places-*.json` in the two repositories | ● |
| A step of a piece (`STEEL`, `FORM`, `POUR`, `DONE`) or what is asked before the concrete | `Piece.steps`, `place_steps.dart`, `mine_page.dart`, three languages | |
| What may be asked on the server (`MobileNeeds`: `things`, `usual`, `MATERIAL`, `MACHINE`, `PEOPLE`, `OTHER`) and where a request is (`DECIDE`, `SERVE`, `ORDER_VISA`, `ORDERED`, `DONE`) | `Thing`, `NeedFacts`, `need_action.dart`, `entry_states.dart` in three languages; `contract/examples/need-*.json` in the two repositories. `things` absent = a server from before: « Livraison » stays | ● |
| The day of a site (`MobileEvening`: `missing`, `closed`; kind `DAY`) | `Evening`, `EveningGap`, `eveningProvider`, `said_here.dart`; `contract/examples/day-*.json`, `evening-*.json` in the two repositories | ● |
| The orders awaited here on the server (`Arrivals`: `awaited`, `orderId`, `ALL`, `MISSING`, `DAMAGED`) | `Awaited`, `ArrivalFacts`, `arrival_fields.dart`; the answer (`OPEN`, `SOLVED`) `DeliveryAnswer`, `delivery_card.dart`, `office_news.dart`; `contract/examples/arrival-*.json` in the two repositories | ● |
| The points of a line and their place on the earth (`points[].lat`, `lng` of `places`) | `WorkLine.drawn`, `place_here.dart`, `here_card.dart` | ● |
| The grounds of a stretch on the server (`EARTH`, `ROCK`, `SAND`, `asksGround`) | `ground.dart`, `ground_field.dart`; `contract/examples/ground-entries-request.json` in the two repositories | ● |
| The subcontractors and the machines of a site on the server (`MobileStart.companies`, `machines`, `MobileTeam`) | `Company`, `LastMachine`, `MachineLine`, `machine_fields.dart`; `contract/examples/team-*.json` in the two repositories. `machines` absent = a server from before: no machine is asked, it would be lost | ● |
| A reason why a machine did not work (`BREAKDOWN`, `WAITING`, `RAIN`) | `Idle`, `machine_fields.dart`: its picture and its word in three languages | |
| What the phone says of itself (`PhoneStates.Sent` on the server, T408) | `PhoneStateTeller`, `PhoneFacts.kt`, `phone-state-request.json` in the two repositories, `phone_state_test.dart`; the words of a failure: `phone-state.ts` of the website | ● |
| A word given when building (`HYDRA_URL`, `HYDRA_SHARE_IN`, `HYDRA_TEST`, `HYDRA_VERSION`) | `android/app/build.gradle.kts`, `.github/workflows/test-version.yml`, `docs/TEST-VERSION.md` | |
| A language | `languages.dart`, its `.arb`, `appLanguages` of the guards, `DESIGN.md` §5 | ● |

## 3. The chain of one fact
```
photo on site → entry (article, quantity) → office accepts → quantity of the article
   → subcontractor's attachment and client's bill → money expected → money paid
```
| Entry | Feeds in HYDRA, after acceptance |
|---|---|
| Travail | Quantity done on the article, sheet of the day, attachment, bill, cost against work |
| Travail with its place | « Avancement »: seen, about. It never pays: only the quantity accepted does |
| Livraison (« C'est arrivé ») | Opens the right order at the office with its photo; stock, comparison with the invoice. Only the office receives |
| Matériel: « Il me faut » | « Besoins »: who decides, who gives or orders; its line comes back in « Mes envois » |
| Matériel: « J'ai pris » | The same page, « Écrire la sortie »: the stock moves only when the storekeeper writes it |
| Problème | « Signalement », who must act, delay; with its place, on the line or the piece of the map |
| Papier: ticket | Cash box, « Mon argent », cost of the site |
| Papier: invoice, delivery note | The office's list to record. Never a payment by itself |
| Dire, a voice shared, « Répondre » | « À écouter » at the office. A person listens and makes a request, a problem, or an answer. Alone it changes nothing |
| Équipe du jour | Sheet of the day: hours and cost by article. Said again, it replaces the people of that day only; a machine said replaces that machine only, and one not said stays; step 5: days and money of each worker |
| Demander de l'argent | « Demandes d'argent » at the office. The answer is an ordinary transfer, received in « Ma caisse »; asking moves nothing |

So a mistake in an article on the phone changes a bill. That is why the office accepts, and why the phone proposes the last article but always shows it.
