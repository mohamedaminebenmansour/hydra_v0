# Add an action

Example: « Essai » (a test noted on site). An action is a button that records a fact.

## Before
- [ ] What does the person get back? Who accepts at the office? What does it become there?
- [ ] Can it live inside an existing button? The home page holds five.
- [ ] Touch budget written in `DESIGN.md` §2.
- [ ] The owner said yes to the screen (a drawing is enough).

## Server first (`hydraManagmnet`, its own pull request)
1. Spec of the module, right, kind, what « Accepter » does, tests of rights and of the same entry sent twice.
2. One JSON example in the contract, read by a server test.
3. Merged and running before the app that uses it.

## App
1. Copy the JSON example into `contract/examples/`.
2. The kind in `core/entries/entry_draft.dart`, and its field if the draft has none for it.
3. `features/test/test_action.dart`: name, picture, colour, right, budget, kind. `camera: false` opens the form at once (Équipe); `squares: true` puts photos and voice under the questions; `bare: true` with `sendLabel` is a page to look at with one button (Fin de journée); `onHome: false` when it opens from another page (Demander de l'argent).
4. In the same file, its fields, from the pieces of `core/ui`. Each one calls `change` of the shared form. Saving is not your work.
5. Texts in French, Arabic and English. A picture in `assets/pictures` (`DESIGN.md` §6).
6. One line in `app/actions.dart`. Home, rights, route and touch test now know it.
7. Tests: touches (the usual case is automatic, add yours), contract.
8. A line in `LINKS.md` §3.

You should not have to touch `core/form`, `core/sync`, `core/db` or another feature. If you do, stop: say why in the plan, it is probably a missing piece of the base.

## Change an action
Read `LINKS.md`. Never change the meaning of a field: add one. Never reuse the name of an old field.

## Remove an action
Hide the button first. Keep the reader of its waiting entries for at least two releases: a phone may come back after weeks.
