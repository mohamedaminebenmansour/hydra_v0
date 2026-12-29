# Battery, speed, data

> The targets are ours, to be measured on a real phone. They are not taken from a study.

## 1. What empties a battery, and our answer
| Cause | Rule |
|---|---|
| Screen on | The largest one we control: **finish the action fast**, leave no reason to stay |
| Camera | Closed as soon as the photo is taken, and after 60 s without a touch. `camera` does not close by itself when the app goes behind: do it |
| Position | One reading, high accuracy, 10 s at most (`RULES.md` C2). Never a stream, except on an open map, stopped when leaving it |
| Network waking up | Send together, reuse the connection. Each small request keeps the radio awake for seconds after it |
| Background work | One job, only with network; a second one every half hour, only while a person who asked it waits for an answer of the office, never at night. No other timer, no permanent service, no lock that keeps the phone awake |
| Drawing | No animation that never ends. No large transparent or blurred layer |

Reading once a position costs little. Following a person all day is what costs, and we do not do it.

## 2. Targets
| Measure | Target | Phone of reference: Android 11, 3 GB |
|---|---|---|
| Battery, a day of 20 entries, 40 photos, 10 voices | 5 % or less | Battery Historian |
| Opening the app | 2 s | Profile mode |
| Button to camera ready | 1 s | |
| « Envoyer » to « Enregistré » | 100 ms | |
| Longest frame while scrolling | 16 ms | Flutter DevTools |
| Size of the download | 40 MB | |
| Mobile data, the same day | 25 MB | About 40 × 500 KB + voices |

## 3. Files
| | Rule | Weight |
|---|---|---|
| Photo | Long side 1,920 px, JPEG 80 | 300 to 600 KB |
| Paper | The same, with a frame to fill and a warning if the picture is dark | |
| Voice | Mono, 16 kHz, AAC 32 kbit/s, 60 s | 240 KB a minute |
| Video (step 6) | 720p, 30 s | 3 to 6 MB |

The server accepts 5 files of 5 MB for an entry today. Reduce the photo with the phone's own code, outside the drawing thread. Keep one large picture in memory at a time.

## 4. Lists and pictures
`ListView.builder` always. Lists show the small picture (400 px), decoded at the size shown. Only the visible part rebuilds. Database and JSON work outside the drawing thread when they last more than a few milliseconds.

## 5. On a real phone, before each release
The twelve things to try of `TEST-VERSION.md` first; then these.
1. Airplane mode, 40 entries, 60 photos, then network: all arrive, once.
2. App removed from the recent list during sending: nothing lost.
3. Saving mode of the brand on (Samsung, Xiaomi): the reminder and the opening still send.
4. Storage nearly full; clock two hours wrong; position refused; false position.
5. One day in a pocket with the app installed and not used: near 0 %.
6. Update over the version before, with entries waiting: they are still there.
