---
name: new-games
description: Handles Peter's H-game library in /var/home/peter/Desktop/New Games - extracting ryuugames RAR/ZIP archives with the shared password, verifying extractions, finding and installing Unity game saves inside Steam Proton prefixes, and unlocking content. USE WHEN any action touches "New Games", Desktop/New Games, a ryuugames download, an archive asking for a password, a game save/profile folder under compatdata, or a request to unlock/complete a game in that folder.
---

# New Games (H-game library)

`/var/home/peter/Desktop/New Games` is Peter's dedicated folder for H-games.
Convention: **one game per folder**, next to nothing else. Archive files are
temporary; the extracted folder is the game.

## Library index (must be kept true)

`/var/home/peter/Desktop/New Games/GAMES.md` is the index of every game in the
folder: folder name, original title + RJ code, version, engine, size, launch exe,
source, Steam shortcut, notes, plus the save locations. Any add, rename, delete or
new save install must update that file in the same turn — a rename that leaves the
table stale is an unfinished job. Rows are one per folder; `.omo` and `GAMES.md`
itself are not games.

> **This skill must grow.** Whenever a problem in this folder is solved that is
> **not already written here**, append it to [Log of solved problems](#log-of-solved-problems-append-never-delete)
> at the bottom of this same file — dated, with the symptom, the cause and the
> fix — before reporting the task done. Do not stash it in a chat message, a
> separate file, or memory only. If an existing entry turns out wrong, add a new
> entry that supersedes it; never rewrite history.

## Password

Try the matching password without asking whenever an archive asks for one:

| Release name looks like | Password |
|---|---|
| `[Ryuugames] RY-RJ01753972_V1.1.2.rar` / `ryuugames.txt` inside | `ryuugames.com` |
| `[Kimochi] ...rar` | `kimochi.info` |
| `otomi-games.com_*.rar` | `otomi-games.com` |

Ryuugames archives carry `ryuugames.txt` with the password and `discord.gg/eroge`.
Kimochi releases may have **encrypted headers** (`unrar l` prompts before it can
even list) — pass `-p` to `l`/`lb` too, not just to `x`.

## Extracting

Available tools: `unrar` 7.23, `unzip`, `7z`. (No `unar`, no `bsdtar`.)

```bash
# inspect first: star before attributes = encrypted data, "lock" = locked archive
unrar l "Game.rar"
unzip -l "Game.zip"

# extract, RAR into its own folder
mkdir -p "Game" && unrar x -o+ -p"ryuugames.com" "Game.rar" "Game/"
# ZIP that already contains one top-level directory: extract to the folder itself
unzip -o -P "ryuugames.com" "Game.zip"
```

- One common top-level directory in the archive → extract at the current level;
  flat archive → extract into its own folder (no double nesting).
- Nested archives inside a mod pack (`ork_mod_1.zip`) are part of "unzip all";
  extract them too, into the same folder.
- 1 GB+ archives exist; run them with a long timeout and log to `/tmp/opencode/`.

Verify every extraction: `unrar`/`unzip` exit 0 **and** `All OK` (CRC checked),
plus an entry-count comparison:

```bash
echo "entries: $(unrar lb -p'ryuugames.com' "Game.rar" | wc -l)"
echo "files:   $(find "Game" -type f | wc -l)"
```

`unrar lb` also lists directory entries, so `entries - dirs == files` is a pass.

**Deleting archives needs Peter's explicit yes** ("remove them"). Delete the
exact three/four named files only, never a glob, and report the size freed.
A newly-arrived archive that was not part of the approved batch is a new
question, not a covered one.

## Games are Windows Unity builds

`.exe` + `UnityPlayer.dll` + `GameAssembly.dll` (IL2CPP). They do not run
natively on Bazzite; Peter runs them via **Steam (Proton)**. New builds may be
Unity 6000.6 (IL2CPP metadata v108).

Some releases are **Android/VR APKs** instead (Kimochi's `VRおやすみエッチ` ships
PDFs + `VRおやすみエッチv1.1.apk`): extract them like anything else, but say so —
they go on a Quest/Android device by sideload (SideQuest), not on this machine.
Check the largest file's extension to tell the two apart.

### Find the save profile

The game's `*_Data/app.info` holds company then product, one per line, UTF-8:

```bash
cat Game_Data/app.info          # e.g. "La Mignonne" / "出生率は俺が上げる"
```

Saves live in the Proton prefix of the Steam appid that ran the game:

```bash
find /var/home/peter/.local/share/Steam -maxdepth 12 \
     \( -iname '*mignonne*' -o -name '*出生率*' \) 2>/dev/null
# → .../steamapps/compatdata/<appid>/pfx/drive_c/users/steamuser/AppData/LocalLow/<Company>/<Product>/
```

That profile folder holds e.g. `datingsim_save.json`, `saves2/auto.json`,
`saves2/save_001.json`, `Player.log`, `Unity/`. Crashes:
`.../AppData/Local/Temp/<Company>/<Product>/Crashes/`.
`Player.log` and the crash dump are the first place to look when a game
misbehaves under Proton.

### Install a downloaded save ("full save")

1. Check the game is not running (`pgrep -af Shusseiritsu`); a live game will
   overwrite the file.
2. `unrar l` the archive. Uploads often ship an `Extraction.txt` naming
   `%USERPROFILE%\AppData\LocalLow\<Company>\<Product>` — that is the folder above.
3. Back up first, inside the profile:
   `backup-<YYYYmmdd-HHMMSS>/datingsim_save.json` + `backup-.../saves2/*.json`.
4. Copy `datingsim_save.json` and `saves2/*.json` in.
5. **Keep Peter's settings** — take these from his old save, not the upload:
   `musicVolume sfxVolume mouseSensitivity voiceVolume faceCam hints breastGravity
   difficulty sexFieldOfView ghostBody clothNew lookSoftness lookLast screensOld
   cinematicOff mosaicStrength language displayMode displayW displayH`.
   (His language is usually `zh-Hans`.)
6. Only flip a flag the request actually asks for (e.g. `customUnlocked: true`);
   leave the uploader's game state otherwise.
7. Validate: every file parses, and the installed object has the *same key set
   and value types* as a game-written save (compare against the backup). Unity's
   `JsonUtility` ignores whitespace, so `json.dump(..., indent=4)` is fine.

Tell Peter the in-game check to do (main menu should show `CLEARED. YOUR BEST`,
`CUSTOM MODE`, and the save slots) — and that the backup can be deleted.

## Unlocking / reverse engineering (what worked and what didn't)

- The saves are plain JSON; most "unlock everything" work is save editing.
- **Il2CppDumper v6.7.46 fails**: `Metadata file supplied is not a supported
  version[108]` (Unity 6000.6).
- `blender1337/il2cpp-dumper-rs` v1.0.1 prebuilt Linux binary reads v108 but
  dies on this game with `failed to fill whole buffer`.
- `ejacza/il2cppdumper-rs` claims metadata 106–108 support; it needs Rust
  (`cargo build --release -p il2cppdumper-cli`). Only install a toolchain if the
  task really needs code, and uninstall it afterwards.
- **UnityPy works** for assets: `uv venv --python 3.12` (Python 3.15 has no lz4
  wheel) then `uv pip install UnityPy`; `UnityPy.load("<...>/resources.assets")`
  lists object types. The game's text/data are TextAssets (`girl`, `events`,
  `date`, `asks`, `ui`, `rules`, `README`).
- Do not name a helper script `inspect.py` — it shadows the stdlib module and
  UnityPy dies with a bogus "circular import".
- Note: the game's own `ui.txt` lists a `SCENE SELECT (DEBUG)` screen; a full
  save normally already exposes everything that matters.

## Habits Peter expects

- Report file paths and sizes concretely, verify before claiming done, and ask
  before any irreversible step (deleting archives or saves).
- `/home/peter` is a symlink to `/var/home/peter` — use realpaths.
- Store durable findings with `bin/mem add "<fact>" --topic games` then
  `bin/mem sync`; the `games` topic already exists. A new *skill-worthy* fix goes
  in the log below as well — memory is for facts, the log is for procedures.

## Log of solved problems (append, never delete)

Format, one entry per problem, newest at the bottom:

```
### YYYY-MM-DD — <one-line title>
Symptom: what was seen (exact error/message if there was one).
Cause: the mechanism behind it.
Fix: the command/step that worked, and what to check after.
```

Only log things that are **new** (not already in the sections above), **non-obvious**,
and **likely to recur** — one short paragraph each, no narration of the session.
Game-specific quirks belong here too (name the game).

### 2026-12-06 — Ryuugames RAR refuses to extract without a password
Symptom: `unrar l` shows `RAR 5, lock` and a `*` before the attributes column.
Cause: file data is encrypted (names are not), so listing works but extraction fails.
Fix: `unrar x -o+ -p"ryuugames.com" ...`; archive also carries `ryuugames.txt`.
A nested mod zip inside the same folder (`ork_mod_1.zip`) was unencrypted.

### 2026-12-06 — ZIP extracted into a second copy of its own top-level folder
Symptom: `Game/Game/Assets/...` style double nesting after `unzip -o Game.zip` into a `Game/` dir.
Cause: the archive already had a single top-level directory.
Fix: `unzip -Z1 Game.zip | head` first; single top-level dir → extract at the current level.

### 2026-12-06 — "Unlock everything" in an IL2CPP game cannot always be done from code
Symptom: Il2CppDumper v6.7.46 aborts with `Metadata file supplied is not a supported version[108]`
(Unity 6000.6 build); `blender1337/il2cpp-dumper-rs` v1.0.1 reads v108 then dies with
`failed to fill whole buffer`.
Cause: metadata v108 is newer than the dumpers' parsers; the binary's metadata-registration
table layout changed.
Fix: stop reverse engineering and work on the save/profile JSON instead (it is plain
UTF-8 JSON); or wait for a dumper with v108 support. Do not install a Rust toolchain
"just in case" — install, use, uninstall.

### 2026-12-06 — Installing a "full save" wiped Peter's settings
Symptom: an uploaded 100% save carries its own `language`, volumes, sensitivity, mosaic, etc.
Cause: the profile file mixes settings and progress in one object.
Fix: copy the settings keys listed above from Peter's previous save into the uploaded one,
back up the old profile to `backup-<timestamp>/`, then compare key sets/types of installed
vs game-written save before reporting.

### 2026-12-06 — UnityPy install fails on this machine's default Python
Symptom: `pip install UnityPy` dies building `lz4` on Python 3.15.
Cause: no cp315 wheel; only source tarball.
Fix: `uv venv --python 3.12` + `uv pip install UnityPy`, run the helper with that interpreter.
(Python 3.15 is the system default; do not fight it.)

### 2026-12-06 — Kimochi RAR prompts for a password just to list it
Symptom: `unrar l "[Kimochi] VRおやすみエッチ.rar"` stops at "Enter password" and
aborts with `Read error in the file stdin`.
Cause: the archive has **encrypted headers** (`Details: RAR 5, ..., encrypted headers`),
so even the file names are encrypted — unlike Ryuugames RARs where only the data is.
Fix: pass the password to the list commands too: `unrar l -p"kimochi.info" ...`,
`unrar lb -p"kimochi.info" ...`; extraction identical.

### 2026-12-06 — `unzip` exits 1 after extracting every file (SRB2.zip)
Symptom: extraction finishes, count matches (35/35), but exit code 1 and
`mismatching "local" filename (...)`, `At least one warning-error was detected`.
Cause: one entry (`取扱説明書.txt`) carries a different byte encoding in its local
header than in the central directory — unzip keeps the central name and only warns;
no data corruption.
Fix: treat it as success once `unzip -Z1` count == `find -type f` count; confirm
content with `unzip -tq` (it reports the same name warning, CRC is fine). Do not
re-extract or rename in a loop.

### 2026-12-06 — Lost Life: videos locked, no unlock flag in any save
Symptom: goal was "unlock all videos" in Lost Life; the game is a Flash/AS3
projector (`LostLife_1.52.exe` + `lib/` + `.swf`), so there is no Unity save JSON
and nothing to patch.
Cause: unlocking is an in-game dev-build feature, not saved state.
Fix: use the **dev build** (`[Kimochi] LostLife v1.52 dev`): `END` toggles cheat
mode, `HOME+C` unlocks all videos (`HOME+X` re-locks), `~` unlimited stamina,
`Backspace` skips the scene, numpad `.` ejaculates; on the title screen `F12`,
`1`-`9`, `F1`-`F9` jump to Day 1-90. Its `[dev]readme_*.txt` are UTF-16LE (they
look spaced-out in a terminal; decode with Python `utf-16`). `lib/doc/*.txt` and
`lang.xml` must stay UTF-8; reload them in game with numpad `/`.

### 2026-12-06 — ZIP from these sites unpacks as mojibake / "unable to get password"
Symptom: `unzip` on a Kimochi/Otomi zip writes names like `В╖В╞Б`Вл...`, warns
`mismatching "local" filename`, and can skip every file with `unable to get password`.
Cause: the filenames are CP932 (Shift-JIS) without the UTF-8 flag, and the archive
is encrypted with the site password.
Fix: `unzip -o -P "kimochi.info" file.zip` still works for content, but for correct
names use Python:
`zipfile.ZipFile(src, metadata_encoding="cp932").extractall(dst, pwd=b"kimochi.info")`.
Check the top-level dir afterwards; rename it to the game title.

### 2026-12-06 — Renamed a game folder and Steam lost the launch path
Symptom: shortcuts under `New Games` point at the old folder name after a rename.
Cause: Steam keeps them in `~/.local/share/Steam/userdata/<id>/config/shortcuts.vdf`
(binary VDF, absolute Exe/StartDir paths) and rewrites the file on exit.
Fix: `steam -shutdown` and wait until `pgrep -x steam` is empty; back up the vdf;
byte-replace the old path prefixes with the new ones (strings are NUL-terminated, so
length changes are safe); verify by re-parsing (object = 0x00, string = 0x01,
int32 = 0x02, uint64 = 0x07, end = 0x08); then start Steam again.

### 2026-12-06 — Steam shortcut appids cannot be recomputed; and where DLsite covers live
Symptom: to give non-Steam shortcuts library art you need their appid, and
`crc32(exe + name) | 0x80000000` matched **0 of the 72** existing shortcuts on this
machine (also tried name+exe, StartDir, quotes, UTF-16, BZIP2/MPEG2/CRC32C, md5/sha1).
Cause: those shortcuts were written by another tool with its own id scheme; the id
is whatever is stored in `shortcuts.vdf`.
Fix: never recompute an existing shortcut's id — read it from the vdf. For shortcuts
you add yourself, assign `crc32(abs_exe + name) | 0x80000000` (signed int32) and name
the art files with that id. Steam looks art up by the stored id.
Art location: `~/.local/share/Steam/userdata/<id>/config/grid/<appid>_{grid,hero,icon,logo}.png`
(600×900, 1920×620, 256×256). Keep the human-owned copies in `New Games/Artwork/<game>/`
(see `GAMES.md`).
Covers: DLsite `og:image` gives the exact URL; its directory is an unpredictable
bucket, e.g. RJ01682455 → `.../doujin/RJ01683000/RJ01682455_img_main.jpg`. When
og:image is missing (older codes like RJ304408/RJ288667, or codes that 404 like
RJ01078634), generate a title card instead of guessing buckets for long.

### 2026-12-06 — Getting real cover art for New Games entries
Symptom: placeholders were not acceptable; needed one real cover per game.
Cause/Fix (sources that worked):
- DLsite: `og:image` on `https://www.dlsite.com/maniax/work/=/product_id/RJxxxx.html`
  gives an exact URL. `_img_main` is 560×420 (wide, not portrait).
- Directory is a bucket, not arithmetic: RJ01682455 → `.../doujin/RJ01683000/`,
  RJ01773404 → `RJ01774000`, RJ01076970 → `RJ01077000`. When og:image is missing,
  scan buckets ±20 000 in 1000 steps with HEAD before giving up.
- Some old codes (RJ304408, RJ288667) have no image on the CDN at all.
- Kimochi: the page's own cover is the **first `wp-content/uploads` image after
  the `otkf/otkf_lg_3.gif` partner logo** (works with plain curl; no og:image).
  Flickr gallery links on those pages are often dead (404/403).
- Fallbacks that are still real art: YouTube still of the dev video, a frame from
  a video release (`ffmpeg -ss 90 -i file.mp4 -frames:v 1`), Wikipedia title screen.
- Compose 600×900 grids from wide covers as blurred fill + contained image + title
  (a plain `ImageOps.fit` crops a 4:3 cover to a sliver).

### 2026-12-06 — Shortcut appids DID survive a Steam restart (verified)
Symptom: after writing `shortcuts.vdf` by hand with `crc32(abs_exe+name)|0x80000000`
ids and copying `grid/<appid>_*.png`, it was unclear whether Steam would rewrite
the ids on exit and orphan the art.
Cause: Steam only rewrites the file on exit; the stored id is what it keeps.
Fix: verified on this machine — 82 shortcuts before/after a start→exit cycle, **0
appids changed**, so assigned ids are stable and grid art matches. Procedure that
worked: `steam -shutdown` → wait for `pgrep -x steam` to be empty → back up vdf →
edit (round-trip serializer byte-identical) → copy art → `setsid steam &` → re-parse
to confirm. Note `/home/peter` vs `/var/home/peter` bit me: existing StartDir values
use `/home/peter`, so match prefixes after normalizing the symlink or shortcuts get
duplicated.

### 2026-12-06 — Steam art id must hash the path AS STORED, not the realpath
Symptom: shortcuts + grid art written, yet the library hero stayed blank.
Cause: appids were computed as `crc32("/var/home/peter/...exe" + name)`, but the
`Exe` written into `shortcuts.vdf` is `/home/peter/...` (symlink). If Steam derives
the asset id from the stored `Exe`, every art lookup missed.
Fix: compute the id from the **exact Exe string stored in the vdf** (strip the
surrounding quotes, keep `/home/peter`), `crc32(exe + AppName) | 0x80000000` as
signed int32, and name art with it. While diagnosing, also write the quoted-string
hash and a `_hero.jpg` duplicate — harmless, and one of them may be the key.
Also: identify a game from its contents before naming it — the "SRB2" zip was
Sealed Room Breeding (RJ131930), not Sonic Robo Blast 2; F95 had the real cover.

### 2026-12-06 — Steam library background: write all four art variants
Symptom: `grid/` held `<signed_appid>_hero.png` for every shortcut, yet the game
page background stayed blank through several restarts.
Cause: not isolated. The background appeared only after the files also existed as
`<unsigned_appid>_hero.png` **and** as `_hero.jpg` (the library had them working in
one earlier session that had those duplicates).
Fix: for each shortcut appid A, write `A` and `A & 0xFFFFFFFF` versions of
`_grid.png`, `_hero.png`, `_icon.png`, plus `_hero.jpg` for both. The extra files are
harmless; removing them has twice made the background disappear again. Also remember
Steam only re-reads `grid/` at startup, so always restart the client after changes.

### 2026-12-06 — Unlocking a Unity **Mono** game via Wine registry PlayerPrefs
Symptom: "unlock everything" in SB Orks Ryona BBC v2.0 (Unity Mono, `Managed/Assembly-CSharp.dll`),
no JSON save anywhere.
Cause: the game keeps progress in `PlayerPrefs` only — on Windows/Wine that is the registry,
under `HKCU\Software\<Company>\<Product>` = `Software\\NymphoKyun\\SB Orks Ryona BBC`.
Keys are stored as `<key>_h<hash>` (Unity's hashed name), e.g. `unlocks_h3223096006`.
Fix: decompile `Assembly-CSharp.dll` (`ilspycmd <dll> -o out`), find the unlock model:
the game checks `unlocks.Contains("<name>,1")` where `unlocks` is one big comma/semicolon string
default `boobs,0;heyes,0;neko,0;nude,0;cls1,0;...`. Write the prefs while the prefix is idle:
1. `pgrep -x wineserver` and check each `/proc/<pid>/environ` `WINEPREFIX` — only edit when no
   wineserver serves this prefix (a wineserver flushes the registry and would erase the edit).
2. Back up `<pfx>/user.reg`.
3. Rewrite the `"unlocks_hNNN"=hex:...` value (UTF-8 bytes, comma-separated hex, trailing `00`)
   with every `<name>,1`; also `"shopPoints_hNNN"=dword:` for currency.
4. Launch the game; it reads PlayerPrefs on start and rewrites the same string on save.
`ilspycmd` came with the dotnet SDK (`~/.dotnet/tools/ilspycmd`). Proton prefix for a non-Steam
shortcut = `compatdata/<unsigned appid>` (here `-1654426202` → `2640541094`).

### 2026-12-06 — Unlocking a Pixel Game Maker MV game (Revenge of Yagiri)
Symptom: "unlock galleries"; saves are `AppData/Local/<game>/save/play_N.json`, but the files
start with `enc` and are not readable JSON.
Cause: PGMMV encrypts saves/resources with Twofish + XOR CBC (fixed IV
`A047E93D230A4C62A744B1A4EE857FBA`, key from `Resources/data/info.json` -> base64 -> bit-shuffle).
Tooling (`pgmm_decrypt`, several gists) handles 16-byte keys; this game ships a **32-byte** key and
every published variant produced garbage on both images and saves — do not sink time into it.
Fix that worked: the developer publishes save data on Ci-en. Article
`ci-en.dlsite.com/creator/10842/article/1847838` has `savedate.zip`; the media URL is
`media.ci-en.jp/private/...` and needs the page's `?px-time=&px-hash=` query or it 403s.
`play_0.json` = stage/boss/gallery unlocked, `play_2.json` = before final boss. Back up
`save/`, copy both in, launch → SelectMode. Engine is Cocos2d-x + JS (`agtk` symbols in player.exe).
