# AGENTS.md: start here, every AI and every developer

HYDRA Terrain is the phone app of HYDRA, for the people on site. Flutter, Android first.
HYDRA itself (server, database, office screens) is the repository `hydraManagmnet`. **There is one server, one set of accounts and one set of rights: HYDRA's.**

Status on 24/12/2026: the documents describe the **target**. The code in `lib/` is the old prototype, not yet this architecture. Work follows `docs/PLAN.md`.
Nothing in the plan is approved until the owner says so there.

## Read, in this order, and only what the task needs
| Your task | Read |
|---|---|
| Any task | This page, then the step in `docs/PLAN.md` |
| Any code | `docs/ARCHITECTURE.md` and `docs/RULES.md` |
| Change something that exists | `docs/LINKS.md` **first**: what else must change with it |
| Add a button or an action | `docs/ADD-AN-ACTION.md` |
| Saving, sending, photos, login | `docs/SYNC.md` |
| A screen | `docs/DESIGN.md` |
| Camera, GPS, lists, background work | `docs/PERFORMANCE.md` |
| Why a choice was made | `docs/RESEARCH.md` |

## How to work
1. One task, one branch, one pull request. Never push to `main`, never merge: the owner merges.
2. Before code, show the plan: files, links touched (`docs/LINKS.md`), tests, number of touches for the user.
3. A server change is a separate pull request in `hydraManagmnet`, merged **first**. The app must keep working with the server of before and after.
4. Before the commit: `dart format .`, `flutter analyze`, `flutter test`. Paste failures only.
5. Update the document that your change makes false, in the same pull request. A new link you discover goes into `docs/LINKS.md`, with a test when a test can protect it.
6. When you stop, write in the pull request what is done, what is left, and what you did not test on a real phone.

## Never
- Real names, amounts, phone numbers, company names, keys or passwords in the repository.
- An external AI service, or a model that reads voice or pictures (HYDRA decision D160). A photo is proof; a person reads it.
- A money calculation or a decision made by the phone. The phone records facts; the server calculates.
- Position in the background, or following a person.
- A photo chosen from the gallery.
- Edit an entry already sent. A correction is a new entry that names the first.

## Which text wins
The owner's words, then this folder for everything **inside the app**, then `hydraManagmnet/docs/modules/terrain-mobile.md` for what the **server** answers.
Older mobile documents (`hydraManagmnet/docs/plan-metier/37`, `38`, `docs/product/MOBILE-APP.md`) explain the ideas; where they differ, the table of `docs/PLAN.md` §6 says what replaced them.
