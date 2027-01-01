# Plan of the phone app

> 24/12/2026. **Steps 0 to 4 approved by the owner the same day**, who lifted the freeze of decision D123. Steps 5 to 9 are a proposal and wait for the numbers of the gate (§5).
> Screens: `screens/plan-screens.png` (drawings, invented data). Reasons and sources: `RESEARCH.md`.

## 1. The goal
A site manager says what happened in **less time than a WhatsApp voice note**, with no internet, and gets an answer the next day.
The office receives it in HYDRA, on the right site and the right article, with photo, time, position and author.

The three tests of every idea:
1. What does the person who types it **get back**?
2. Is it 5 touches or less, with no keyboard needed?
3. Does it work in airplane mode?

An idea that fails one of them is changed or waits.

## 2. Two faces, chosen by the role
| | **Chantier** (site) | **Gestion** (management) |
|---|---|---|
| Who | Site manager, team leader, storekeeper; later the subcontractor | Owner, project manager, conducteur; later the subcontractor for his money |
| Does | Records facts | Sees and decides |
| Internet | Never needed | Needed to decide; reading shows the last copy, with its hour |
| Home | Five buttons | List « À décider », photos, four figures |

The role opens the right face. A person who has both gets one more tab, « Gestion », never a question at start.
A decision is **never** queued without internet: somebody else may have decided meanwhile.

## 3. Every idea of the owner
| Idea | When | How, and what it needs first |
|---|---|---|
| As few touches as possible | Now | Budget per action in `DESIGN.md` §2, counted by a test |
| Works without internet | Now | The phone is the first place where data is written (`SYNC.md`) |
| Sends by itself | Now | After each save, when the network returns, when the app opens. Some phone brands stop background work, so the app always shows what is not sent yet |
| Good photo for the owner | Now | 1,920 px instead of 640; first the whole view, then the detail |
| Position and time on each photo | Now | One reading per entry, while the person frames the photo. Never blocks |
| No photo from the gallery | Now | Camera inside the app only (a **sound** may be shared since « Dire »). It stops easy cheating, not all cheating: a second person still accepts |
| Photo of invoices and papers | Now | Button « Papier »: ticket, invoice, delivery note, other. The office reads it |
| Voice | Now | Attached to any entry, 60 seconds by default, a company setting |
| Architecture and documents for any AI | Now | This folder. Step 0 makes GitHub refuse what breaks the rules |
| Protect battery | Now | Budget and measurement in `PERFORMANCE.md` |
| See my money | Now, for who holds a cash box | HYDRA already has the figures (« Ma caisse », « Mes tickets ») |
| Ask for money | Now, small | « Demander de l'argent » makes a request that follows a circuit of HYDRA. Needs a small server part |
| Present workers with a checkbox | Two moments | Now: number of people by trade, « comme hier ». Step 5: by name. HYDRA has no list of workers today; it must be built first |
| Follow the payment of workers | Step 5 | Days × rate − advances = left to pay, calculated by the server. Needs the list of workers, who may see the rates, and the lawyer's answer on personal data |
| Management mode | Step 6 | Needs the site mode first: without entries there is nothing to decide |
| Video with a limited time | Step 6 | 30 seconds, 720p, both settings of the company. A video weighs about 10 photos, so it needs sending in pieces |
| Subcontractor sees his money | Step 7 | A separate kind of account that sees only his contract. Needs the owner's answers H-13 and H-14 (`hydraManagmnet` document 52) |
| Map of the work | Step 8 | Positions are kept from the first day, so the map will show old photos too. First my points, then the pipe line after the sections exist in the office (T90) |
| iPhone | Step 9 | About one phone in seven in Tunisia. Same code, but a paid Apple account and its own tests |
| Position followed all day | **Not** | People refuse it, it empties the battery, and the law is strict |
| Reading voice or invoices by a machine | **Not** | Decision D160 |
| Paying from the phone | **Not** | Payment stays in the office |
| Pay a worker only if the photo arrived | **Not** | In India this left honest workers unpaid while cheating continued (`RESEARCH.md` §2). A missing sending is corrected by a person, with a reason |

## 4. Steps
Each step is one or more small pull requests. « Server » means `hydraManagmnet`.

| Step | Content | Finished when |
|---|---|---|
| **0 Guards** (done) | GitHub checks: analyse, tests, file size, forbidden imports, `tools/also.dart` that answers `LINKS.md`. No change for the user | A file too long or a forbidden link is refused |
| **1 Server door** (done, `hydraManagmnet`) | Phone sign-in that can be revoked, « my sites and articles », receive entries, receive photos, changes since last time, shared JSON examples | The same entry sent ten times is one entry; another company sees nothing |
| **2 Base of the app** (done) | Local database, sign-in, outbox, camera, voice, position, shared buttons. The old connection is removed | 40 entries and 60 photos in airplane mode all arrive, once |
| **3 Four actions** (done, not yet on a real phone) | Travail, Livraison, Problème, Papier, and « Mes envois » with accepted, refused, corrected | Each action within its touch budget |
| **4 Team and my money** (done, not yet on a real phone) | « Équipe du jour » by trade, with the people and the machines of a subcontractor (T354, T355 of HYDRA), « Mon argent », « Demander de l'argent » | The figures equal those of HYDRA |
| **4 b Dire** (done, not yet on a real phone; road step 22 of `hydraManagmnet`, T183, D298) | A voice for the office, a voice of WhatsApp shared into the app (switched off since T197, D304), a question answered by voice | 20 messages in airplane mode all arrive, once |
| **4 c Prévenu** (done, not yet on a real phone; road step 23 of `hydraManagmnet`, T184, D299) | « Être prévenu quand le bureau répond ? », asked once on « Mes envois », switch in « Moi » | No server of its own: the phone looks and tells |
| **4 d Endroits** (done, not yet on a real phone; T259, T276, T277 of `hydraManagmnet`) | « Jusqu'où ? », steps of a reservoir, a problem at its place, the voice of the owner left on the map, all without network | Two entries without network follow each other; the voice plays in airplane mode |
| **4 e Version d'essai** (done, not yet on a real phone; road step 9 of `hydraManagmnet`, T368) | GitHub builds a file to install, for a server with invented data: `TEST-VERSION.md` | The owner installs it alone and tries twelve things |
| **4 f Mode chantier** (done, not yet on a real phone; road steps 10 to 16 of `hydraManagmnet`, T369 to T375) | Earth, rock, sand; « Jusqu'ici : 40 m, envoyer »; « Matériel » in the place of « Livraison »; several photos in a row; « Fin de journée »; the first minute. Needs the server of the same steps; with a server of before the app stays as it was | Each step within its touches (`DESIGN.md` §2); without network nothing is lost nor sent twice |
| **4 g État du téléphone** (done, not yet on a real phone; T408 of `hydraManagmnet`) | One button in « Moi », and alone when something does not leave: `SYNC.md` §9 | The office sees a phone whose entries do not leave, without calling |
| **Gate** | One site, three phones, two weeks. See §5 | The numbers of §5 |
| **5 Workers by name** | List of workers, checkbox, half day, advances, left to pay | One pay period equals the paper |
| **6 Gestion** (done, not yet on a real phone; T382 of `hydraManagmnet`) | Last tab, for who checks: four figures, « À décider », photos of the day. With internet only | A decision in 2 touches |
| **6 b Video** | Video of 30 s, sent in pieces | |
| **7 Subcontractor** (T381 to T384 of `hydraManagmnet`) | His own door (`HYDRA-ST-…`, or ten digits) and his own page; then his work, his attachments, his money | He sees nothing of anybody else |
| **8 Map** | My points, then a free offline map, then the line | Works in airplane mode |
| **9 iPhone** | | |

Steps 0 to 4 need no real data. The gate needs the real server and the protection of the data (owner tasks O6, O9, O11, O12 of `TASKS.md`).

## 5. The gate: numbers, not opinions
Measured by the server, per site and per person, shown to the owner. No ranking of people.

| Measure | Continue when | Otherwise |
|---|---|---|
| Working days with at least one entry | 8 of 10 | Ask why, on site, before adding anything |
| Entries sent without help after the first day | 9 of 10 | Simplify the screen |
| Entries answered by the office within one working day | 9 of 10 | The problem is the office, not the app |
| Entries lost or doubled | 0 | Stop and correct |
| Battery used by the app in a working day | 5 % or less on the test phone | Correct before more phones |

The limits are proposals of the plan, not figures taken from a study.

## 6. What this plan replaces in older documents
| Subject | Older text | Now |
|---|---|---|
| Local database | Keep Isar for now (`37` §7) | **Drift (SQLite)**, at step 2. No real data exists yet, so changing costs least now |
| Order of sending | Media first (`terrain-mobile` TER-03); data first (`38` MED-07) | **Entry first**, then its photos. The office sees « 2 photos en route » |
| Sending in pieces | For every file (`MOBILE-APP` SYN-04) | Only for video, step 6. A photo of 500 KB is simply sent again |
| Addresses of the server | `/api/sync/…` (`37` §6) | `/api/mobile/…` (`terrain-mobile` §10) |
| Client generated from the contract | Yes (`MOBILE-APP` §7) | No: small handwritten client, and the **same JSON examples tested on both sides** |
| Home | Bottom bar with ⊕ (`MOBILE-APP` §6), 6 buttons (`38`) | Five buttons, « Dire » first and largest, one line for the day, three tabs |
| Photo | 640 px (`DESIGN-RULES` §2) | 1,920 px, quality 80 |
| Voice | 15 s in the code, 60 s, 3 min | 60 s by default, a setting |
| Decide on the phone | « Web decides » (`37`), « yes » (`MOBILE-APP`) | Both: not in the first version; step 6, with internet only |
| White screens | No big white surface (MOB-10) | Light background and near-black text by default, dark by choice. No study read settles it, so test outside at noon |

## 7. Questions for the owner
| # | Question | If no answer |
|---|---|---|
| P-01 | Lift D123 and start steps 0 to 4? | **Yes, 24/12/2026** |
| P-02 | Which three people and which Android phones for the test? | An Android 11 phone with 3 GB of memory is the reference |
| P-03 | May the site manager see the daily rate of workers? | No: days only. A company setting |
| P-04 | Are the words of the buttons those said on site? | French, Arabic and English since 24/12/2026, one at a time (owner). The Arabic words wait for the owner's reading |
| P-06 | Who records the voice of the button « listen »? | The button is not there |
| P-05 | How will the app be installed? | Google Play internal test: up to 100 people, updates by themselves, one payment of 25 USD. Free choice: Google's limited account, 50 phones at most, updates by hand |
