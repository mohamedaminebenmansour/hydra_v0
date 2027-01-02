# Design

> French, Arabic or English, one at a time: the switch is at the top of the home page and of the sign-in (§5). Colours and meanings come from HYDRA (`hydraManagmnet/frontend/src/styles/_tokens.scss`), so office and site look the same.
> Drawings: `screens/plan-screens.png`.

## 1. Eight rules
1. **The camera is the form.** A button opens the camera, not a page of fields.
2. **HYDRA proposes, the person corrects.** Site, article, team, unit and supplier are the last used.
3. **One question per screen, one big button**, always at the bottom.
4. **Nothing is compulsory** except the photo or the amount that gives the entry its sense. What is missing is asked by the office later.
5. **No « are you sure? »**. « Annuler » stays 5 seconds after sending.
6. **Always an answer**: on the phone, at the office, accepted, refused because.
7. **No dead end.** No internet, no position, permission refused: the action still ends.
8. **Five buttons at most on the home page.** A sixth must replace one, or live inside one. « Équipe », said once a day, is a line under the five (`EntryAction.daily`); « Dire » took its place. **« Dire » is the first and the largest** (`EntryAction.main`, T197): who does not know which button to take speaks. **« Matériel » took the place of « Livraison »** (T371): it opens three pictures, « Il me faut », « C'est arrivé », « J'ai pris ». A server that does not read requests does not give `things`: then « Livraison » stays.
   **Nothing is typed in the usual case** (T390): number of the paper, supplier and note are together at the end of the page, on one closed line, « Écrire (facultatif) » (`WriteField`, `EntryAction.writes`). What was written before opens it. Never a word field elsewhere on a page of the site.
9. **Understood without reading.** Every choice is a picture with its word, all seen together. A list to read is the last solution (articles, trades). Why: `RESEARCH.md`.

## 2. Touch budget
From the home page to « Enregistré ». Typing one number counts as one.

| Action | Usual case | Touches |
|---|---|---|
| **Travail** | Travail, photo, Envoyer | 3; with quantity 4 |
| **Travail**, same line and step as yesterday, position found (T370) | Travail, photo, « Jusqu'ici : 40 m, envoyer » | 3; near two lines 4 |
| **Travail**, three photos and a voice (T373) | Travail, « Encore une » twice, photo, Parler, Envoyer | 6 |
| **Travail** with « Jusqu'où ? » | Travail, photo, « Comme la dernière fois », the point, Envoyer | 5; another line or step 7 |
| **Travail** in a trench: earth or rock | « Terre » or « Rocher » | 1 more; « Les deux » 1 more, plus one for each piece in rock; sand 1 |
| **Travail**, the chantier has several big works (T393) | « Conduite », « Réservoir », « Station » or « Autre ouvrage » first, then its step | pipe 6, reservoir 6; the one of the last time is proposed |
| **Travail** that the office has not drawn (T395) | Travail, photo, « Station », the step, Envoyer | 5; « Comme la dernière fois » 4 |
| **Travail**, « Le rocher commence ici » (T398) | Travail, photo, « Le rocher commence ici », Envoyer | 4 |
| **Travail**, « Pose » over a rock not measured (T400) | one picture says why; « Envoyer » works without it | 1 more |
| « Le rocher finit ici », the same day or another | the bar of « Accueil », photo, Envoyer | 3 |
| **A photo taken again** (T396) | the photo, « Reprendre », photo | 3 more; the first photo stays until the new one is taken |
| **Travail** on a piece of a reservoir | Travail, photo, place, piece, step, Envoyer | 6 |
| **Problème** at its place | Problème, photo, place, the line or the piece, Envoyer | 5 |
| **A voice left on the map** | Voir, Écouter | 2 |
| **Matériel**, « Il me faut » (T371) | Matériel, Il me faut, the picture, Envoyer | 4, and the number typed; a voice instead of a picture 5 |
| **Matériel**, « C'est arrivé » (T372) | Matériel, C'est arrivé, photo of the paper, « Tout est là », Envoyer | 5 when one order is awaited; several orders 6; without a photo the same number. « Il manque » or « Abîmé »: « Parler » and « Photo » are large and brought up at once, never asked; with a voice 6 (T391) |
| **Matériel**, « J'ai pris » | Matériel, J'ai pris, the picture, Envoyer | 4, and the number typed |
| **Livraison** (a server of before) | Livraison, photo, Envoyer | 3; with « il manque » 5 |
| **Problème** | Problème, photo, Envoyer | 3; with voice 5 |
| **Papier** | Papier, photo, amount, Envoyer | 4; invoice instead of ticket 5 |
| **Dire** | Dire, speak, Envoyer | 3; with « Danger » 4 |
| **A voice of WhatsApp** (switch off by default, `ARCHITECTURE.md`) | Partager, HYDRA (outside the app), then: who spoke, the name, Envoyer | 3 |
| **Répondre** to a question | Répondre, speak, Envoyer | 3 |
| **Équipe du jour** | Équipe, « Comme la dernière fois », Envoyer | 3, plus one for each change; people of a subcontractor who were not there: 2; a machine: 1 |
| **Fin de journée** (T374) | Fin de journée, « C'est ça » | 2 when nothing is missing; each thing missing is one touch away, and never holds the closing |
| **First minute** (T375), nothing sent yet | « Prendre la photo », photo, Envoyer | 3 |
| **Mon argent** | Mon argent | 1, then the lock of the phone |
| **Demander de l'argent** | Mon argent, Demander, amount, Envoyer | 4 |
| **Corriger** | Corriger, the change, Envoyer | 3 |
| **Décider** (step 6) | Card, Accepter | 2 |

After sending, the app returns to the home page: ready for the next one.

### The first minute (T375)
No tour, no film. Above the buttons, while the person has sent nothing: one sentence (« Prenez une photo du travail : le bureau la voit dans la minute »), one button, the camera. When the office has that first entry **with its photos**, the page says so. With the second one it is gone for ever. Without network it never says that the office has it. A new role follows the same three things: one sentence, one button, one real result.

## 3. Sizes and reading outside
| | Rule |
|---|---|
| Touch | 64 dp or more, 12 dp between two; main button 72 dp |
| Text | 18 sp, numbers 32 sp. The phone's own larger text must work |
| Contrast | Near-black on light. **No pale grey text, no pastel button**: in strong light pale colours are the first to become the same |
| Theme | Light only for now: pale text on dark is lost in the sun |
| Thumb | Actions in the lower half |
| Movement | 200 ms or less, only to show where something went |
| Answer to a touch | Less than 100 ms, with a short vibration |

## 4. Words
Short, those of the site, the same as in the office: Chantier, Article, Quantité, Livraison, Ticket, Caisse.
Say what happens, not the technique: « 3 en attente · envoi dès le réseau », never « erreur de synchronisation ».
Left to do: a button « listen » that plays the words of the page, recorded by a person (D160: no voice made by a machine). Hidden until the recordings exist.

## 5. Three languages, two directions
- **Never write « left » or « right »**: `start` and `end`, `EdgeInsetsDirectional`, `AlignmentDirectional`. The page turns over by itself in Arabic.
- **Does not turn over**: number keys, numbers, e-mail, password. **Turns over**: the road of an entry, arrows, the paper plane (`Pic.followsReading`).
- **Trades and articles**: the server gives the picture, and the trade in Arabic and English; the phone gives the kind of work in its language, with the exact French name under it (`looks.dart`). The French name is what is sent.
- **A refusal** is a picture, words in the language of the person, and the voice of the office when there is one (`RefusalCard`).
- **Words of the company** (site, article, supplier, trade, note) are shown with `words.own(…)`: without it « 1.1 — Tuyau » reads « Tuyau — 1.1 » on an Arabic page.
- **Two touches to decide** (« Gestion »): the button, then « Oui » or a reason. What cannot be decided here is said on the card, never a grey button.
- **Numbers** with `words.number(…)` and `words.money(…)`; on an account or a decision, where the phone is read beside a paper of the office, `words.exactMoney(…)` (825,500, a whole sum stays short): digits 0 to 9 everywhere, comma by language.
- The office writes its states in French: shown as they are in French, by our own words in the two others.
- A word that is longer in one language goes to the next line; never a fixed width for a text.

## 6. Shared pieces, `core/ui`
| Piece | For |
|---|---|
| `Picture`, `PicTitle` | Our drawings, `assets/pictures`, the same files as the website |
| `BigTile` | A button of the home page. On a low screen its picture goes beside the word |
| `MainButton` | The one big button. Green when the fact leaves the phone |
| `PicChoice`, `PicTile`, `SquareGrid` | One answer among a few, each a picture |
| `PhotoSquares` | Photos, « + Photo », « Parler ». A photo pressed opens large |
| `seePhoto` | One photo on the whole screen, its proof, « Reprendre » (only before it is sent), « Fermer » (T396) |
| `NumberPad` (in a form: `NumberField`) | A number with our own large keys |
| `NumberKeys` | The same keys alone: the code of the office |
| `StepCard` | One more, one less |
| `SwitchCard` | A yes that is a warning (red); with `warns: false`, a simple choice |
| `PickCard` with `pickOne` | Last used, then « changer ». A picture on each line when the server gives one |
| `StepsTrack` | Phone, office, answer |
| `StatusChip`, `NoticeBar`, `EmptyState` | State, message, nothing to show |
| `LanguageButton`, `LanguageChoice` | The switch |
| `WordsCard`, `ChoiceRow` | Words to type; a choice without picture |

**A new picture**: 96 × 96, two colours (`#12222D`, `#5B9CC4`), cut-out parts `#F6F8F9`, no letters. An act shows a person or a movement, not a tool alone. File in `assets/pictures`, name in `Pic`.
 Colours and sizes: `tokens.dart`.
A screen is made of these. A new piece is proposed in the pull request with its picture.

## 7. Before saying « finished »
- [ ] Touches counted, within the budget
- [ ] Airplane mode, no position, camera refused
- [ ] Large text, the three languages, small screen (360 × 640)
- [ ] Outside, with sun
- [ ] One person who never saw it does it without help
