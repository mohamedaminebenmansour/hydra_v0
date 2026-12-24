# Design

> Words of the app are French, with Arabic beside. Colours and meanings come from HYDRA (`hydraManagmnet/frontend/src/styles/_tokens.scss`), so office and site look the same.
> Drawings: `screens/plan-screens.png`.

## 1. Eight rules
1. **The camera is the form.** A button opens the camera, not a page of fields.
2. **HYDRA proposes, the person corrects.** Site, article, team, unit and supplier are the last used.
3. **One question per screen, one big button**, always at the bottom.
4. **Nothing is compulsory** except the photo or the amount that gives the entry its sense. What is missing is asked by the office later.
5. **No « are you sure? »**. « Annuler » stays 5 seconds after sending.
6. **Always an answer**: on the phone, at the office, accepted, refused because.
7. **No dead end.** No internet, no position, permission refused: the action still ends.
8. **Five buttons at most on the home page.** A sixth must replace one, or live inside one.

## 2. Touch budget
From the home page to « Enregistré ». Typing one number counts as one.

| Action | Usual case | Touches |
|---|---|---|
| **Travail** | Travail, photo, Envoyer | 3; with quantity 4 |
| **Livraison** | Livraison, photo, Envoyer | 3; with « il manque » 5 |
| **Problème** | Problème, photo, Envoyer | 3; with voice 5 |
| **Papier** | Papier, photo, amount, Envoyer | 4; invoice instead of ticket 5 |
| **Équipe du jour** | Équipe, « Comme la dernière fois », Envoyer | 3, plus one for each change |
| **Mon argent** | Mon argent | 1, then the lock of the phone |
| **Demander de l'argent** | Mon argent, Demander, amount, Envoyer | 4 |
| **Corriger** | Corriger, the change, Envoyer | 3 |
| **Décider** (step 6) | Card, Accepter | 2 |

After sending, the app returns to the home page: ready for the next one.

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
Left to do: long press on a button plays its name, recorded by a person, for who does not read easily.

## 5. Shared pieces, `core/ui`
`BigTile`, `MainButton`, `ChoiceRow`, `PhotoStrip`, `PickCard` (last used, then « changer ») with `pickOne`, `NumberCard`, `WordsCard`, `SwitchCard`, `StepCard` (one more, one less), `StatusChip`, `NoticeBar`, `EmptyState`. Colours and sizes: `tokens.dart`.
A screen is made of these. A new piece is proposed in the pull request with its picture.

## 6. Before saying « finished »
- [ ] Touches counted, within the budget
- [ ] Airplane mode, no position, camera refused
- [ ] Large text, Arabic, small screen (360 × 640)
- [ ] Outside, with sun
- [ ] One person who never saw it does it without help
