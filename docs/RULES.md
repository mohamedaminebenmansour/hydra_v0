# Rules

Give the rule number in reviews. « Check » says what protects it: **T** a test, **G** GitHub (`tools/guards.dart`), **R** the reviewer.

## Data
| # | Rule | Check |
|---|---|---|
| A1 | The identity of an entry, photo or voice is a UUID made on the phone at capture. Never a counter, never the model of the phone | T |
| A2 | An entry sent is never changed. A correction is a new entry with `correctsId` | T |
| A3 | Saving never needs the network and never fails because of it | T |
| A4 | Entry, files and « to be sent » are written in one transaction | T |
| A5 | The server decides statuses, amounts, rights and totals. The phone shows them with their hour | R |
| A6 | A file leaves the phone only after the server confirmed the same SHA-256 | T |
| A7 | A database change has a migration and a test from the version before. No « delete and start again » | T |
| A8 | The phone receives only the person's sites | T, server |
| A9 | What differs between companies (video seconds, voice seconds, who sees rates) comes from the settings of the server, with a default in the app | R |

## Capture
| # | Rule | Check |
|---|---|---|
| C1 | A photo comes from our camera only: no gallery, no file. One thing may be shared from another app, and only when the switch `HYDRA_SHARE_IN` is on (off by default, T197): a **sound**, which becomes a message and never a fact (`Dire`, D298). It says who spoke, and its day is read in its name. Any other file goes through the web | G, T |
| C2 | Position: one reading, started when the camera or microphone opens, 10 s at most, then stopped. Several photos of one entry share it | T |
| C3 | No position, old position, false position, wrong clock: **accept and mark**, never block | T |
| C4 | Never ask for the « position in the background » permission | G |
| C5 | Ask a permission when it is needed, with one sentence why. Refused: the app continues without it | T |
| C6 | Say on the screen what is sent and who sees it | R |

## Code
| # | Rule | Check |
|---|---|---|
| K1 | Imports follow the table of `ARCHITECTURE.md` §3 | G |
| K2 | Size limits of `ARCHITECTURE.md` §6 | G |
| K3 | No plugin outside its adapter in `core/` | G |
| K4 | No text for the user in the code: `l10n`, French, Arabic and English keys together | G |
| K5 | No colour or size number in a feature: `core/ui` | G |
| K6 | State objects are immutable | R |
| K7 | An error is shown in words the person can act on, or written in the log. Never swallowed | R |
| K8 | A comment says **why**. The code says what | R |
| K9 | A correction comes with a test that failed before it | R |
| K10 | No secret, key or server address in the code: given when building | G |

## User
| # | Rule | Check |
|---|---|---|
| U1 | Within the touch budget of `DESIGN.md` §2 | T |
| U2 | Every entry has a visible state, from the phone to the answer | T |
| U3 | A refusal shows the reason and one button « Corriger » that keeps everything already entered | T |
| U4 | Leaving a screen keeps the draft | T |
| U5 | Icon **and** word. Status by icon, word and colour | R |
| U6 | Each person sees only their own money | server |
| U7 | A page works from right to left: `start` and `end`, never left and right; words of the company with `words.own` | T, R |
