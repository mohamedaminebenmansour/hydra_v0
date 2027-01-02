# Saving and sending

> What the server answers: `hydraManagmnet/docs/modules/terrain-mobile.md`. Rules: `RULES.md` A1 to A9.

## 1. Save
« Envoyer » does this on the phone, in this order:
1. Files are already in the app's own folder, small and with their SHA-256 (done while the person fills the rest).
2. One transaction: the entry and its files. Their own line says « waits to be sent »: there is no second list to keep in step.
3. The screen says « Enregistré » and closes. The sender is called after the 5 seconds of « Annuler »; a position that arrives in that time still joins the entry.

Android can close the app at any moment. A draft is therefore written at each photo, and offered again: « Continuer la saisie de 10:42 ? ».

## 2. Life of an entry
```
DRAFT → SAVED → SENT → ACCEPTED
                   ↘ REFUSED (reason) → a new entry, correctsId
        SAVED → STOPPED (the server cannot take it, reason shown)
```
Words for the person: « Sur le téléphone », « Au bureau », « Accepté », « Refusé », « À revoir ».
Each file has its own state: `WAITING → RECEIVED`, or `STUCK` (« À revoir »). Nothing says « sending »: an app closed in the middle sends again, and the server knows the id.
An answer can change at the office until it is used: accepted and refused can become each other. A problem shows the words of its ticket.

## 3. When it sends
| Moment | Note |
|---|---|
| Right after saving, if there is network | The normal case |
| When the app opens, or the network returns while it is open | |
| A background job of Android, once, « when there is network » | Kept by the system after the app closes |
| The button « Envoyer » of the sync bar | For the person who wants to be sure |

| A look of Android about every half hour (`news`) | Only for who said yes to « Être prévenu quand le bureau répond ? », only while an entry of the last three days waits for the office, only at the hours of the company (T184) |

No other timer. After a failure: 30 s, 1 min, 2 min, up to 30 min, then the next moment above.
**Do not promise background sending.** Several brands sold in Tunisia (Samsung, Xiaomi, Oppo) stop background work. Two safeguards: the number waiting is always visible,
and at the hour chosen by the company, a notification on the phone says « 4 saisies ne sont pas parties. Ouvrez HYDRA. ».

## 4. Order
1. All waiting **entries**, in one request of up to 50. The answer is **per entry**: `created`, `duplicate`, `rejected` with the reason. One bad entry never stops the others.
2. **What changed**: my sites, articles, settings; my entries and their answers. The phone gives the mark (`ETag`) of its last copy, the server answers « nothing new » in one line. It is light, so it comes before the photos: on a weak network a refusal must not wait for them.
   **Places** (`GET /api/mobile/places`, T259): lines with where each step goes on, holes, pieces, difficult places, open problems, « déjà vu », and what was left on the map. Text only, no amount. A server that does not know this address stops nothing: the question about the place is not shown. The **voices of the map** for this person come at once. A voice played without internet is said to the server at the next contact (`POST /api/mobile/places/heard`).
3. **Voices**, then **photos**, one by one, over the same connection. Later, videos in pieces.

**The server falls on one request (500)**: only that one waits. A group of entries is then sent one by one. A photo that failed takes its turn after the others; it counts as one of the five tries only when another photo passed, because then the fault is in it. Three failures in a row: it is the server, the phone stops until the next moment of §3.

The office sees an entry at once, with « 2 photos en route ». A setting of the company can keep photos for Wi-Fi; entries always go at once.
Text is sent even when a photo cannot be: a photo that fails five times shows « À revoir » and does not hold the line.

## 5. Who is right
| Data | Who is right | What happens in a conflict |
|---|---|---|
| Facts recorded on the phone | The phone, once | None: a fact is only added |
| Statuses, amounts, articles, rights | The server | The local copy is replaced |
| Drafts | The phone | Never sent |
| Decisions in Gestion mode | The server, online | « Déjà décidé par … » |

Two people send the same delivery? Both are kept, and the server tells the office that they look alike.

## 6. Time and position
- `capturedAt` comes from the phone. The phone also says its hour when it sends (`sentAt`): the server measures the gap, and marks « heure à vérifier » above 10 minutes.
- Position: latitude, longitude, accuracy in metres, moment, and Android's « false position » sign.

- Place (`EntryPlace`, only if the person chose one): a line with its step and its metres, or a piece with its step. The phone sends where the work began and where it ended; the server says what that means. Two entries said without internet follow each other: the second begins where the first ended.
- **« Il me faut », « J'ai pris »** (T371): ordinary entries (`NEED`). The name seen on the phone goes with the id, so a material taken off the list meanwhile is not lost.
- **« Fin de journée »** (T374): `GET /api/mobile/evening` is read when the page opens, after the phone sent what it can (8 seconds at most). No answer, or a server of before: the page shows what this phone recorded and says so. Nobody said the people: « Pas dit », never 0. Closing is an ordinary entry (`DAY`, with the day of the phone's clock); received, it is finished. Closed twice is once.
- **« C'est arrivé »** (T372): the orders awaited by the site come with the start, so they are proposed without network. One order: proposed; several: asked; none or a wrong one never stops the sending. An order received meanwhile at the office is said by the server, not by the phone.
- **« Jusqu'ici »** (T370, `place_here.dart`): the position finds the place on a line already drawn, within 15 m plus its own accuracy, never worse than 30 m, and takes the nearest point or mark of 10 m. The step is the one this phone said last on this line; the work begins where it stopped. The place is shown, and the button says what it sends. Two lines closer than 10 m (or than the accuracy): the phone asks. No position, or the work already passed here: it is asked like before. The phone never adds positions to make a length, and what it finds is only seen: who pays measures.
- **Earth, rock, sand** (`place.grounds`, T369): only when the server asks for this step (`asksGround`). The phone cuts the stretch of the day in five pieces at most (`ground.dart`); the person touches those in rock. Sand lies under the whole pipe, or only where the rock was. Not said = nothing is sent, and the office asks. The phone never calculates a volume.
- « À jour de 07:40 » is written wherever places are shown, in orange after three days.

## 7. Sign-in and shared phones
- **Signing in** is with the code shown by the office: the camera reads its image, or the person types it: 8 digits for the company, 10 for a subcontractor. There is one box: the code of a subcontractor always begins with 9 and no other does, so the app knows at the first digit, and the last digit sends. One use, 10 minutes (15 for a subcontractor). The scanner keeps no picture. E-mail and password stay possible, and the second step is still asked when the person has it.
- First sign-in needs internet. Then the phone is registered and stays signed in: 30 days after the last contact by default, a company setting. The office can revoke it.
- « Mon argent » asks for the lock of the phone (finger, face or code) and closes when the app leaves the screen. A phone without a lock opens it directly. Gestion will ask for the same.
- The figures are those of `GET /api/mobile/money`, kept for the hours without internet, with the hour they come from. A server that does not know this address stops nothing else. Since T451 the first amount is what must be in the drawer (`inDrawer`); a server from before gives the balance (`left`), as it did.
- After the end or a revocation, entries **stay on the phone**, readable, and leave after a new sign-in by the same person.
- Changing person never deletes or sends the entries of the first. Each entry has its owner.

## 8. Space
**The voice of a refusal** comes with the synchronisation, for the refusals of the last 7 days, and stays 7 days: a refusal is often read where there is no internet. Older, it is asked again on touch. A voice that is missing stops nothing.

Photos stay 7 days after they are received, then a small picture remains. Entries stay 90 days. What is not sent is never deleted. **Phone full**: a photo or an entry that cannot be written says « Le téléphone est plein », and the page stays with what was entered. A warning before, below 500 MB free, is left to do.

**A photo that cannot be read** (cut file, camera that failed) is not kept and never leaves: the camera says it at once and stays open (T396). `isWholePhoto` opens each photo small, before it joins the entry.

**The voices left on the map** come before they are played, and stay 7 days on the phone.

**The voices of the office about a message** (a question, an answer) come the same way.

**A sound shared by another app** (only with `HYDRA_SHARE_IN`, off by default; a sound already waiting is always shown, T197) is copied into the app at once, because WhatsApp takes its permission back. It waits as a draft (« Un message partagé attend ») until the person says who spoke. The phone sends its SHA-256 with the entry, before the file: the office then says « La voix est encore sur le téléphone de … », and the same voice from two phones is one message.

**News of the office** (T184, `hydraManagmnet/docs/modules/platform/prevenu.md`). `newsOf` compares each line of the server with what the phone knew: a new question, a refusal, an answer. The phone then shows one notification, without name, amount or site; several = the most urgent. At night it waits for the opening. Nothing when the app is in front of the person, nor for a line this phone never had. A touch opens « Mes envois ».

## 9. « État du téléphone » (T408)
The rule is TP12 of `hydraManagmnet/docs/modules/user/connexion-telephone.md`. `PhoneStateTeller` says: version, model, system, free space, rights given, how many entries and files wait and since when, how many were refused in 7 days, the last five different failures in closed words. **Never a photo, a text, a position or an amount**, and never the message of an error: it could hold a name.
- By the person: one button in « Moi ». No network, or a server of before: the card says it.
- Alone, at the end of a sending: when something waits for more than one day, or was refused. Every 12 hours at most, and once more when all is right again. It never stops the sending.
- Android is asked by `PhoneFacts.kt`, without any question to the person. The background job cannot ask it: it says what the app read last.

## 10. Old versions
The app ignores fields it does not know, and a state it does not know is shown « Au bureau ». The server keeps reading what older apps send.
« Too old » (the app sends what waits, then asks for the update) is left to do, before the first phone outside our hands.

## 11. « Gestion »: read here, decided there (T382)
- `GET /api/mobile/manage` is asked when the page opens and when it is pulled down, never in the background: it is the page of who is looking at it. The last copy is kept with its hour.
- A decision is **not** an entry: no outbox, no second try. Without internet the page says « rien n'est décidé » and reads again when it can, because the answer may have been lost after the server decided.
- The `seal` goes back as it came. 409 `MANAGE_CHANGED` or `MANAGE_DECIDED`: the sentence, then the new list.
- Photos and papers come when they are on the screen and are never written on the phone.
- « Pas utile » on a warning (T385) leaves at once too, and is never kept: without internet the phone says so.

## 12. The phone of a subcontractor (T381)
- The code of the office says who it is for: `HYDRA-ST-…` or ten digits open `/api/sub/`, the others `/api/mobile/`. `SignedIn.his` keeps it in the safe.
- He has his pages, `/his`. The router sends him there from everywhere, and sends everybody else away from them. The phone asks `GET /api/sub/start`, then `GET /api/sub/work` (T383: his work and his money, behind the lock; the phone adds nothing up), `GET /api/sub/entries` (T384: what became of what he sent), and nothing of the company.
- He sends his team, his machines and his problems with the same box and the same five seconds as everybody, to `POST /api/sub/entries` (`SyncEngine(his: true)`). The words are lists of the server: no name of a person, and no way to type one. A server of before gives no list, so no button is shown.
- Our foreman reads them in `sites[].proposals` of his start page and answers with an entry of kind `PROPOSAL`. The card goes when he answers; « Annuler » or a refusal of the server brings it back.
- 401: his access is closed. The page shows the message and hides what was kept. Without an answer, the last copy stays, and the page says so.
