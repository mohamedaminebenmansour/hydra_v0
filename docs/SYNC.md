# Saving and sending

> What the server answers: `hydraManagmnet/docs/modules/terrain-mobile.md`. Rules: `RULES.md` A1 to A9.

## 1. Save
« Envoyer » does this on the phone, in this order:
1. Files are already in the app's own folder, small and with their SHA-256 (done while the person fills the rest).
2. One transaction: the entry, its files, one line in `outbox` for each.
3. The screen says « Enregistré » and closes. Then the sender is called.

Android can close the app at any moment. A draft is therefore written at each photo, and offered again: « Continuer la saisie de 10:42 ? ».

## 2. Life of an entry
```
DRAFT → SAVED → SENT → ACCEPTED
                   ↘ REFUSED (reason) → a new entry, correctsId
        SAVED → STOPPED (the server cannot take it, reason shown)
```
Words for the person: « Sur le téléphone », « Au bureau », « Accepté », « Refusé », « À revoir ».
Each file has its own line: `WAITING → SENDING → RECEIVED`. An app closed during `SENDING` comes back to `WAITING`.

## 3. When it sends
| Moment | Note |
|---|---|
| Right after saving, if there is network | The normal case |
| When the app opens, or the network returns while it is open | |
| A background job of Android, once, « when there is network » | Kept by the system after the app closes |
| The button « Envoyer » of the sync bar | For the person who wants to be sure |

No timer that asks again and again. After a failure: 30 s, 1 min, 2 min, up to 30 min, then the next moment above.
**Do not promise background sending.** Several brands sold in Tunisia (Samsung, Xiaomi, Oppo) stop background work. Two safeguards: the number waiting is always visible,
and at the hour chosen by the company, a notification on the phone says « 4 saisies ne sont pas parties. Ouvrez HYDRA. ».

## 4. Order
1. All waiting **entries**, in one request of up to 50. The answer is **per entry**: `created`, `duplicate`, `rejected` with the reason. One bad entry never stops the others.
2. **Voices**, then **photos**, one by one, over the same connection. Later, videos in pieces.
3. **Changes** since the last cursor: statuses, articles, sites, settings.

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
- `capturedAt` comes from the phone. At each contact, the app keeps the server's hour and the phone's internal counter, so a clock changed by hand is seen. More than 10 minutes: marked « heure à vérifier ».
- Position: latitude, longitude, accuracy in metres, moment, and Android's « false position » sign.

## 7. Sign-in and shared phones
- First sign-in needs internet. Then the phone is registered and stays signed in: 30 days after the last contact by default, a company setting. The office can revoke it.
- After the end or a revocation, entries **stay on the phone**, readable, and leave after a new sign-in by the same person.
- Changing person never deletes or sends the entries of the first. Each line of `outbox` has its owner.
- « Mon argent » and Gestion ask for the lock of the phone (finger or code). Recording a fact does not.

## 8. Space
Photos stay 7 days after they are received, then a small picture remains. Entries stay 90 days. What is not sent is never deleted. Below 500 MB free: a clear warning; the person can still record text.

## 9. Old versions
Each kind of entry has a `version`. The server reads old versions; the app ignores fields it does not know.
The server may say « too old »: the app still **sends** what waits, then asks for the update.
