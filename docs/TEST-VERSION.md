# The test version: install it and try it (T368)

One page for the owner. The app says at the top of every page: **« Version d'essai, données inventées »**. Its name on the phone is **HYDRA ESSAI**: it can stay beside the real app later.
Use invented names and amounts only.

## 1. What you must do once (about 10 minutes, no payment)
| # | Where | Do this |
|---|---|---|
| 1 | Your test server | It must be running with **invented data** and its address must begin with `https://`. The company « HYDRA Démo » is enough; for the test by three people, the small company of `HYDRA_DEMO_TEST` (`hydraManagmnet/docs/DEMO.md`, `docs/product/TEST-THREE-PEOPLE.md`). It must run the newest `main` of `hydraManagmnet`. **Not** a server that holds real data |
| 2 | GitHub, this repository, « Settings », « Secrets and variables », « Actions », tab « **Variables** », « New repository variable » | Name `HYDRA_TEST_URL`. Value: the address of the **server** (Render), not of the web page (Vercel). Example of form: `https://name-of-the-server.example`, no `/` at the end |
| 3 | GitHub, « Actions », « Test version » | « Run workflow ». Before this pull request is merged, open its last run instead and press « Re-run all jobs » |

Nothing else is needed for the first try. No password goes into GitHub.

**Later, before a second version** (optional): without a key of your own, Android refuses to put a new version over the old one. Then you must first send everything (« Mes envois » says nothing waits), remove the old app, and install the new one.
To avoid this, on a computer with Java: `keytool -genkeypair -storetype PKCS12 -keystore test.p12 -alias hydra -keyalg RSA -keysize 3072 -validity 10000`, then `base64 -w0 test.p12`.
Put the long text in the **secret** `HYDRA_TEST_KEY` and the password you chose in the **secret** `HYDRA_TEST_KEY_PASSWORD`. Keep the file `test.p12` in a safe place, never in the repository. This key is for the test version only.

## 2. Install it on an Android phone
1. On the phone, open GitHub in the browser and sign in. « Actions », « Test version », the last green run, at the bottom « Artifacts », `hydra-essai-…`. It is a `.zip` file, kept 30 days.
2. Open the `.zip` in « Files », then the `.apk` inside.
3. Android asks to allow this source: say yes for this time. If Play Protect warns that it does not know the app, choose to install anyway.
4. At the office page: « Entreprise », « Connexion », « Téléphones de chantier », choose the person, « Connecter un téléphone ». A square code and 8 digits appear for 10 minutes.
5. In the app: scan the square, or type the 8 digits; the last one sends. The code of a subcontractor has 10 digits and goes in the same box. The first time needs internet.

Take a person who works on site, for example the chef de chantier of the demo company, not the gérant.

## 3. Twelve things to try
Write « yes » or « no » beside each. For a « no »: a photo of the screen, the name of the phone, and the number of the version (« Moi », at the bottom).

| # | Try | Do this | You must see |
|---|---|---|---|
| 1 | **Sun** | Outside at noon, light of the screen as usual: read « Accueil », take a photo | You read every word and see the big button without shading the screen |
| 2 | **Gloves** | With work gloves: « Travail », photo, send | You never touch the wrong button |
| 3 | **No network** | Airplane mode. Send one work, one problem, one paper | « Enregistré » each time. « Mes envois » shows 3 « Sur le téléphone » |
| 4 | **Network comes back** | Leave airplane mode, wait one minute, app open | All three « Au bureau ». At the office: three, not four |
| 5 | **Screen off** | Send with a photo, press the power button at once, wait 5 minutes | It is at the office, or it leaves alone when you open the app |
| 6 | **Application killed** | Airplane mode, send one, remove the app from the recent list, network back, open it | The entry is still there and arrives once |
| 7 | **Killed in the middle** | Take a photo, do not send, remove the app from the recent list, open it, same button | « Saisie commencée à… » gives your photo back |
| 8 | **Long voice** | « Dire »: speak until it stops by itself, beside a machine that runs | It stops at the limit of the company (60 s), and you understand every word at the office |
| 9 | **Several photos** | One work with 5 photos, on mobile data | Five photos at the office, none twice |
| 10 | **Low battery** | Battery saver on, under 15 %: send with a photo | It arrives, at the latest when you open the app |
| 11 | **A call** | Somebody calls you while the camera is open, then while you speak | After the call the page is still there, nothing is lost |
| 12 | **Pocket, one day** | 10 entries in a normal day. In the evening: Android settings, battery, HYDRA ESSAI | 5 % or less, and nothing waits in « Mes envois » |

**The three that matter most, if you have 15 minutes: 3 then 4, 6 and 8.** An entry lost or doubled stops everything else: tell it at once.

## 4. What GitHub does
`.github/workflows/test-version.yml` builds the file at each change of `main`, by hand, or when the Android part changes. Two kinds of processor (32 and 64 bits), because many cheap phones still run Android in 32 bits.
Without `HYDRA_TEST_URL` it only checks that the app can be built, and gives no file.
**While this repository is public, anybody with a GitHub account can take the file and read the address of the test server in it.** The file holds no password. This is one more reason for invented data only.

## 5. The same app on an emulator, by GitHub (T425)
`.github/workflows/emulator.yml` installs the app on an Android emulator, beside a real HYDRA server with the company of the test, and touches it from outside (`testing/emulator/play.py`): enter, photo, send without network, close by force, open, network back, refusal, correction.
It ends red when an entry is lost, or is at the office twice. Its pictures: « Actions », « Emulator », the last run, « Artifacts », `emulator` (30 days).
**It is not a real phone.** The twelve things of §3 stay to do (T397): sun, gloves, battery, a call, and the phones that stop the work in the background.
