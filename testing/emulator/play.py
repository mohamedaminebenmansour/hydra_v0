"""T425: the real app, as it is installed, on an Android emulator, with a real HYDRA server. GitHub plays it (.github/workflows/emulator.yml).

A person is imitated from outside: this program reads what the screen says (as the voice for blind people does) and touches it.
Nothing of the app is replaced: camera, files, database, network and the sending are those of Android.
**This is not a real phone** (T397 stays to do): no sun, no gloves, no battery, no Samsung or Xiaomi that stops the background work.

    HYDRA_API=http://127.0.0.1:8080 DEMO=<HYDRA_DEMO_PASSWORD> OUT=<pictures> python3 testing/emulator/play.py

Needs: an emulator that runs, the app installed, `pip install uiautomator2`, and the company of the test on the server
(`hydraManagmnet/docs/DEMO.md`, HYDRA_DEMO_TEST). PG*: the database, to count what really arrived.
"""

import json
import os
import re
import subprocess
import sys
import time
import urllib.request
from http.cookiejar import CookieJar

import uiautomator2

APP = "com.hydra.hydra_v0.essai"
API = os.environ["HYDRA_API"]
SECRET = os.environ["DEMO"]
OUT = os.environ["OUT"]
os.makedirs(OUT, exist_ok=True)
phone = uiautomator2.connect()
lines: list[dict] = []


def good(what, says, right=True):
    lines.append({"what": what, "says": str(says)[:300], "right": bool(right)})
    print("OK   " if right else "FAULT", what, "|", str(says)[:300], flush=True)


def adb(*words):
    return subprocess.run(["adb", "shell", *words], capture_output=True, text=True).stdout.strip()


def sql(text):
    return subprocess.run(["psql", "-qAt", "-c", text], capture_output=True, text=True, check=True).stdout.strip()


# ── The screen ───────────────────────────────────────────────────────────────
def page():
    """Everything the screen says: (words, left, top, right, bottom)."""
    found = []
    for node in re.findall(r"<node [^>]*>", phone.dump_hierarchy()):
        said = dict(re.findall(r'([\w-]+)="([^"]*)"', node))
        words = said.get("text") or said.get("content-desc") or said.get("hint") or ""
        for code, sign in (("&#10;", "\n"), ("&apos;", "'"), ("&#39;", "'"), ("&quot;", '"'), ("&amp;", "&"), ("\u202f", " "), ("\u00a0", " "), ("\u2019", "'")):
            words = words.replace(code, sign)
        box = re.findall(r"\d+", said.get("bounds", ""))
        if box:
            found.append((words, *map(int, box), said.get("class", "")))
    return found


def text():
    return "\n".join(p[0] for p in page() if p[0])


def find(words):
    """The smallest thing that says exactly this, else that holds it."""
    here = page()
    for right in (lambda w: w.strip() == words, lambda w: words in w.split("\n"), lambda w: words in w):
        those = [p for p in here if right(p[0])]
        if those:
            return min(those, key=lambda p: (p[3] - p[1]) * (p[4] - p[2]))
    return None


def here(words):
    """On a slow machine a finger that scrolls can be read by Android as « go home ». The person opens the app again. An app that died is a fault, and says so."""
    for line in text().split("\n"):
        if "isn't responding" in line:
            if "HYDRA" in line:
                raise SystemExit(f"the app does not answer while looking for « {words} »")
            print("note  Android itself is slow:", line, flush=True)
            phone(text="Wait").click_exists(timeout=2)
            start()
            return
    if "launcher" not in phone.app_current().get("package", ""):
        return
    if not adb("pidof", APP):
        died = subprocess.run(["adb", "logcat", "-d", "-b", "crash"], capture_output=True, text=True).stdout
        raise SystemExit(f"the app died while looking for « {words} »:\n{died[-4000:]}")
    print("note  Android showed its first page while looking for", words, "; the app lives, opened again", flush=True)
    start()


def see(words, seconds=30, scroll=False):
    end, turn = time.time() + seconds, 0
    while time.time() < end:
        it = find(words)
        if it:
            return it
        if "Allow HYDRA" in text():
            allow()  # Android asks when it wants: a slow machine asks later
            continue
        here(words)
        turn += 1
        if scroll and turn % 2 == 0:
            phone.swipe_ext("up" if turn % 12 < 8 else "down", scale=0.5)
        time.sleep(0.5)
    shot("perdu")
    raise SystemExit(f"« {words} » is not on the screen:\n{text()}")


def tap(words, seconds=30, scroll=True):
    it = see(words, seconds, scroll)
    for _ in range(6):  # a list that still moves: touch the thing where it stops
        time.sleep(0.4)
        now = find(words)
        if now == it:
            break
        it = now or see(words, seconds, scroll)
    phone.click((it[1] + it[3]) // 2, (it[2] + it[4]) // 2)
    time.sleep(1)


def shot(name):
    phone.screenshot(os.path.join(OUT, f"{len(os.listdir(OUT)) + 1:02d}-{name}.png"))


def allow():
    """Android asks for the camera, the place, the notices: the person says yes."""
    for _ in range(4):
        for yes in ("While using the app", "Only this time", "Allow"):
            if phone(text=yes).exists(timeout=1.5):
                phone(text=yes).click()
                time.sleep(1)
                break
        else:
            return


def network(on):
    adb("cmd", "connectivity", "airplane-mode", "disable" if on else "enable")
    for _ in range(40):
        answers = "1 received" in adb("ping", "-c", "1", "-W", "1", "10.0.2.2")
        if answers == on:
            return
        time.sleep(1)
    raise SystemExit("the network did not change")


def close():
    adb("am", "force-stop", APP)
    time.sleep(1)
    if adb("pidof", APP):
        raise SystemExit("the app still lives")


def start():
    adb("monkey", "-p", APP, "-c", "android.intent.category.LAUNCHER", "1")
    time.sleep(4)


# ── The office ───────────────────────────────────────────────────────────────
class Office:
    """The office person, by the addresses that the pages of HYDRA call."""

    def __init__(self, email):
        self.jar = CookieJar()
        self.web = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.jar))
        self.call("POST", "/api/auth/login", {"email": email, "password": SECRET}, token="first")

    def call(self, method, path, body=None, token=None):
        token = token or next((c.value for c in self.jar if c.name == "XSRF-TOKEN"), "first")
        ask = urllib.request.Request(API + path, method=method, data=None if body is None else json.dumps(body).encode(), headers={"Content-Type": "application/json", "X-XSRF-TOKEN": token})
        # A « Cookie » header written here replaces the one of the jar: the session goes with it.
        if not any(c.name == "XSRF-TOKEN" for c in self.jar):
            ask.add_header("Cookie", "; ".join([f"XSRF-TOKEN={token}", *(f"{c.name}={c.value}" for c in self.jar)]))
        with self.web.open(ask) as answer:
            words = answer.read()
        return json.loads(words) if words else None


def work(after="P7"):
    """« Travail » up to « Envoyer »: our camera, then the line, the step and how far. Returns before sending."""
    tap("Travail")
    allow()
    see("Prendre la photo", 40)
    time.sleep(2)
    shot("appareil-photo")
    if find("L'appareil photo n'est pas autorisé"):
        raise SystemExit("the camera says it was refused, and nobody refused it")
    tap("Prendre la photo", scroll=False)
    allow()
    time.sleep(3)
    if find("Continuer"):
        tap("Continuer", scroll=False)
    tap("Choisir la ligne", 40)
    tap("Conduite principale")
    tap("Tranchée")
    for _ in range(3):
        tap(after)
        time.sleep(1)
        phone.swipe_ext("up", scale=0.4)
        time.sleep(1)
        if find("Changer") and find(after):
            break
        tap("Jusqu'où ?")
    else:
        shot("perdu")
        raise SystemExit(f"« {after} » is not kept:\n{text()}")
    shot("pret-a-envoyer")


def until(what, right, seconds=120):
    end = time.time() + seconds
    while time.time() < end:
        if right():
            return True
        time.sleep(2)
    good(what, "never happened", False)
    return False


# ── The story ────────────────────────────────────────────────────────────────
org = sql("select org_id from app_user where lower(email) = 'chef.essai@demo.hydra.tn'")
began = sql("select now()")
mine = f"from site_entry where org_id = '{org}' and source = 'mobile' and received_at > '{began}'"


def new():
    return int(sql(f"select count(*) {mine}"))


def photos(which):
    return int(sql(f"select count(*) from site_media where entry_id = '{which}'"))


def last(column):
    return sql(f"select {column} {mine} order by received_at desc limit 1")


adb("settings", "put", "global", "hide_error_dialogs", "1")  # the first page of Android is slow on GitHub and its window hides the app; an app that stops is still seen by here()
start()
allow()
shot("premiere-page")
tap("Français")  # the emulator speaks English
tap("J'ai un e-mail et un mot de passe")

def boxes():
    return [p for p in page() if p[5].endswith("EditText")]


for n, words in enumerate(("chef.essai@demo.hydra.tn", SECRET)):
    for _ in range(4):  # the first time, Android changes its keyboard and the letters are lost: a person sees the empty box and writes again
        box = boxes()[n]
        phone.click((box[1] + box[3]) // 2, (box[2] + box[4]) // 2)
        time.sleep(1)
        phone.send_keys(words, clear=True)
        time.sleep(1)
        if words in boxes()[n][0] or "•" * len(words) in boxes()[n][0]:
            break
    else:
        raise SystemExit("nothing can be written in the box")
if not find("Se connecter"):
    phone.press("back")  # the keyboard hides the button; without it, « back » would leave the page
tap("Se connecter", scroll=False)
see("Travail", 60)
allow()
shot("accueil")
good("signs in", "« Accueil » is there")

network(False)
work()
tap("Envoyer", scroll=False)
time.sleep(8)  # the 5 seconds of « Annuler »
allow()  # the first sending asks for the notices
see("Travail", 30)
tap("Mes envois")
see("Sur le téléphone", 30, True)
shot("sans-reseau-sur-le-telephone")
good("a photo and a trench, without network", "« Sur le téléphone », and nothing at the office", new() == 0)

close()
start()
see("Travail", 60)
tap("Mes envois")
see("Sur le téléphone", 30, True)
shot("fermee-puis-ouverte")
good("the app is closed by force, then opened", "the entry is still there", new() == 0)

network(True)
arrived = until("the network comes back", lambda: new() >= 1, 150)
if not arrived:
    tap("Mes envois")
    shot("reseau-revenu")
    sys.exit(1)
entry = last("id")
with_photo = until("the photo arrives", lambda: photos(entry) == 1)
see("Au bureau", 60, True)
shot("au-bureau")
good("the network comes back", "« Au bureau », the photo too", with_photo)

close()
start()
see("Travail", 60)
time.sleep(10)
good("closed and opened once more: it is not sent twice", f"{new()} at the office", new() == 1)

office = Office("bureau.essai@demo.hydra.tn")
office.call("POST", f"/api/field-entries/{entry}/refuse", {"code": "PHOTO_UNCLEAR", "reason": "Photo illisible"})
close()
start()
see("Travail", 60)
tap("Mes envois")
see("Photo illisible", 60, True)
shot("refuse")
good("the office refuses", "« Photo illisible » on the phone")
tap("Corriger")
allow()
time.sleep(2)
if find("Prendre la photo"):
    tap("Prendre la photo", scroll=False)
    time.sleep(3)
    if find("Continuer"):
        tap("Continuer", scroll=False)
see("Envoyer", 40, True)
shot("corriger")
tap("Envoyer", scroll=False)
until("the correction arrives", lambda: new() == 2, 150)
fixed = last("id")
good("corrects and sends", "the correction names the first one", last("corrects_id") == entry)

until("its photo arrives", lambda: photos(fixed) >= 1)

# What a phone says of a line is in lin_seen; the office writes lin_measure only when it accepts. The correction keeps the place of what it corrects.
both = f"'{entry}', '{fixed}'"
metres = sql(
    "select count(*), min(from_pk), max(to_pk) from lin_seen s"
    f" where (s.id in ({both}) or s.entry_id in ({both})) and s.cancelled_at is null and s.implied_by is null"
    " and s.id not in (select hydra_seen_away(s.org_id))"
)
good("the metres of the trench are said once", metres, metres.startswith("1|"))
good("two entries in all: the refused one and its correction", new(), new() == 2)
twice = sql(f"select count(*) from (select 1 from site_media where entry_id in ('{entry}', '{fixed}') group by entry_id, sha256 having count(*) > 1) x")
good("no photo twice", twice, twice == "0")
tap("Mes envois")
see("Au bureau", 60, True)
shot("correction-au-bureau")

with open(os.path.join(OUT, "resultat.json"), "w", encoding="utf-8") as f:
    json.dump(lines, f, ensure_ascii=False, indent=1)
bad = [x for x in lines if not x["right"]]
print(f"\nemulator: {len(lines)} lines, {len(bad)} fault(s)")
sys.exit(1 if bad else 0)
