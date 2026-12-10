> Last updated: December 9, 2026

[🇹🇷 Türkçe](README.md) | **🇬🇧 English**

# 🔔 School Bell System

An **Arduino-powered smart bell system** that automatically manages class periods, breaks, National Anthem ceremonies, and earthquake drills in schools. The program runs from a computer and connects to your existing amplifier/speaker system through the sound card. Bell times are configured easily from a web interface and can also be controlled remotely with an RF remote.

---

## 📋 Table of Contents

1. [How the System Works](#-how-the-system-works)
2. [Requirements](#-requirements)
3. [Installation (Step by Step)](#-installation-step-by-step)
4. [Folder Structure](#-folder-structure)
5. [Starting the Program](#️-starting-the-program)
6. [Web Interface — Tab by Tab](#️-web-interface--tab-by-tab)
7. [Bell Plans (A / B / C)](#-bell-plans-a--b--c)
8. [Amplifier Control](#-amplifier-control)
9. [What Is the Arduino and How Is It Used?](#-what-is-the-arduino-and-how-is-it-used)
10. [Arduino Wiring Diagram](#-arduino-wiring-diagram)
11. [RF Remote Control (Physical)](#-rf-remote-control-physical) — including button assignments
12. [📱 Connecting From a Phone / Mobile Device (Remote Control)](#-connecting-from-a-phone--mobile-device-remote-control)
13. [Sound Files](#-sound-files)
14. [Earthquake Drill Mode](#-earthquake-drill-mode)
15. [Prayer Time Integration](#-prayer-time-integration)
16. [FAQ](#-faq)
17. [Troubleshooting](#-troubleshooting)
18. [Release Notes](#-release-notes)

---

## 🧠 How the System Works

```
[zil-baslat.bat]
       │
       ├──▶ [Python Server] ──▶ serves files and the API over localhost:PORT
       │         │
       │         └──▶ writes the port number to zil-port.txt
       │
       └──▶ [Google Chrome] ──▶ http://localhost:PORT/zil.html
                   │
                   ├── Displays the bell schedule (browser = control panel)
                   ├── Connects to the Arduino over a serial (USB) port
                   ├── Arduino switches the relay → amplifier gets 220V → sound plays
                   └── Arduino receives RF remote signals → forwards them to the browser
```

**In short:** Computer + Python server + Chrome browser + Arduino = a fully automatic bell system.

- **Python server** (`zunucu/sunucu.py`): serves sound files and the API to the browser.
- **Chrome browser**: runs the bell schedule, tracks the clock, plays sound.
- **Arduino Uno**: connected to the browser over USB. Switches the amplifier relay on/off and receives RF remote signals.
- **RF Remote (433 MHz, 4-channel)**: wirelessly triggers the National Anthem, bell, amplifier toggle, and stop-all commands.
- <u>**NOTE:**</u> <span style="color:red"><u>Use a genuine Arduino Uno. Clone-chip Arduino Unos frequently cause serial-port connection issues.</u></span>

---

## 📦 Requirements

### Software

| Software | Version | Where to Download |
|---------|-------|-------------------|
| **Python** | 3.10 or higher | [python.org](https://www.python.org/downloads/) |
| **Google Chrome** | Latest version | [chrome.google.com](https://www.google.com/chrome/) |
| **Arduino IDE** | 2.x | [arduino.cc](https://www.arduino.cc/en/software) |

> ⚠️ Don't forget to check **"Add Python to PATH"** during Python installation!

### Hardware

| Part | Qty | Description |
|-------|------|----------|
| Arduino Uno | 1 | For relay and RF remote control |
| 5V Relay Module (30A) | 1 | Controls the amplifier's 220V supply |
| RF 433MHz 4-Channel Receiver | 1 | Receives remote control signals |
| RF 433MHz 4-Channel Transmitter (remote) | 1 | Manually triggers bell/anthem |
| Bi-color LED (common cathode) | 1 | Amplifier status indicator |
| 100Ω Resistor | 1 | For the green LED |
| 150Ω Resistor | 1 | For the red LED |
| Push Button | 1 | Manual amplifier on/off |
| USB Cable (A-B, Arduino cable) | 1 | Connects the Arduino to the computer |
| Computer (Windows 10/11) | 1 | Runs the system |

---

## 🚀 Installation (Step by Step)

### 1. Download and Place the Files

1. Download all files in this repo (as a ZIP and extract it, **or** `git clone`).
2. Put the extracted `zil/` folder wherever you like, e.g. `C:\ZilSistemi\`
3. The folder should contain:
   - `zil-baslat.bat`
   - `zil.html`
   - the `zunucu/` folder
   - the `zilsesleri/` folder (your mp3 files go here)

### 2. Verify Python Is Installed

Open the Start menu → type `cmd` → press Enter → type:

```
python --version
```

If you see something like `Python 3.x.x`, you're ready. If you get an error, install Python from the link above.

### 3. Upload the Arduino Sketch

1. Open **Arduino IDE**.
2. Open `zil/Arduino/anfi.ino` (`File → Open`). If the Arduino IDE says the file must be inside a folder named `anfi`, click **OK**.
3. Connect the Arduino Uno to the computer via USB.
4. In Arduino IDE, select the COM port the Arduino is connected to from `Tools → Port` (e.g. `COM3`).
5. Select `Arduino Uno` from `Tools → Board`.
6. Click **Upload** (→ arrow icon). Wait until the upload finishes.

### 4. Wire the Arduino into the Circuit

See the [Arduino Wiring Diagram](#-arduino-wiring-diagram) section for the schematic.

### 5. Create a Desktop Shortcut (Optional)

1. Right-click `zil-baslat.bat`.
2. Select `Create shortcut`.
3. Move the shortcut to your desktop.
4. Right-click the shortcut → `Properties → Advanced → Run as administrator` (needed to add a firewall rule).

---

## 📁 Folder Structure

```
zil/
├── zil-baslat.bat          ← Launches the system — DOUBLE-CLICK
├── kisayol-olustur.bat     ← Creates a "Zil Sistemi" desktop shortcut with the bell icon (run once)
├── zil.ico                 ← Shortcut icon (Windows)
├── zil.png                 ← Same icon as PNG (for a Raspberry Pi / Linux desktop shortcut)
├── arduino-usb-fix.bat     ← Permanently fixes Arduino USB issues (run as admin once)
├── zil.html                ← Main control panel (opens in Chrome)
├── zil-port.txt            ← Port used by the server (created automatically)
├── zil-anons-ayar.json     ← Announcement sound settings (saved automatically)
├── zil-ses-ayar.json       ← Bell sound file selections (saved automatically)
├── blacklist.json          ← List of disabled sound files (automatic)
├── zil-ayarlar.json        ← Server-side backup of all settings (automatic)
├── yedek/                  ← Daily copies of zil-ayarlar.json, last 14 days (automatic)
├── log/                    ← All logs (created automatically): zil-sunucu.log + zil-etkinlik.log
│   ├── zil-sunucu.log      ← Server log (automatic; rotates, 1 MB × 3 files)
│   ├── zil-etkinlik.log    ← Browser activity log + JS errors (same rotation)
│
├── Arduino/
│   ├── anfi.ino            ← Arduino code (upload to the board once)
│   ├── devre-semasi.svg    ← Circuit diagram (Turkish)
│   └── circuit-diagram.svg ← Circuit diagram (English)
│
├── zilsesleri/             ← ALL SOUND FILES GO HERE (kumanda_A.mp3 … kumanda_D.mp3: files assigned to the remote from the computer)
│   ├── zil.mp3              ← General bell + default for all bell types
│   ├── zil_tenefus.mp3      ← (optional) custom sound for break/last bell
│   ├── zil_ogrenci.mp3      ← (optional) custom sound for student entry
│   ├── zil_ogretmen.mp3     ← (optional) custom sound for teacher entry
│   ├── zil_toplanma.mp3     ← (optional) custom sound for morning assembly
│   ├── IstiklalMarsi.mp3    ← National Anthem
│   ├── saygi1.mp3           ← Moment of silence (1 minute)
│   ├── saygi2.mp3           ← Moment of silence (2 minutes)
│   ├── depremikaz.mp3       ← Earthquake alert tone
│   ├── siren.mp3            ← Earthquake evacuation siren
│   ├── anons_tenefus.mp3    ← Break-exit announcement (after the bell) (default; included in the package)
│   ├── anons_toplanma.mp3   ← Assembly announcement (after the bell)
│   ├── anons_mars.mp3       ← National Anthem / Ceremony announcement (replaces the assembly announcement on Mondays)
│   ├── anons_ogretmen.mp3   ← Teacher-entry announcement (after the bell)
│   ├── anons_ogrenci.mp3    ← Student-entry announcement (after the bell)
│   └── anons_gunsonu.mp3    ← Last bell / end-of-day announcement
│
├── mp3/                    ← MUSIC FOLDERS: mp3/FolderName/song.mp3 (break music and MP3 bell mode)
│   └── README.txt          ← placeholder (GitHub rejects empty folders); do not delete
│
├── temp/                   ← Temporarily disabled sound files
│
└── zunucu/                 ← Python server files (don't touch)
    ├── sunucu.py
    ├── handler.py
    ├── utils.py
    ├── ezan.py
    ├── zilsesler.py
    ├── app_settings.py      ← settings backup
    ├── kumanda_auth.py      ← phone remote PIN/session
    └── watchdog.py          ← Chrome watchdog
```

---

## ▶️ Starting the Program

1. **Double-click** `zil-baslat.bat` (or its desktop shortcut). To create the desktop shortcut with the bell icon, double-click `kisayol-olustur.bat` once; a **Zil Sistemi** icon appears on the desktop. (`.bat` files cannot have an icon of their own; the icon belongs to the shortcut. If you move the zil folder, run the file again.)
2. You'll briefly see a black console window — this is normal, it stays minimized.
3. Within a few seconds, Chrome opens in full screen and the bell program **automatically comes to the foreground**.
4. Once the program opens, **click anywhere once** — this enables the browser's audio playback permission.

> 💡 To close the program, use the **Shut Down System** button in the top-right of the interface. If you close Chrome directly, the Python server may keep running in the background; it will be closed automatically the next time you start it.

> 🛡️ **Chrome watchdog:** while the program runs, the page sends an "I'm alive" signal to the server about every 5 s. If it stops for 90 s (Chrome crashed/froze), the server reopens kiosk Chrome automatically (at most 5 times per hour). The **Shut Down System** button disables the watchdog; if you close Chrome with Alt+F4 it reopens within about 90 s. To turn the watchdog off completely, define an environment variable named `ZIL_WATCHDOG=0`.

---

## 🖥️ Web Interface — Tab by Tab

### Main Screen (Left Panel)

When you open the program, you'll see a fixed control panel on the left:

- **Clock**: The computer's current time, in large digits.
- **Next Bell**: How many minutes until the next bell.
- **🔔 Bell / 🎖 Anthem / 🤲 Tribute / ⚠️ Alert** buttons: manually play any of these sounds.
- **⏹ Stop**: instantly cuts off any playing sound.
- **🔉 Amp**: shows the amplifier's on/off status and provides manual control.
- **Bell schedule table and date bar**: use the **‹ 📅 date ›** bar above the table to look at another day's bell schedule (previous/next buttons, pick a date from the calendar, **Today** to return). The table automatically shows Plan B/C, a **quiet day** ("No bells on this day") or a **half day** (no bells in the afternoon) for the chosen date. In the calendar, quiet days are red, half days orange, and Plan B/C days carry a purple/orange dot. The preview is **read-only** and does not affect the real bell schedule; clicking a Mon–Sun tab returns to today's view. In the table, the current lesson row is large (with a progress bar) while all other rows are smaller and shorter.

### 🔌 Arduino Tab

Manage amplifier control via Arduino from here. **This is the first tab in Settings** — every time you click **Settings** in the left menu, this tab opens first.

- **🔌 New Port**: click this during first-time setup. Chrome opens a list of USB devices — select the Arduino. The choice is remembered afterward.
- **Pre-Bell Delay**: how many seconds before the bell the amplifier turns on (for amp warm-up time; default 3 s, 0 means no delay). While the amp is off, the bell sound is delayed by this time.
- **Post-Bell Delay**: how many seconds after the bell ends the amplifier turns off.
- **Status indicator**: Green = amp on, Red = amp off.

### 🎛 Remote Control Tab

Choose here what each of the RF remote's **A, B, C, D** buttons does (details: [Changing Button Assignments](#-changing-button-assignments-settings--remote-control)). Defaults match the previous behaviour: A = Anthem, B = Bell, C = Amp on/off, D = Stop.

### 🏫 School / Language Tab

Configure school info and the interface language here.

- **School Name / Province-District**: shown in the top bar.
- **🌐 Dil / Language**: switches the interface between **Turkish** and **English**. Your chosen language is saved permanently in the browser — the program keeps using your last-chosen language even after the program or computer is restarted. If no language has ever been chosen (first launch), the program **always starts in Turkish**, regardless of the computer's/browser's operating-system language.
- **💾 Settings Backup / Restore**: exports ALL settings — school info, bell schedule, quiet-mode calendar, sound settings, prayer/amplifier settings, and more — into a single JSON file (**📤 Export All Settings**), or restores from that file (**📥 Restore From Backup**). Use this when moving to another computer/Raspberry Pi or for disaster recovery. In addition, all `zil*` settings are automatically backed up on the server to `zil-ayarlar.json`, with daily copies kept in the `yedek/` folder (last 14 days).

### 🔔 Bell Planning Tab

This is where you configure bell times. **Plan A / Plan B / Plan C now live in their own sub-tabs** — use the **Ⓐ Plan A · Ⓑ Plan B · Ⓒ Plan C** tabs at the top of the panel to jump straight to a plan's settings (and calendar, where applicable) with one click; only the selected plan's settings are shown at a time, so the three plans no longer blend together on one long page. Whichever plan is actually active is automatically selected whenever you open the panel.

- **Number of lessons**: enter how many lessons occur per day (4–12).
- **Lesson duration**: how many minutes each lesson lasts.
- **Break durations**: chosen from a dropdown in 5-minute steps (break 5–30 min, lunch 15–90 min). In Plan B each break is set individually; in Plan C each group's gap is set separately.
- **First lesson start time**: when the first lesson begins (e.g. 08:00).
- **Lunch break**: set the start and end of the lunch break.
- **Day selection**: Monday–Friday can each be configured separately.
- **Weekend**: check to enable the bell on Saturday/Sunday.
- **Friday Ceremony Mode**: when enabled, a chosen lesson runs shorter every Friday and rows after it are shown as inactive (dimmed) in the schedule, allowing an early exit for the ceremony. **In Plan C** this mode only silences bells and does not shorten lessons.
- **Plan B / Plan C Calendar**: a weekly/date-based calendar that automatically switches to Plan B or Plan C on selected days or one-time dates. When adding a date, tick **Add the whole week** to add the whole week of the chosen day in one go (Mon–Fri; Sat/Sun too if the weekend bell is enabled; past days are skipped).

Fields in Plans A, B and C are **saved and applied the moment they change**; pressing "Apply & Save" is not required. To use a plan, click the card title or assign a day/date in the calendar. The small date under each day tab (Mon–Sun) shows which date that tab represents.

### 🔇 Quiet Mode Tab

Silences **all automatic bells** on selected days, weeks, or months (e.g. holidays, exam weeks).

- Pick a date from the calendar and add it as a **day / week / month** to the quiet-mode list.
- Automatic bells don't ring on quiet-mode days; **manual buttons (🔔 Bell, 🎖 Anthem, etc.) are unaffected** and can still be triggered by hand.
- Records can be removed individually or all at once with **🗑 Delete All**.

### 🔊 Bell Sound Files Tab

- Shows whether sound files are loaded. **Bell sounds are no longer limited to a single shared sound** — Break, Student, Teacher, and Assembly bells can each have their own file (`zil_tenefus.mp3`, `zil_ogrenci.mp3`, `zil_ogretmen.mp3`, `zil_toplanma.mp3`), and the Anthem/Tribute/Earthquake sounds are here too.
- When you pick a file with the 📁 button next to each slot, the selection is saved **instantly and permanently** to the `zilsesleri/` folder — no need to press a "Save" button, and the selection survives a computer restart. (This auto-save only applies while the program runs through the local server, i.e. via `zil-baslat.bat`.)
- **Main volume**: volume of bells and announcements. (Audio output channel selection now lives in the **⏻ Shutdown / Channel** tab.)
- **Anthem volume**: a separate level for the national anthem and the moment of silence.
- **MP3 volume (🎵 MP3)**: the volume of songs is set as a **percentage of the Main volume** (default **70%**): song volume = Main volume × MP3 slider. Songs are usually recorded louder than the bell sounds, so the default sits a little below the Main volume. The slider affects every song played in the playlist, in break music and in MP3 bell mode; when the Main volume changes the song follows proportionally. The **Norm** box next to the slider turns volume normalization on/off (see below).
- **🎚 Volume normalization (Norm):** the perceived loudness of each song is measured once (ITU-R BS.1770 / LUFS method) and stored; while a song plays a loud one is turned down and a quiet one is turned up (at most 3×; because the output limit is 1.0 very quiet songs may hit the ceiling). This reduces the loudness differences between songs; the overall level is set by the MP3 slider. Measuring is done in the background while no sound is playing and no bell is near (today's break songs first); a song not yet measured starts a little quieter and is corrected in a few seconds once the measurement finishes. The smart-clip analysis already does the measurement. Measurements are stored under the `zilMp3Loud` key. To turn it off, untick the **Norm** box.
- Every sound has a ▶ button for a test playback.
- **Post-Bell Announcement Settings**: choose which announcement file plays automatically right after each bell type (Break, Teacher, Student, Assembly, Last Bell). Just pick from the dropdown — the change saves instantly, no "Save" button needed. If *— No announcement —* is selected, only the bell plays, no announcement.

### 🎵 MP3 Bell Tab

Instead of the standard zil.mp3, you can play your own MP3 tracks as the break bell.

1. Create subfolders inside the `mp3/` folder of the program (e.g. `mp3/Pop/`, `mp3/Instrumental/`). Songs placed directly in `mp3/` also work (they appear as the **Genel** folder); nested subfolders are scanned too.
2. Put your MP3 files in that folder. **The program loads `mp3/` automatically on startup** (no need to pick a folder); if you add songs while it is running, press **🔄 Rescan**.
3. Select the folder in this tab and enable the mode. In **Per-day folder selection**, the top tick enables/disables every folder on every day, and the tick in each day's header does it for that day only.

### 🎶 Break Music Tab

All settings for the music that plays after the lesson-end bell live in **Settings → 🎶 Break Music**. The play mode on the home page only affects manual playback.

- **Which breaks play music:** music plays only on breaks whose **play MP3** box is ticked in the edit table (**off by default**; the tab also shows a reminder at the top). It starts after the lesson-end bell and announcement and is cut when the student bell rings; it does not start if the bell coincides with prayer time. The tick is saved immediately; the **↻ apply to all days** button copies it to every day of the week.
- **Play Mode:** **Break** (as long as the break; separate length for lunch), **Timed** (min/sec; at least 1 s — entering 0 min 0 s makes the box snap to 1 s), **Count** (N songs), **Unlimited** (until the student bell) or **🧠 Smart** (N smart clips; a "Clip" length of 0 means automatic: the end point is chosen between **75 and 90 s**, where the section ends or on a bar boundary with a fade-out).
- **Play order:** **Shuffle** or **Sequential**. A song that has played is not repeated until all songs have played; then the list starts over (the song that just played never opens the new round). **The same song stored in different folders** counts as one song (same file name; letter case and extension are ignored). **There is one shared "table" for all folders:** a song that plays drops out of the table whatever the day, and each time the program picks at random from the songs **left in the table** among the day's selected folders. If Friday and the other days share folders, those songs drop out of the shared table too (a song played on Monday is not in the table on Friday). When all songs of today's selection have dropped out, **only those songs** are put back into the table and a new round starts; the progress of other folders is not wiped (with all folders selected this means the whole table refills). The status line at the bottom of the tab shows today's state and how many songs are **left in the table**. **Reset round** refills the whole table. **Reset round** restarts the round by hand.
- **Folders:** **General** (every day plays from the same folders) or **By day**. In By day, the top tick turns every folder on every day on/off and the tick in each day's header does it for that day. **If all folders of a day are turned off, no music plays that day** (a note is written to the log); a day that was never configured uses the General selection. The folders shown ticked on screen are always the ones used for playback. Number boxes (length, count, etc.) are clamped to the allowed range when you leave the box, so the value shown matches the value saved.
- **Saving:** this tab has **no Save button**; every change is written instantly to the browser and to the server backup `zil-ayarlar.json`. After the computer and program are restarted, the settings (and the songs played this round) come back as they were. (The server backup only works when the program is opened through the local server with `zil-baslat.bat`; if `zil.html` is opened by double-click, only the browser storage is used.)

#### 🧠 Smart Clip (break, student and teacher/lesson bell)

In MP3 mode, the **Break Exit**, **Student Entry** and **Teacher Entry (lesson bell)** cards each have their own **🧠 Smart clip** box (and their own **at most** length). The bell whose card is ticked plays a per-song clip instead of the fixed "start at X s / play Y s". All three bells use the same song queue:

1. **Analysis is done ahead of time, during idle moments:** while no sound is playing and the next bell is at least 150 s away (lessons, lunch break, etc.), the program analyzes one song every 30 s in the background — songs next in the queue first. Even though the PC is off at night, the library is ready within one school day. If a song still has no analysis, it is chosen and analyzed when the **bell before it rings** (break, student or teacher bell); if break music is playing, it waits for it to end (at most 5 min). It does not slow the UI or the bell timer (Web Worker).
2. The analysis looks at loudness (energy), beat/tempo and repeated sections (chorus) to find the **most energetic start**, snapped to the **first beat**.
3. The clip is **75–90 s** long (a song shorter than 75 s plays in full). The **at most** length can be set from 20 to 120 s on each card (default 90). It ends when the section ends, otherwise at the cap on a **bar boundary**, with a 2.5–4 s fade-out. It also ends **at least 4 s before the next bell** (e.g. student bell → teacher bell).
4. No AI service is needed; everything runs locally and no internet is required. Results are stored per song (`zilMp3Analiz`), so a song is analyzed only once.
5. **Safety:** if the analysis is not ready, failed, or the song cannot be decoded, the bell plays with the **old fixed settings** (timed / full track) — the bell never fails. Bell types whose box is not ticked are unaffected.
6. The **🧪 Try** button analyzes the next song and plays it like a real student bell; the result (start, length, BPM) appears in the log.
7. **▶ Play continuously / ⏹ Stop:** plays smart clips back-to-back; when a clip ends the next song starts (the next one is prepared in the background). Stop fades the sound out. If another sound (bell, announcement, …) takes over, continuous play ends by itself. Like 🧪 Try it plays through the PC's audio output and does not switch the amplifier relay.
8. Fades follow the audio's own clock rather than timers, so a late file load never makes the sound jump or cut off. The analysis runs in the background with a low CPU share.
9. **Memory-friendly decoding:** the MP3 is decoded in ~20 s chunks, each immediately reduced to a light 22.05 kHz mono array; no audio output device is opened. Peak memory no longer depends on song length (about +105 MB for a 4-minute song; it used to be +226 MB). At most the first 6 minutes are analyzed. If the MP3 frames cannot be parsed, it falls back to the old full decode.
10. **🔄 Pick a different section:** in the Play History table, the 🔄 button next to a song with a saved analysis picks a **different section** for it (it stays ±25 s away from the previous clip; the last 4 rejected ones are remembered). Re-running the same analysis would give the same result, hence this approach. If it fails, the previous clip is kept.

### 🕌 Prayer Times Tab

- Used to stop automatic bells during prayer times (toggled with the **🕌 Active** checkbox).
- **Before / After tolerance (min)**: instead of one shared "± min" tolerance, you can now set the time **before** a prayer and the time **after** a prayer separately (e.g. Before: 2min, After: 2min). Both default to **2 minutes**. A bell is treated as conflicting if it falls between "Before" minutes early and "After" minutes late relative to the prayer time.
- Once you pick a province/district, today's prayer times are fetched automatically. The system isn't tied to a single source — it tries Server Proxy → Diyanet, Diyanet (direct), diyanethaber.com.tr, Habertürk, NTV, and the Aladhan API in sequence, moving to the next source automatically if one fails. Manual time entry is also available.
- **Manual time edits now stick:** if you manually change a single prayer time in the Manual Time Entry boxes (e.g. correcting the Noon time), that value is used for **that day** going forward — even if the app re-fetches times afterward (via the 🕌 Fetch button or the daily auto-fetch), **your manual value is not overwritten**. Any other times you didn't touch keep updating automatically as usual. A manually-edited time is marked with a ✎ icon in the "Today's Prayer Times" list. Use **↺ Reset Today** to clear all of today's manual edits and go back to fully automatic times. (These edits are date-specific — the next day automatically uses freshly fetched times again.)
- While prayer mode is active, a conflicting bell follows the **Conflict Mode** setting: silence / bell only / announcement only / both. The **"⚠️ Bell Could Not Ring!"** toast appears only in modes where the bell itself will not ring (silence, announcement only). The break MP3 playlist is not started on a conflicting break either.
- **Conflict warning in the bell table**: on the main schedule table, if a bell scheduled in a row conflicts with a prayer time, a red warning now appears right under that specific bell (e.g. *"Öğle Ezanı Saati. Ses Kapalı"* / "Noon Prayer Time. Sound Off") — so you can see ahead of time, right from the table, which bell won't ring and why. If more than one bell in the same row conflicts (e.g. Break Exit + Student Bell), each gets its own warning shown separately.

### ⏻ Shutdown / Channel Tab

- **Auto Shutdown**: safely shuts the computer down at a time you specify (an amp-off signal is sent first, then the server issues a `shutdown` command a few seconds later). Only works while the program runs through the local server (`zil-baslat.bat`). It has two modes: **🔁 Bulk Time** — enter one time and every day shuts down at that time (the previous behavior). **📅 By Day** — Monday through Sunday, each day gets its own **active/inactive** checkbox and its own **hour/minute** picker (e.g. 17:00 on weekdays, shutdown off on weekends). The status line ("⏻ Shutdown: 17:00 — active") reflects whichever mode is selected; in By Day mode it shows today's setting.
- **Audio Output Channel**: if the computer has more than one audio output (e.g. HDMI + headphones), choose which one plays sound here, rescan devices with **🔄 Scan**, and make your selection permanent with **💾 Save**.

### 📋 Manifest Tab

Technical information, version history, and system architecture live here. It's a developer reference document and isn't needed for normal use.

---

## 📅 Bell Plans (A / B / C)

The system supports three different bell plans, used when the same day needs two different schedules (e.g. an exam day).

| Plan | When to Use |
|------|----------------------|
| **Plan A** | Normal school day (default) |
| **Plan B** | Short day, exam day, or a special schedule |
| **Plan C** | Block-lesson schedule (lessons are merged in pairs/groups, no bell rings between them) |

You can choose which plan is active for each day from the **Bell & School** tab. Changes save instantly.

Which plan applies to a given day follows a single rule: **manual choice › Plan C date list › Plan B date list › the day's saved plan**. If the weekly Plan B and Plan C calendars fall on the same day, Plan C wins. You can see in advance which plan will run on a future date with the **date bar** on the main page (manual choice applies to today only).

---

## 🔉 Amplifier Control

The system automatically turns the amplifier on before every bell and off after it finishes, so the amp isn't left running continuously, saving energy.

**First-Time Setup:**
1. Connect the Arduino to the computer via USB.
2. Start the bell program.
3. Go to the **Arduino** tab → click **🔌 New Port**.
4. In the dialog that opens, select the Arduino and click **Connect**.
5. If you see "Arduino auto-connected," it worked.

**On Subsequent Startups:** as long as the Arduino is connected, the system recognizes and connects to it automatically — no manual action needed.

### 🛡️ Safety Timeout (Arduino)

So the amp isn't left on if the program crashes, Chrome freezes or the USB link drops, `Arduino/anfi.ino` has a safety timeout:

- If the amp was switched on **by a computer command** and **no command arrives from the computer for 2 minutes**, the relay turns off by itself (`UYARI:HOST_ZAMAN_ASIMI`). While connected, the program sends a status query every 10 s, so this normally never expires. Change the time with the `HOST_ZAMAN_ASIMI_MS` constant.
- If the amp was switched on manually with the **button** (or with the RF remote while the computer is silent), the timeout does not apply.
- If "Amp On" is pressed while the Arduino isn't connected, the interface no longer shows a false "on" state; a warning is written to the activity log.
- For the RF remote fallback to work while the computer is off, power the Arduino from a separate USB adapter.

---

## 🧩 What Is the Arduino and How Is It Used?

The Arduino Uno is the bridge between the bell program (Chrome) and the real world. Sound goes from the computer's audio output to the amplifier; the Arduino produces no sound and does only three things:

1. **Switches the amplifier on and off:** it drives the relay that switches the amp's 220V supply. The program turns the amp on before a bell and off when the sound ends.
2. **Listens to the RF remote:** it forwards key signals from the 433 MHz receiver to the computer (Anthem, Bell, Amp, Stop).
3. **Manual use and safety:** a physical button and a dual-colour LED let you switch the amp by hand; if the program goes silent, the amp turns off by itself (see Safety Timeout).

### Parts and What They Do

| Part | Pin | Purpose |
|------|-----|---------|
| Relay module | D7 (IN) | Switches the amp's 220V line. Active-LOW: pin LOW → amp **ON**, HIGH → **OFF** |
| Button | D4 | Manual amp on/off (other end to GND) |
| Dual-colour LED | D11 (green), D12 (red) | Green = amp on, red = amp off |
| RF receiver (4 channel) | D2, D3, D5, D6 | CH1 Anthem, CH2 Bell, CH3 Amp, CH4 Stop |
| USB cable | — | Serial link to the computer (9600 baud) and power |

### How the Button and LED Work

- At power-up the **red LED** is on and the relay is off (amp off).
- One press of the button toggles the amp: if off it turns on (**green**), if on it turns off (**red**).
- **An amp switched on by hand does not turn off automatically;** remember to switch it off. An amp switched on by a program command turns itself off if the program stays silent for 2 minutes.

### Communication With the Computer

You normally never see these; they matter for troubleshooting and testing. The link is USB serial at 9600 baud.

**Commands (computer → Arduino):**

| Command | What it does | Reply |
|---------|--------------|-------|
| `ANFI_AC` | Turns the amp on (relay pulls in) | `OK:ANFI_ACILDI` |
| `ANFI_KAP` | Turns the amp off | `OK:ANFI_KAPATILDI` |
| `DURUM` | Asks for the status (the program sends it every 10 s while connected) | `DURUM:ACIK` or `DURUM:KAPALI` |
| anything else | — | `HATA:BILINMEYEN_KOMUT:<command>` |

**Messages (Arduino → computer):**

| Message | Meaning |
|---------|---------|
| `ZIL_ARDUINO_HAZIR` | The board started or restarted |
| `OK:ANFI_ACILDI` / `OK:ANFI_KAPATILDI` | Amp state changed (by command, button or timeout) |
| `DURUM:ACIK` / `DURUM:KAPALI` | Reply to `DURUM` |
| `MARS:TETIKLEME` | Remote CH1 — Anthem |
| `ZIL:TETIKLEME` | Remote CH2 — ring bell |
| `ANFI:TOGGLE` | Remote CH3 — amp on/off (while the program is alive) |
| `DUR:TETIKLEME` | Remote CH4 — stop everything |
| `BUTON:MANUEL_TETIKLEME` | The physical button was pressed |
| `ANFI:YEREL_TOGGLE` | CH3 switched the amp on the Arduino while the computer was silent |
| `UYARI:HOST_ZAMAN_ASIMI` | The amp was turned off automatically because no command arrived for 2 minutes |

### First Use and Testing

1. Build the circuit from the diagram below. **Do the first test with the 220V side disconnected;** hearing the relay click is enough.
2. Upload the code to the board (Installation section, step 3).
3. In the Arduino IDE open **Tools → Serial Monitor** (9600 baud, line ending "Newline") and try:
   - `ZIL_ARDUINO_HAZIR` should appear when the board starts.
   - Type `DURUM` → `DURUM:KAPALI`.
   - Type `ANFI_AC` → the relay clicks, the LED turns green, `OK:ANFI_ACILDI` appears. Turn it off with `ANFI_KAP` (an amp switched on by command turns itself off after 2 minutes).
   - Press the button → the LED changes, `BUTON:MANUEL_TETIKLEME` appears.
   - Press the remote's keys → the matching messages appear.
4. **Close** the Serial Monitor (the Serial Monitor and Chrome cannot use the port at the same time), then connect from the **Arduino** tab of the bell program with **New Port**.

> 💡 The Uno restarts every time the serial port is opened, and the relay returns to off during that time (the amp switches off briefly). For the RF remote fallback to work while the computer is off, power the Arduino from a separate USB adapter. To change settings such as the timeout duration, edit `Arduino/anfi.ino` in the IDE and re-upload it to the board.

---

## 🔌 Arduino Wiring Diagram

![Arduino circuit diagram](Arduino/circuit-diagram.svg)

*Diagram: `Arduino/circuit-diagram.svg`. The text diagram below is a short list of the same connections.*

```
Arduino Uno
├── Pin 7  ──── Relay IN (controls amp's 220V)
├── Pin 11 ──[100Ω]──── Green LED + (amp-on indicator)
├── Pin 12 ──[150Ω]──── Red LED + (amp-off indicator)
├── Pin 4  ──── Button (other leg to GND — manual amp on/off)
│
├── Pin 2  ──── RF Receiver CH1-A (National Anthem)
├── Pin 3  ──── RF Receiver CH2-A (Play bell)
├── Pin 5  ──── RF Receiver CH3-A (Amp on/off)
├── Pin 6  ──── RF Receiver CH4-A (Stop everything)
│
├── 5V     ──── Relay VCC
│               RF Receiver VCC (5V or 12V — depends on model)
└── GND    ──── Relay GND, LED(-), Button, RF Receiver all CH-B (COM), LED common cathode
```

**Relay Wiring (Amplifier Side):**
```
220V Mains ──[FUSE]──── Relay COM
                         Relay NO ──── Amp's 220V input
                         (NO-COM short when the amp is switched on)
```

> ⚠️ Always have a **licensed electrician** handle the 220V wiring!

---

## 📡 RF Remote Control (Physical)

Control the system from outside the classroom with a 433 MHz 4-channel RF remote.

| Remote Button | Default Function (changeable) |
|--------------|-----------|
| **A (CH1)** | 🎖 Play National Anthem |
| **B (CH2)** | 🔔 Play bell |
| **C (CH3)** | 🔉 Amp on / off (toggle) |
| **D (CH4)** | ⏹ Stop everything |

> 🎛 The buttons are not fixed: in **Settings → Remote Control** each button can be given a different sound, an MP3 picked from your computer, or another action (see below).

**C (CH3) local fallback:** while the bell program is running, button C only notifies the program, and the program switches the amp. If no command has arrived from the computer for **25 seconds** (program closed/crashed), the Arduino switches the amp on/off itself (`ANFI:YEREL_TOGGLE`). Buttons A, B and D still depend on the computer because the sound comes from it.

**Remote Range:** ~30–50 meters in open areas, ~10–20 meters through walls.

**RF Receiver Wiring:**
- Each channel's **A (NO)** output → the corresponding Arduino pin (2, 3, 5, 6)
- Each channel's **B (COM)** output → Arduino GND
- Since internal pull-up resistors are used, an external resistor is **not needed**

### 🎛 Changing Button Assignments (Settings → Remote Control)

In **Settings → 🎛 Remote Control** each of the four buttons has a drop-down list. A choice is saved **immediately and permanently** (`zilKumandaAtama`, also backed up to `zil-ayarlar.json`). The list contains:

| Option | What it does |
|--------|--------------|
| **Program sounds** — Bell, National Anthem, Tribute 1 min, Tribute 2 min | Plays once |
| **Program sounds** — Earthquake Alert (alarm), Earthquake Evacuation / Siren | Plays for the **repeat count (duration)** you set on the home page |
| **Files in the zilsesleri folder** | Any sound in the folder plays once |
| **💻 Choose an MP3 from this computer…** | Pick any audio file from your computer; it is copied as `zilsesleri/kumanda_A.mp3` (`kumanda_B…` for B/C/D) so it keeps working after a restart |
| **Amplifier on / off** | Toggles the amp (the old C behaviour) |
| **Stop** | Stops everything that is playing (the old D behaviour) |
| **Do nothing** | The button is disabled |

- The **▶ Try** button on each row tests the assignment without touching the remote. **↺ Restore defaults** puts all four buttons back.
- Pressing the playing sound's own button again **pauses / resumes** the bell, anthem or file, and **stops** the alarm or siren. To cut a sound off, a button must be assigned **Stop** (D by default).
- Picking a file from the computer requires the program to be open **on the computer itself** (`localhost`); the limit is 50 MB.
- No Arduino code change is needed: the board still sends the same four messages and the program interprets them as buttons A–D.
- Button C's **local fallback** (the Arduino switches the amp itself when the computer has been silent for 25 s) is independent of the assignment and only applies while the program is not running.

> 💡 This RF remote is a **separate physical device from the phone remote
> below** — it needs no Wi-Fi/network and only works at short range. The two
> don't replace each other; you can use both depending on the situation.

---

## 📱 Connecting From a Phone / Mobile Device (Remote Control)

A teacher or administrator can trigger the bell, the anthem, or a moment of
silence **from a phone's browser** while out in the hallway or the
schoolyard — no app to install, any browser will do.

### How it works — the big picture

```
[Phone — any browser]
         │  Wi-Fi (same local network)
         ▼
http://<computer's-local-IP>:<port>/kumanda
         │
         ▼
[Python server — zunucu/handler.py]
   ├── Is the PIN correct? → issue a session cookie
   ├── Store the button command in memory (POST /api/remote)
         │
         ▼  (the Chrome tab on the school computer polls once a second)
[zil.html — Chrome on the school computer, GET /api/remote-poll]
         │
         ▼
executeRemoteCmd(cmd) → manualPlay() / stopAll()
         │
         ▼
The sound actually plays from the school computer, through the amplifier
```

**Important:** The phone **never plays sound directly**. It only sends a
"play this" command to the school computer; the sound is always played (and
the amp triggered) by the `zil.html` tab on the school computer. Because of
this:

- The program (Chrome tab) on the school computer **must be open and
  running**. If the program is closed, a command sent from the phone has no
  effect.
- The phone only works while it's on **the same local network (same
  Wi-Fi)**. It **cannot connect over the internet** from a different network
  (e.g. mobile data at home) unless port forwarding has been set up — this
  is a local-network feature, not something exposed to the public internet.
- Because the server listens on `0.0.0.0`, it's reachable from any device on
  the network — so `/kumanda` can also be opened from another computer's
  browser, not just a phone. Think of it as "remote control from any browser
  on the network," not a phone-only feature.

### Step by step

**1) Find the address and PIN**

When the program is started (`zil-baslat.bat`), the black console window
that opens shows lines like this:

```
[ZIL] Network : http://192.168.1.10:8765/zil.html
[ZIL] Remote  : http://192.168.1.10:8765/kumanda
[ZIL] Kumanda PIN : 384729  (can be changed via kumanda-pin.json)
```

- `192.168.1.10` and `8765` will differ based on your network and the
  current port.
- **The PIN stays the same across restarts** (it's randomly generated once
  and saved to `kumanda-pin.json`); edit that file directly if you want to
  change it.
- If the console window gets closed, restart the program to see this again
  (or open `kumanda-pin.json` directly).

**2) Connect from the phone**

Make sure the phone is **connected to the school's Wi-Fi**, then go to
`http://192.168.1.10:8765/kumanda` (using your own IP/port) in the browser
— Chrome, Safari, whichever.

**3) Enter the PIN**

A dark-themed, centered "🔒 Bell Remote — Enter PIN" screen appears. Enter
the 6-digit PIN and tap **Log In**. Once the PIN is correct, the session is
remembered for 24 hours — you won't be asked for the PIN again on that same
phone/browser during that time. (It's asked again once the browser data is
cleared or the 24 hours pass.)

**4) Use the remote screen**

Once logged in, five large touch buttons appear:

| Button | Effect |
|---|---|
| 🎖 **National Anthem** | Starts playing the anthem on the school computer |
| 🤲 **Tribute 1min** | Plays the 1-minute moment-of-silence sound |
| 🤲 **Tribute 2min** | Plays the 2-minute moment-of-silence sound |
| 🔔 **Ring Bell** | Plays the manual bell sound |
| ⏹ **STOP** | Immediately stops whatever is currently playing |

A **TR / EN** language toggle is available in the top corner; the choice is
remembered on that phone. After tapping a button, the screen briefly shows
"Sending..." followed by a "✅ ..." or "❌ ..." status message.

**5) What happens on the school computer**

Once the command reaches the `zil.html` tab on the school computer, an
entry is added to the on-screen activity log with a 📡 icon (e.g. "Remote:
..."), and the corresponding sound plays normally through the amplifier. If
the program is still starting up and the sound files haven't fully loaded
yet, the command isn't lost — it's queued and played as soon as the sounds
finish loading.

### Can more than one person use it at the same time?

Yes — the system has no separate user accounts, just a single PIN. Anyone
who knows the PIN (or has an active session in their browser) can use the
remote page. This means multiple administrators/teachers can connect with
the same PIN from different phones; it also means the PIN should be treated
like a shared password that shouldn't be spread outside the school.

### Security note

According to a developer comment in the server code, an **earlier version**
of this feature let **anyone on the network** reach `/kumanda` without a
password. The PIN + session-cookie layer was added later to close that gap.
In the current version, neither the remote buttons nor the `/api/remote`
command are accepted by the server without the correct PIN. Since anyone on
the school's Wi-Fi could theoretically try the `/kumanda` address (the
address itself isn't secret, only PIN-protected), avoid sharing the PIN
outside the school and consider changing it periodically via
`kumanda-pin.json`.

**November 2026 security hardening** (`zunucu/guvenlik.py`):

- **File allowlist:** the server now serves only what the UI needs (`zil*.html`, `svg/`, `locales/`, `zilsesleri/`, `mp3/`, `twemoji.min.js`). `kumanda-pin.json`, `zil-ayarlar.json`, `log/`, `yedek/`, `zunucu/*.py` and `chrome-profil/` can no longer be read over the network.
- **API authentication:** every `/api/*` endpoint (shutdown, exit, sound upload, settings, file move…) works only from **this computer** (the kiosk Chrome) or from a **PIN-authenticated** session. Other devices get `401`.
- **PIN brute-force protection:** 5 wrong attempts from one IP lock that IP for 5 minutes.
- **CORS removed + Host/Origin checks:** other websites cannot call the API; DNS rebinding is blocked.
- **Input validation:** remote commands are whitelisted (`anthem, tribute, tribute2min, bell, stop`); move/restore only works on audio files under `zilsesleri/` and `mp3/`; uploaded file names and the prayer-time `ilce` parameter are validated.
- **Security headers:** `nosniff`, `X-Frame-Options: DENY`, `frame-ancestors 'none'`.
- The Windows firewall rule now only allows connections from the **local subnet** (`remoteip=localsubnet`).

> ⚠️ When upgrading from an older build, **change the PIN** in `kumanda-pin.json` (it used to be readable over the network).

### Common issues (phone remote)

| Symptom | Likely Cause / Fix |
|---|---|
| Phone can't reach the address at all | The phone may be on a different Wi-Fi network or on mobile data; connect to the same network. A firewall on the school computer/network may be blocking the port. |
| I don't know the PIN | The program prints it in the console window (`[ZIL] Kumanda PIN : ...`); if the window is closed, open `kumanda-pin.json`. |
| I tap a button but no sound plays | Make sure the `zil.html` tab on the school computer is open and running — the phone doesn't play the sound, that tab does. Also make sure the browser's audio permission has been enabled once with a click on the computer. |
| "❌ Connection error" shown | The server (Python) may have stopped; check that the program is still running on the school computer. |
| PIN is asked again after 24 hours | This is expected — the session cookie (24h) has expired; just enter the PIN again. |

---

## 🎵 Sound Files

All sound files must be placed in the `zilsesleri/` folder. The system scans this folder and loads the files automatically at startup.

> 💡 **Default sound:** all bell types (Break, Student, Teacher, Assembly) play `zil.mp3` by default. Uploading a custom file is **optional** — pick a different MP3 with 📁 and that bell type plays its own sound while the rest keep using `zil.mp3`. In the settings panel, bell types still using the default (zil.mp3) show in orange; ones with a custom file show in green.

| File Name | Description | Used For |
|-----------|----------|------------------|
| `zil.mp3` | General bell | Manual "🔔 Bell" button, RF remote |
| `zil_tenefus.mp3` | Break/last bell sound | End of lesson, end-of-day bell |
| `zil_ogrenci.mp3` | Student entry bell | End of break (student entry) |
| `zil_ogretmen.mp3` | Teacher entry bell | Start of lesson (teacher entry) |
| `zil_toplanma.mp3` | Morning assembly bell | Assembly time |
| `IstiklalMarsi.mp3` | National Anthem | Ceremony, RF button A |
| `saygi1.mp3` | Moment of silence (1 min) | Before ceremony |
| `saygi2.mp3` | Moment of silence (2 min) | Before ceremony |
| `depremikaz.mp3` | Earthquake alert tone | Earthquake drill |
| `siren.mp3` | Evacuation siren | Earthquake drill |
| `anons_tenefus.mp3` | Break-exit announcement (default; included in the package) | After the bell (Sound → Announcement setting) |
| `anons_toplanma.mp3` | Assembly announcement | After the bell (Sound → Announcement setting) |
| `anons_mars.mp3` | National Anthem / Ceremony announcement | After the assembly bell on Mondays, instead of the assembly announcement; when the Friday ceremony bell coincides with prayer time (Sound → Announcement setting → "National Anthem / Ceremony Announcement") |
| `anons_ogretmen.mp3` | Teacher-entry announcement | After the bell (Sound → Announcement setting) |
| `anons_ogrenci.mp3` | Student-entry announcement | After the bell (Sound → Announcement setting) |
| `anons_gunsonu.mp3` | Last bell / end-of-day announcement | After the bell (Sound → Announcement setting) |

**Adding Your Own Sound File:**
- Must be in MP3 format.
- **Method 1 (recommended):** click the 📁 button next to the relevant slot in the Sound tab and pick the file — the system automatically saves it under the correct name (e.g. `zil_ogrenci.mp3`) to the `zilsesleri/` folder, no extra steps needed.
- **Method 2 (manual):** copy the file yourself into `zilsesleri/` under the exact right name, then restart the program (or refresh the page with F5). The filename must **exactly match** the table above (e.g. `zil_ogrenci.mp3`), or the system won't recognize it.

---

## 🚨 Earthquake Drill Mode

The **⚠️ Alert** and **🚨 Siren** buttons on the main screen are used for earthquake drills.

- **Alert**: repeatedly plays `depremikaz.mp3` (signals the drill has started).
- **Siren (Evacuate)**: plays `siren.mp3` (signals evacuation has started).
- Playback duration and repeat count for both modes are configurable from the interface.
- The **⏹ Stop** button ends the drill instantly at any point.

---

## 🕌 Prayer Time Integration

- Enable the prayer-time feature from the **Bell & School** tab.
- Select your district — daily prayer times are fetched automatically from the Diyanet (Turkish Presidency of Religious Affairs) API.
- The bell doesn't ring during prayer times and resumes the normal schedule once the window ends.
- Without an internet connection, this feature is simply disabled and the program keeps running normally.

---

## ❓ FAQ

**Q: Do I have to start the program manually every day?**
A: Yes, unless you use Windows Task Scheduler to launch `zil-baslat.bat` automatically at a set time each morning. Task Scheduler → Create Task → Trigger: Daily at 07:30 → Action: `zil-baslat.bat`.

**Q: I changed the bell times but nothing happened?**
A: Make sure you pressed **Save**. If you leave the tab without saving, your changes are lost.

**Q: The Arduino is connected but the amp isn't working?**
A: Go to the Arduino tab and check the connection status. If it says "Not connected," reconnect with the **🔌 New Port** button.

**Q: I closed Chrome but it reopened by itself?**
A: That is the Chrome watchdog (see Starting the Program). To close the program use the **Shut Down System** button; Chrome closed with Alt+F4 reopens within about 90 seconds.

**Q: The browser profile was deleted — are my settings gone?**
A: No. All settings are also kept in `zil-ayarlar.json` and restored from it at startup. If the file is damaged, copy the newest daily copy from the `yedek/` folder back as `zil-ayarlar.json`.

**Q: No sound is coming out?**
A: (1) Make sure the computer's volume is turned up. (2) Check that the right audio channel is selected in the Sound tab. (3) Click anywhere in the interface (Chrome requires one click before it allows audio playback).

**Q: I'm getting a "Python not found" error?**
A: Python isn't installed or isn't in the PATH. Download Python from [python.org](https://www.python.org/downloads/) and check **"Add Python to PATH"** during installation.

**Q: Chrome opens but the page doesn't load?**
A: The Python server takes a few seconds to start. Wait 15 seconds. If it still doesn't load, check the BAT window for an error message.

**Q: Can I control it from another computer or phone on the network?**
A: Yes. Go to `http://[server-ip]:[port]/kumanda` (e.g. `http://192.168.1.10:8765/kumanda`) and enter the 6-digit PIN shown in the console window. This works from any device's browser on the same Wi-Fi network, including phones. For full details on where to find the address/PIN and troubleshooting, see [📱 Connecting From a Phone / Mobile Device](#-connecting-from-a-phone--mobile-device-remote-control).

**Q: I set separate sounds for break, student, and teacher bells, but the old bell still plays?**
A: Make sure the filename matches the table exactly (`zil_ogrenci.mp3`, `zil_ogretmen.mp3`, `zil_tenefus.mp3`, `zil_toplanma.mp3`). If you uploaded it via the Sound tab's 📁 button it saves automatically; if you copied it manually into the folder, refresh the page with F5.

**Q: What happens when I click the phone number in the About panel?**
A: It opens a WhatsApp chat (using the WhatsApp desktop app if installed, otherwise WhatsApp Web). If you just want to copy the number, use the 📋 button next to it.

---

## 🔧 Troubleshooting

### A Black Console Window Opens and Closes

Right-click `zil-baslat.bat` → **Run as administrator**. Adding a firewall rule requires elevated permissions.

### "Port Not Found" or the Server Doesn't Start Within 15 Seconds

- Is Python installed? (check with `python --version`)
- Does `zunucu/sunucu.py` exist?
- Antivirus software might be blocking Python. Add an exception for python.exe.

### Amplifier Always Shows "Off" / Won't Turn On by Hand

The amplifier state is decided by the **Arduino's reply**, not by the program: the program sends `ANFI_AC`, and only when the Arduino answers `OK:ANFI_ACILDI` does the screen show "on". Check in this order:

1. **Is the port connected?** In Settings → 🔌 Arduino the USB dot must be green and say "Connected". If you plug the Arduino in for the first time (or the `chrome-profil` folder was deleted), you have to pick it once with **New Port**; after that it connects automatically. If you press the amplifier button on the left while it is not connected, the program now first tries to connect and, failing that, opens the port-picker window.
2. **Did you open the right address?** Web Serial only works on `localhost` (the page opened by `zil-baslat.bat`) and in Chrome/Edge. A page opened by IP address from a phone or another computer cannot reach the Arduino.
3. **Is another program holding the port?** If the Arduino IDE Serial Monitor or another terminal is open, the port is busy; close it and connect again.
4. **Is the Arduino code uploaded?** Upload `Arduino/anfi.ino` to the board (Arduino Uno, 9600 baud). After connecting, the Anfi tab's log line should show **"Arduino ready"**; if the board sends no message within 5 seconds the program writes **"Arduino connected but sent no message"** (most often `anfi.ino` was never uploaded to the board). After uploading, remember to close the Arduino IDE Serial Monitor (9600 baud). If a command gets no reply the program writes **"Arduino did not answer the ANFI_AC command"** after 3 seconds; lines starting with "Arduino: ..." are unexpected messages sent by the board.
5. **Reply received but the relay does not click?** If the screen says "on" and the green LED on the Arduino is lit but the amplifier does not power up, the problem is on the relay side: if your relay module is HIGH-active, change `ROLE_ACIK`/`ROLE_KAPALI` in `anfi.ino`, and check the relay VCC/GND and IN (D7) wires and the amplifier's 220 V connection.
6. **Windows USB power saving:** if the connection drops often, run `arduino-usb-fix.bat` once as administrator.

### COM Port Doesn't Auto-Connect

1. Make sure the Arduino's USB cable is plugged in.
2. Go to the Arduino tab → click **🔌 New Port** → select the Arduino from the list.
3. The Arduino driver might not be installed. Installing the Arduino IDE also installs the drivers.
4. **For USB connection issues:** right-click `arduino-usb-fix.bat` and run it once as **administrator**. It disables Windows' USB power management so the computer no longer puts the Arduino to sleep. If the issue recurs, unplug and replug the Arduino — the program reconnects automatically.

### The Remote Doesn't Play Sound

- **Click anywhere in the interface at least once** after the program opens. Chrome's security policy blocks audio playback until the first click.
- Are the sound files loaded? Check the Sound tab.
- Check what the button is assigned to in **Settings → Remote Control**; the ▶ Try button shows whether the sound plays. If a file picked from the computer was deleted, assign the button again.

### Finding Out Why Something Didn't Happen (Log)

Server output is also written to `log/zil-sunucu.log` in the program folder (it rotates at 1 MB and keeps 3 old files). Look here for the cause of things like Chrome being restarted, settings-save errors or a shutdown command that didn't run.

### The Bell Doesn't Ring

- Make sure the computer's clock is correct.
- Check that the right day plan is selected (Plan A/B/C).
- Confirm the checkbox for that bell's row is checked for that day.
- Verify the sound file is loaded in the Sound tab.

---

## 🆕 Release Notes

**December 9, 2026**
- **Smart clips are longer (75–90 s) and now also cover the break and lesson bells:** smart clips are now **75–90 s** long everywhere (they used to be 20–60 s): the 🧠 Smart mode of break music, manual smart playback on the home page and the bells in MP3 bell mode. In the MP3 Bell Mode settings the **Break Exit** and **Teacher Entry (lesson bell)** cards got a **🧠 Smart clip** box and an **at most** length like the student card; the three cards are independent. Every clip ends at least 4 s before the next bell, and the song for the next MP3 bell is prepared when the bell before it rings. A previously saved "at most 60 s" was moved to 90; the old 20–60 s analyses are invalid, so songs are analyzed once more in idle time (if an analysis is not ready the bell plays with the old fixed settings, it never fails).
- **MP3 volume slider and volume normalization:** a **🎵 MP3** slider (default **70%**, a percentage of the Main volume) was added next to the Main and Anthem sliders in the home-page volume panel; songs can now be adjusted independently of the bell/announcement volume. With **Norm** ticked, the loudness of each song is measured (LUFS) and stored, and while playing a loud song is turned down and a quiet one up. Measuring runs in the background in idle time; a song not yet measured starts a little quiet and is corrected when the measurement finishes. On narrow screens the sliders wrap to the next line.
- **Break music: one shared "table" for all days:** when the round of a day with a different folder selection (like Friday) finished, the whole list was reset and the progress of the other days was wiped too. Now there is a single shared table: a song that plays drops out of it whatever the day, the program picks at random from what is left among the selected folders, and songs in shared folders do not repeat across days. When the songs of today's selection are used up, only those are put back (the progress of other folders is kept). The tab's status line shows "left in the table: x/y". The old saved list keeps working (`zilTenefusCalinan`).
- **Break music repeated a song before the round was over (fixed):** the "already played" list stored a song together with its folder name, so if the same song was in two different folders the program counted them as different songs and the same song could play twice in one series (e.g. clip 1 and clip 3). The song identity is now built from the file name only (extension and letter case ignored): the same song counts once and plays only once per round. Also, when a round ends, the new round no longer starts with the song that just played, so there is no back-to-back repeat. The old saved "played" list keeps working. (If the selected folders hold fewer songs than the series length, e.g. 2 songs for 3 clips, a repeat cannot be avoided; the log says "new round started".)
- **Smart break music played with the amplifier off (fixed):** when the bell and announcement ended, the amplifier's "switch off" timer (the post-bell delay in the Anfi tab) started; while the 🧠 Smart mode analyzed a song (a few seconds) that timer ran out and the amplifier switched off, so the clip played silently. Now the timer is cancelled when the series starts, the amplifier is reopened right before each clip if it is not on (the warm-up time is waited), and when the series ends (or the break time is up) the amplifier switches off after the set delay. If the student bell or STOP cuts the series, that flow manages the amplifier. Manual smart playback on the home page also checks the amplifier before each clip.
- **The amplifier button silently became "manual on" without a connection (fixed):** when the Arduino was not connected or did not answer, pressing the amplifier button on the left left the state "off" while the program internally counted it as "manual on"; so later bells did not open the amplifier either and no warning was shown. Now: if not connected, the button first connects to the saved port and, failing that, opens the port picker; if the Arduino does not answer a command within 3 seconds a clear warning is written to the log and the "manual on" state is undone; unexpected Arduino messages (`HATA:...` etc.) also show in the log. An "Amplifier always shows off" checklist was added to Troubleshooting.
- **Amplifier did not turn on for break music (fixed):** scheduled break music (Break / Timed / Count / Unlimited modes) never sent the amplifier-on command (`ANFI_AC`) when it started; the amplifier had already switched off during the post-bell delay, so on a system with an amplifier the music played silently while the log said "songs played". Now the amplifier is switched on before the music starts, the warm-up time ("pre-bell open time" in the Amplifier tab) is waited, and then the music starts; it does not wait if the amplifier is already on or was turned on by hand, and the music still plays if no board is connected. If the student bell rings during warm-up, the pending music start is cancelled. The 🧠 Smart mode was not covered by this fix; it was fixed in the separate item below.
- **Break Music — day selection now matches playback:** with By-day folder selection, turning off every folder of a day showed "off" on screen but music still played from all folders. Now no music plays that day and the log notes "all folders off". On a day that was never configured while a General selection exists, screen and playback use the same selection (before, the screen showed every folder ticked while the General selection played).
- **Timed mode with 0 min 0 s no longer plays without limit:** a zero length set no auto-stop, so the music waited for the student bell. Playback now enforces at least 1 s, and leaving the number box also snaps 0/0 to 1 s.
- **Number boxes show the value that is saved:** typing an out-of-range value (e.g. 1 for the lunch length) and leaving the box left the box showing 1 while the clamped value (5) was saved; the box now shows the saved value. The "count" box on the home page no longer shifts the target song count while break music is playing.
- **Daily settings backup is taken at the right moment:** `yedek/zil-ayarlar-DAY.json` is now taken **before** the day's first change, so it holds the previous day's last state and a bad change can really be undone (with the November 7 fix the backup was taken after the first save, so it already contained that day's first change).
- **Reminder line added to the Break Music tab:** "Music only plays on breaks whose 🎵 Play MP3 box is ticked in the table (off by default)". The new texts were added to the Turkish/English locale files and the embedded fallback dictionaries.
- **Settings persistence audited:** the Break Music settings (`zilTenefusMuzik`) and the round list (`zilTenefusCalinan`) are written to localStorage and to `zil-ayarlar.json` on every change and restored on startup; a corrupt settings file is recovered from the daily backup.
- **Icon for `zil-baslat`:** a new `zil.ico` (16–256 px) with a bell on a navy background, orange-to-yellow gradient and racing stripes, plus the same icon as `zil.png`. `kisayol-olustur.bat` creates a "Zil Sistemi" desktop shortcut that uses it.
- **The pattern colour on the MP3 panel now shifts through RGB + an on/off box:** the pattern colour slowly cycles through the rainbow, one turn in about 75 seconds. Every 20–45 seconds a random mix of movements joins in: a **wave** in a different colour glides across the pattern (its direction changes each time) and sometimes the pattern **breathes** (brightness slowly rises and falls). Transitions are smooth. If you untick the **🎨 Pattern** box at the bottom right of the panel, the pattern, the animation and the timer stop completely and the panel returns to its plain look; the choice is saved as `zilMp3Desen` and survives a restart. If a weak PC stutters, just untick the box; if Windows "reduce animations" is on, the colour movement stops by itself.
- **Sporty design for the home-page MP3 player panel:** the panel background now has small "MP3" lettering tilted at 60° with an orange-to-yellow gradient and embossed outlines, speed lines and diagonal racing stripes (kept soft in the background; buttons and labels have a dark backing so the text stays readable). The decoration sits entirely in the background (it never blocks clicks); the boxes are semi-transparent so buttons and text stay readable.
- **README:** the Break Music section was rewritten for the new tab; update dates set to December 9, 2026.

**December 3, 2026**
- **Break MP3 tick fixed:** the break "play MP3" tick in the edit table was kept only in memory and never saved; it vanished after a page/program reload and no music played. The tick is now saved immediately. Bell on/off ticks also count as "unsaved changes" and are saved when you leave edit mode. The track queue is now built for multi-folder selections too, and the log explains what to do when no tracks are found.
- **Break music follows the selected mode:** *Break* (break length; separate length for lunch), *Timed* (min/sec), *Count* (N songs; the counter resets every break), *Unlimited* (until the student bell; it used to stop after 15 min) and the new **🧠 Smart** (N smart clips back to back, from the MP3 Bell Mode track list with the "up to … s" setting; no new clip starts within 15 s of the break ending). The student bell cuts the music/clip.
- **↻ Apply to all days:** the button under the break MP3 tick in the edit table applies that break's tick to every day of the week ("play on the 4th break every day").
- **MP3 Bell Mode — per-day folder selection:** a top "All days / all folders" tick (enable/disable everything) and a tick in each day's header (enable/disable that day's folders); a partial selection shows as a half-checked box. If a day is fully disabled, the general folder selection is used for that day.
- **The MP3 folder loads automatically:** on startup the program scans its own `mp3/` folder; there is no need to point it at a folder with 📂 Select Folder, and the list no longer disappears on the next launch (manually picked folders belong to the browser session and were lost on close). Songs placed directly in `mp3/` (**Genel**) and nested subfolders are found; file names with spaces, Turkish letters and `#` play; the list also loads when the program is opened via the LAN IP. Stale folder selections left from a previous session are cleaned up. A new **🔄 Rescan** button finds songs added while the program runs.
- **`mp3/` folder added to the package:** GitHub does not accept empty folders, so it contains an explanatory file (`mp3/README.txt`). Songs go into `mp3/FolderName/` subfolders; the incorrect `zilsesleri/muzik/` path in the README was fixed. The version date in the top bar and About panel is now **December 2026** (Turkish UI: *Aralık 2026*).

**November 22, 2026**
- **Security hardening:** the PIN file, settings, logs and source code can no longer be read over the network; every `/api/*` endpoint now works only from this computer or a PIN-authenticated session; per-IP rate limit on PIN attempts, CORS removed, Host/Origin checks, command and file-path validation added; the firewall rule is limited to the local subnet. See the "Security note" section. **When upgrading, change the PIN in `kumanda-pin.json`.**
- Added the missing `svg/1f39b.svg` and `svg/1f9e0.svg` icons (they returned 404).

**November 14, 2026**
- **Smart clip — memory and audio smoothness:** the analysis now decodes the song in ~20 s chunks instead of loading it fully into memory, and no longer opens a real audio output device (`OfflineAudioContext`). Measured peak memory dropped from ~226 MB to ~105 MB for a 4-minute song and from ~497 MB to ~190 MB for 10 minutes, reducing the risk of stutter / "tunnel-like wobbly sound" while music plays. At most the first 6 minutes are analyzed. The old full decode remains as a fallback.
- **Idle-time pre-analysis:** while no sound is playing and the next bell is ≥150 s away (lessons / lunch break), the library is analyzed in the background, one song every 30 s; no heavy work at the break bell. Break music (`mp3Player`) also counts as "sound playing". Already-analyzed songs are not waited for. When finished, the log reads "analysis ready for N tracks".
- **🔄 Pick a different section (Play History):** replaces a disliked clip with a different section of the same song; the choice is saved and used for later student bells.
- New log/tooltip strings were added to the TR/EN locale files and embedded dictionaries (`verify_i18n.py` is clean). Existing analysis results stay valid; no re-analysis is needed.

**November 11, 2026**
- **Settings → 🎛 Remote Control tab:** each RF remote button (A, B, C, D) can be assigned an action: one of the program sounds (Bell, Anthem, Tribute 1/2 min, Earthquake Alert, Siren — the alarm and siren play for the repeat count set on the home page), any sound in the `zilsesleri/` folder, amplifier on/off, Stop, or nothing. You can also pick **any MP3 from your computer**; it is copied to `zilsesleri/kumanda_A.mp3` (same for B/C/D) so it keeps working after a restart. Defaults match the previous behaviour: A = National Anthem, B = Bell, C = Amplifier on/off, D = Stop. Stored under the `zilKumandaAtama` key and backed up to `zil-ayarlar.json`. Picking a file from the computer requires opening the program on the computer itself (localhost).

**November 8, 2026**
- **Plan picked on the home page now appears in the Plan B/C date lists:** when B or C is chosen for a date on the home page (day tab, plan buttons or previewed date), that date is added to Settings → Bell Planning → Plan B / Plan C → **One-time dates** and removed from the other list. Choosing A removes it from both lists and keeps a date-specific A record so it overrides the weekly B/C ticks. A date added to or removed from a list is likewise no longer shadowed by an earlier manual choice for the same date.
- **Plan B/C hours now take effect immediately:** if you changed a field in Plan B or C and added a date to the calendar without pressing "Apply & Save", the home-page preview showed the "Plan B" badge but the times still came from the old saved settings. Every field in Plans A, B and C is now saved automatically the moment it changes and reflected in all schedules and the preview. The "Apply & Save" buttons remain but are no longer required. (A half-entered time is not applied.)
- **Break and lunch durations are now dropdowns (5-minute steps):** Plan A (break 5–30, lunch 15–90), Plan B (each break individually, plus lunch) and Plan C (each group's gap; 5–30 for a break, 15–120 for lunch). Older values that are not multiples of 5 are not discarded; they appear in the list marked with `●`.
- **Plan choice applies to the previewed date:** while a future date was being previewed on the home page, picking A/B/C used to write to that weekday's *nearest* occurrence, so a plan given to a future date disappeared over time. It now writes to the previewed date. The "Active plan" line on the plan cards also shows which date it applies to.
- **Dates on the day tabs:** each Mon–Sun tab now shows the date it represents (that weekday's nearest occurrence) underneath; hovering shows the full date and plan.
- **Plan B: break boxes refresh instantly when the lesson count or lunch lesson changes** (entered values are kept); the stored value of the break that coincides with lunch is no longer reset.
- **Plan C:** when a new group was added after the last one, the previous last group's gap showed as 10 min on screen but stayed 0 in storage; fixed. The total-time summary now matches the schedule and updates on every change.
- **Resilience to corrupt/old saved data:** a corrupt or old-format Plan B/C calendar or settings record no longer crashes the app on startup; values are validated when loaded. (Previously a bad Plan B calendar record could stop the whole page from loading.)
- **Plan A "Apply" and old data:** a leftover per-day break array (`tenSureArr`) from older saves could override the new break/lunch duration; "Apply" now clears it.
- **"Apply & Save" notice:** if the saved plan is not in effect for that day (e.g. Plan B saved while Plan A is active), a message now says so.
- A full-day bell simulation for Plans A/B/C, the home-page views and startup with corrupt data were verified with automated tests.

**November 7, 2026**
- **A/B/C plan choice is now one-time:** picking A/B/C from a day tab (Mon–Sun), a plan card or the radio used to apply to **every week** of that weekday (e.g. giving Plan B to a future Thursday made all Thursdays B). It now applies only to that day's **next occurrence** (today if it is today). For a weekly repeat use the **"Every week Plan B/C days"** ticks on the Plan B/C tab. Priority: date-specific choice > Plan C date list > Plan B date list > weekly tick.
- **Day tabs now show the upcoming date:** the tab of a day that comes after today shows the plan of that weekday's next date (date lists included).
- **Old weekly assignments cleaned once:** earlier versions accidentally created weekly entries from tab choices; on first start those that disagree with the weekly ticks are reset and written to the Activity log.
- **Adding/removing dates leaves weekly plans alone:** adding, removing or clearing past dates in the Plan B/C date list no longer resets other days' weekly assignments.
- **No accidental plan change from card clicks:** clicking blank space in a plan card used to change that day's plan; now only the card title/radio selects.
- **Settings loss fixed:** if the page was reloaded right after a change (within 0.5 s) the older server copy came back; pending changes are now sent to the server when the page closes.
- **Settings backup fixes (`zil-ayarlar.json`):** the daily backup (`yedek/`) is now really taken **once** a day, on the first save of the day (it used to be overwritten on every save, so a bad change could not be rolled back). If the settings file is corrupted (e.g. power loss), the program moves it aside as `zil-ayarlar.json.bozuk-...` and restores the newest daily backup; before, the next save could overwrite all settings with a single key. Settings restored from the server at startup are no longer written back to it.
- **Nightly refresh removed:** the "reload the page every night at 03:30" safeguard added on Nov 5 was removed; it was pointless because the computer is off at night and the program starts fresh every morning. Daily state (today's plan, bell locks, auto-shutdown flag) is already reset at startup.
- The bell engine was run second-by-second with a fake clock for every day: no repeated, late or missing bells.

**November 6, 2026**
- **Morning assembly announcement plays only in sunny, clear weather:** the option under Settings → 🕌 Prayer / Weather is now **"Play the morning assembly announcement only when the weather is sunny and clear"** (checked by default). It plays only when the weather code is *clear* or *mainly clear* with no precipitation; it is skipped when partly cloudy, cloudy, foggy, rainy or snowy (sub-option: announcement only / bell + announcement). If offline or the data is older than 40 minutes it rings as usual. The Monday Independence March announcement follows the same rule. The "rain" wording below describes the behaviour before this change.

**November 5, 2026**
- **UI freeze / slowdown fixes:** the hidden "Edit" table (about 7,500 options) was redrawn every minute; it is now drawn only while "Edit" is open (the page dropped from ~11,000 to ~2,700 elements). The remote-control poll (`/api/remote-poll`) and heartbeat no longer send a new request before the previous one finishes, and have timeouts. The server closes hung connections after 60 s.
- **Bell button hardened:** a stuck/dead audio object could make the button seem dead; dead audio is now detected and cleared, an unresponsive audio output device falls back to the default after 3 s, and audio that fails to load within 6 s is retried once.
- **All logs in the `log/` folder:** created automatically if missing. `log/zil-sunucu.log` holds the server output, the new `log/zil-etkinlik.log` holds the browser Activity entries and JavaScript errors (each 1 MB × 3 older files).
- **Break announcement:** the new `anons_tenefus.mp3` is included in the package and is the default for "Post-bell Announcement → Break Bell". Choosing "No announcement" is kept.

**November 2, 2026**
- **The Amplifier tab is now "🔌 Arduino" and the first tab in Settings:** the former "🔉 Amplifier" tab on the Settings page is renamed **"🔌 Arduino"** and moved to the very front of the tab row. Clicking **Settings** in the left menu now always opens the Arduino tab first (previously the last-viewed settings tab was remembered). The tab's content (serial port, amp on/off, pre/post-bell delay, auto-shutdown info) is unchanged. The 🔉 **Amp On/Off** button in the left menu works as before.
- The Turkish/English locale files (`locales/`) and the embedded fallback dictionaries were updated with the new tab name; "Amp tab" wording in the README now reads "Arduino tab". The version date in the top header and the About panel is now **November 2026** (Turkish UI: *Kasım 2026*).

**November 1, 2026**
- **Rainy-weather option is on by default:** the **"Do not play the morning assembly announcement when it is raining"** checkbox under Settings → 🕌 Prayer / Weather is now checked on a fresh install (the "When rainy" default is *Skip the announcement only, bell rings*). If you turn it off yourself, your choice is kept. An "off" value that was saved automatically while locating the city, without you touching the box, is switched to on.
- **Prayer / Weather tab in two columns:** on Settings → 🕌 Prayer / Weather, the **Prayer Times** card sits on the left and the **Weather** card on the right, side by side (on wide screens). On narrow screens (about 1180 px and below) the cards stack as before; the top row of the Prayer card and the manual time boxes also wrap automatically as space gets tight.
- **National Anthem / Ceremony announcement is now one announcement:** the formerly separate "Ceremony Announcement" and "Monday anthem announcement" were merged. The single announcement chosen under Settings → **🔊 Bell Sound Files** → *Post-Bell Announcement Settings* → **"🎖 National Anthem / Ceremony Announcement"** is used in two places: (1) on **Monday mornings**, after the assembly bell, instead of the normal assembly announcement; (2) when the **Friday ceremony bell falls on a prayer time** (per the option below). The default file is `zilsesleri/anons_mars.mp3` (included in the package). If "No announcement" is selected, or the file is missing from the folder, the normal assembly announcement plays on Mondays (a warning is logged; it never stays silent). Choices made in the previous version are carried over automatically.
- **Friday Ceremony Mode — prayer-time options:** "If the ceremony bell falls on prayer time" now offers four choices: **Bell only**, **Announcement only** (no bell), **Bell + announcement** (bell first, then the National Anthem / Ceremony announcement) and **Silence**. For the ceremony bell this replaces the general conflict mode of the Prayer Times tab. If no announcement is chosen, the bell rings. **The default is "Bell only".** Old settings "Play the ceremony announcement instead of the bell" and "Use the Prayer tab's conflict mode" also become **Bell only**; deliberate choices (Announcement only, Bell + announcement, Silence) are kept as they are.
- **Rainy mornings:** if **"Do not play the morning assembly announcement when it is raining"** under Settings → 🕌 Prayer / Weather is on, no announcement plays on a rainy morning (any weekday, including the Monday anthem announcement). With **"Skip the announcement only (bell rings)"** the assembly bell still rings; with **"Skip both bell and announcement"** both are skipped.

**October 31, 2026**
- **Ceremony bell on prayer time (selectable):** Bell Planning → Friday Ceremony has a new **"If the ceremony bell falls on prayer time"** option: **Play the ceremony announcement instead of the bell** (default; the bell does not ring, only the announcement plays), **Ring the bell (no announcement)**, or **Use the conflict mode from the Prayer Times tab**. The announcement is chosen in the new **🎖 Ceremony announcement** box in the Sound tab (put the file in `zilsesleri/`); if none is selected the bell rings. A ceremony bell that does not coincide with a prayer time rings as before.
- **Prayer times and weather in one tab:** the Settings tab is now **🕌 Prayer / Weather**. Prayer times and the weather both follow the selected province/district; when it changes, the weather location refreshes automatically (latitude/longitude can optionally be typed by hand). The weather is fetched from Open-Meteo (free, no key) every 10 minutes.
- **Weather in the main-page header:** temperature, condition and district name now appear to the left of the clock (hidden when there is no data).
- **No assembly announcement in rainy weather (selectable, off by default):** with rain, drizzle, showers, snow or a storm the assembly announcement is skipped; the **When it rains** option chooses whether only the announcement or both bell and announcement are skipped. With no internet or data older than 40 minutes the assembly rings as usual.

**October 29, 2026**
- **Date bar on the main page:** added ‹ previous day · 📅 calendar · next day › and a **Today** button above the bell schedule table. The chosen date's schedule is previewed read-only: the Plan B/C, quiet day, half day and (if off) weekend-bell state for that date are shown with a badge and a card. The preview never touches the live bell engine. The calendar popup marks quiet/half days and Plan B/C days by colour.
- **Compact rows:** the current row (with the progress bar) stays the same; all other rows have smaller text and reduced height, so more rows fit on screen.
- **Plan B / Plan C date list:** added an **Add the whole week** option (Mon–Fri; Sat/Sun included if the weekend bell is enabled; past days are not added). Days enter the list individually and can be removed one by one.
- New UI strings were added to the Turkish/English locale files.

**October 8, 2026**
- **Settings backup extended:** all `zil*` settings (plans, calendars, quiet mode, prayer times, amp, MP3 matrix) are also written to `zil-ayarlar.json` on the server; a daily copy goes to the `yedek/` folder (14 days). On startup, keys missing on the server are filled in. The bulky `zilCalmaGecmisi` and `zilMp3ZilQueue` are excluded. (This replaces the October 7 "only 4 settings" note.)
- **Chrome watchdog (`zunucu/watchdog.py`):** the page calls `/api/heartbeat` about every 5 s; if it stops for 90 s, kiosk Chrome is reopened (at most 5 per hour). `/api/exit` and `/api/shutdown` disable the watchdog; `ZIL_WATCHDOG=0` turns it off.
- **Timers:** `zil-baslat.bat` launches Chrome with flags that stop it from slowing timers when in the background or covered.
- **Arduino (`Arduino/anfi.ino`):** a 2-minute safety timeout for an amp switched on by the computer; local amp on/off with RF CH3 while the computer is silent; the relay is no longer briefly triggered at boot. The firmware is now in the package under `Arduino/`; re-upload it to the board.
- **Amp warning:** with the Arduino disconnected, "Amp On" no longer shows a false "on" state; a warning goes to the activity log.
- **Announcement:** `anons_tenefus.mp3` is now included in the package and is the default for the "Break Bell" announcement; choosing "No announcement" and saving is kept (no break announcement).
- **Mother's Day:** the quick button in the date picker now goes to the 2nd Sunday of May; the theme no longer appears by mistake on May 5.
- **Server log:** output is also written to `log/zil-sunucu.log` (1 MB × 3 files).
- **System shutdown:** if the `/api/shutdown` command fails, the server is no longer stopped (a non-Windows fallback was added).
- **i18n:** `verify_i18n.py` also checks that the embedded fallback dictionaries match the locale files; `python3 verify_i18n.py --yaz` regenerates them.

**October 7, 2026**
- **Late ringing of missed bells is now limited:** if the computer resumes from sleep or the program freezes for a long time, the look-back window for missed bells was reduced from 30 minutes to **3 minutes** (`MAX_CATCHUP_MINS`). Older bells are no longer rung late; they are locked and a "bell missed" warning + log entry is shown. If several bells piled up, only the most recent one rings and the earlier ones are skipped with a warning (no back-to-back overlapping).
- **Chrome shutdown fixed:** since the kiosk Chrome profile moved to `chrome-profil/`, the `wmic ... ZilSistemi` match in `zil-baslat.bat` and `/api/exit` no longer found Chrome (old window not closed on restart, Chrome left open on exit). Matching is now done via PowerShell on Chrome's `--user-data-dir` path; `wmic` (absent in newer Windows 11 builds) is no longer used.
- **Python version check:** `zil-baslat.bat` now verifies Python 3.10+ and shows a clear error; `sunucu.py` also prints a clear message and keeps the window open on older Python instead of crashing cryptically.
- **Timer errors are now visible:** the silent `catch` blocks in the bell safety layers (Layer 1/2/3) and the main loop now write to the console and the activity log. Layer 3 (countdown verification) was simplified to use `nextBellEvent` instead of an outdated copy of the logic.
- **Prayer times (bug fix):** the server replied with `times`/`source` but the UI expected `vakitler`/`kaynak`, so fetching through the server counted as a failure. The UI now accepts both. A sanity check was added for times scraped from web pages.
- **Announcement config (bug fix):** the UI's default announcement keys were still the old names (`ogretmen`…), so announcements did not play until the server config finished loading. Keys are now `teacher/student/assembly/lastBell/break`.
- **Robustness:** bell-sound/announcement config and blacklist writes are atomic and locked; sound upload writes to a temp file and swaps it in; request body size is limited before reading; `restore-from-temp` prefers exact name matches and ignores `.origin` files; the firewall rule is refreshed instead of piling up on every start; the NTP warning threshold went from 30 s to 10 s and NTP fractional seconds are used.
- **Language:** hard-coded Turkish strings in log/confirm messages (prayer-conflict message, remote stop, reset confirmations, audio permission, etc.) moved into the locale files; the embedded fallback dictionaries were re-synced with the locale files. The religious-holiday table covers 2026–2030; the program warns if the year falls outside the table.
- **Docs fix:** the server-side backup does not cover 4 settings including the A/B/C plan selection; it only backs up the weekly schedule (row ticks, weekend ticks, manual edits) and school info; other settings live in the browser profile (`chrome-profil/`).

**October 6, 2026**
- **Bell engine and plan system reworked (audit):** all of a day's bells come from a single event list (`listBellEvents`); ringing, locking, "Next Bell" and the table share the same rules. Plan selection comes from one resolver (`_planOfDay`); for today the priority is **manual choice › Plan C date list › Plan B date list › the day's saved plan**. If the weekly Plan B and Plan C calendars overlap, Plan C wins; when its tick is removed the day falls back to the other calendar or to Plan A.
- **Fixes affecting whether a bell rings:**
  - Pause / quiet mode no longer locks the 1st-lesson teacher bell for the whole day; locking is per bell event and only holds a bell whose time has come.
  - Past bells no longer ring one after another after a clock/settings change. A bell inside its ring window is released; the teacher-bell window is capped at 3 min (lowered from 30 min on October 7, 2026).
  - A Plan B/C day no longer starts with Plan A times; the schedule is built once, after the plan/calendar/ceremony settings have loaded.
  - Plan B/C date lists now actually take effect; the calendar check recognises Plan C too.
  - The lesson row's **"Teacher entry"** tick now really controls that bell.
  - No double bell at the day's last lesson: a single "last bell" rings, and the tick is the last lesson's "Lesson End" tick.
  - A scheduled bell no longer cuts off an earthquake alarm (it is skipped, logged and a warning is shown).
  - The Plan B "teacher early" setting is now read according to the day's plan.
- **Settings/state conflicts resolved:**
  - Plan A "Apply" sets up each day with its own plan and no longer overwrites another day's plan; `saveAll` does not persist the day's plan.
  - Plan C row ticks use a `c_` prefix and no longer mix with Plan A/B.
  - Forcing the lesson count up to 10 happens only once, for old-version saves.
  - **Manually edited times are saved and kept after a restart;** the edit is dropped if the lesson settings change.
  - The Friday ceremony rule is applied from a single place (`_ceremonyCut`); row ticks are left untouched and stay as they were when the mode is switched off.
- **Amplifier and sound:**
  - **Amp Pre-Bell Delay** is now applied (default 3 s; 0 is valid). While the amp is off, the bell sound is delayed by this time.
  - A cancel hook was added to the MP3 bell; the amp always switches off after `manualPlay`.
  - The break playlist stops on student and teacher bells.
  - On a prayer-time conflict, the "Bell Could Not Ring" notice appears only in modes where the bell really won't ring; the table warning follows the mode; the playlist doesn't start on a conflicting break.
- **Minor fixes:** the PC no longer shuts down on a virtual (test) clock; the sound-loaded check looks at the real sound key and the "waiting for sound" log is written as a single line; `|| 10` / `|| 30` patterns no longer swallow zero; the teacher-early unit migration was fixed; "Morning Assembly" moved into the locale files.
- **Code structure:** 14 unused functions (109 lines) and 3 unused variables were removed; a CODE MAP was added at the top of the script; every one of the 360 functions has a purpose comment.
- **Deliberate decisions:** the end-of-day announcement after the Friday ceremony does not play (Friday is the last school day of the week). **In Plan C, Friday ceremony mode only silences bells and does not shorten lessons;** shortening still works in Plans A and B. The old `bellOgrT` / `bellD1` ticks in saved data are no longer read; user ticks live on `bellOgretmen`.

**September 7, 2026**
- **README: fully documented the Phone/Mobile Remote Control feature:** the `/kumanda` page, previously mentioned in one sentence in the FAQ, now has its own detailed section — covering where to find the address/PIN, step-by-step usage, a security note (an earlier version had no password; a PIN layer was added later), and common troubleshooting.

**September 1, 2026 (5)**
- **Auto Shutdown: per-day times plus a bulk mode:** Auto Shutdown on the Shutdown/Channel tab now has two modes: **🔁 Bulk Time** (one time applied to every day, as before) and **📅 By Day** (Monday through Sunday, each day has its own active/inactive checkbox and its own hour/minute picker — e.g. 17:00 on weekdays, shutdown off on weekends). Your previously saved single time is carried forward automatically to weekdays and pre-filled into the By Day table; behavior stays unchanged as long as you remain in Bulk Time mode.
- **Moved the Settings Backup/Restore card to the School/Language tab:** the "📤 Export All Settings" / "📥 Restore from Backup" buttons now live at the bottom of the 🏫 School/Language tab, right under the language switcher, instead of the Shutdown/Channel tab.

**September 1, 2026 (4)**
- **Fixed a repeated-word label like "10. Lesson Lesson End":** the top-right "Next Bell" box and the activity log tagged the lesson-end bell by taking the lesson's name ("10. Lesson" — which already contains the word "Lesson") and appending "Lesson End" to it, producing a confusing repetition like "10. Lesson Lesson End". There was nothing wrong with the time itself — 17:25 really is when lesson 10 ends — the issue was purely in the wording. It now reads "10. Lesson **Finished**", without the repetition.

**September 1, 2026 (3)**
- **Made the text in the Quiet Mode list bigger:** the date labels and sub-info (day/week/month · date) lines were too small to read (0.5rem); bumped to readable sizes.
- **National (official) holidays no longer get an "eve" day — the day before now runs as a normal school day with the bell ringing:** removed "Republic Day Eve" from the auto-add list entirely. The eve/half-day concept in Turkey applies only to the two religious holidays (Ramadan/Eid al-Adha); national holidays don't have an equivalent eve.
- **The eve of Ramadan/Eid al-Adha is now a genuine "half day":** previously the eve day was silenced entirely, including the morning. Now the morning runs normally with bells ringing as usual, and only the afternoon (from 12:00 on) is automatically silenced. This required a new quiet-mode entry type ("Half Day — Afternoon") that only activates after noon. **Note:** if you already clicked "🎉 Add Official Holidays" before this update, the old (full-day-silent) eve entries won't update automatically — clear the Quiet Mode list ("🗑 Delete All") and click the button again to regenerate the correct (half-day) entries.

**September 1, 2026 (2)**
- **Fixed the actual root cause of some icons blinking continuously:** the previous fix (see the "September 1, 2026" entry below) only closed the DOM-write-timing gap; the underlying cause was three missing/mismatched SVG files. (1) The **📤 (export) and 📥 (restore)** icon files didn't exist at all in `svg/` — the "Export All Settings" and "Restore from Backup" buttons on the Shutdown/Channel panel were affected. (2) The **🩺 (System Health Check)** icon file was also missing — this is why the Manifest panel's header icon kept blinking non-stop. (3) For **⚠️ and ℹ️**, the twemoji library generates a codepoint with a "-fe0f" suffix, but the files on disk are named without it — these two icons (used in many places throughout the app) had the same problem. In all three cases: missing/mismatched file → browser 404 → icon reverts to the raw emoji character → the background observer notices and tries to convert it to SVG again → same 404 → reverts to raw character again... this loop repeated forever, producing the continuous "blinking". The three missing SVG files were added from twemoji's source repository, the "-fe0f" suffix mismatch was fixed in code, and as a safety net, an icon that fails to load once is now never retried again — preventing this same infinite loop from recurring if a file ever goes missing in the future.
- **The date in the header and About panel now actually stays fixed:** the version-date text in these two spots (`topbarDate`, `infoDate`) was being overwritten every second by the clock/date update function with the computer's **real/simulated current date** — so even after manually typing "September 2026", the screen always showed whatever month the system was actually on, making it look like "the date never changed". These two fields are now independent of the live clock; update the fixed text in the HTML directly to change the version date.

**September 1, 2026**
- **Fixed icon flicker on the Manifest and Prayer Times panels:** both panels built their content by writing raw emoji characters straight into the page, while the conversion to SVG icons happened in the background via a 200ms-debounced observer. As a result, every time either panel refreshed (opening the tab, pressing "🔄 Refresh", or the automatic 30-minute prayer-time update) the raw emoji would flash on screen for a moment before turning into the SVG icon, creating a "blinking" effect. This was already fixed elsewhere for frequently-updated content (the VU meter, the status line, etc.); that same fix has now been applied to the Manifest and Prayer Times panels — icons now appear as SVG immediately, with no flash.

**August 15, 2026 (3)**
- **Bell Planning page: Plan A / B / C are now tabbed:** previously all three plans were stacked on one long page (Plan A, then Plan B's settings + calendar, then Plan C's settings + calendar), and it wasn't obvious to a new visitor that three separate plans even existed. There are now **Ⓐ Plan A / Ⓑ Plan B / Ⓒ Plan C** tabs at the top of the panel — clicking one shows only that plan's settings (and calendar, where applicable). Whichever plan is currently active is automatically selected whenever the panel is opened. The actual plan-selection/apply logic (the radio button on each card, the "Apply & Save" buttons) is unchanged — only the layout was made clearer.

**August 15, 2026 (2)**
- **Prayer tolerance: separate "Before / After" minutes instead of one "± min":** the single tolerance field on the Prayer Times tab was replaced with separate fields for the time **before** and **after** a prayer. The old default (5 min) was widely felt to be too long — both now default to **2 minutes**.
- **Manual time edits now persist:** editing a single prayer time on the Prayer Times tab no longer gets silently reverted by the next automatic fetch. The edit stays fixed for that day (marked with a ✎ icon); only the times you didn't touch keep auto-updating. Use **↺ Reset Today** to go back to fully automatic times if needed.
- **Prayer-conflict warning in the bell table is now per-bell:** previously, if a row had more than one bell (e.g. Break Exit + Student Bell), only the first conflicting one was flagged and others were skipped. Each bell is now checked independently with its own time, so if multiple bells in the same row conflict, each gets its own red warning (including the student bell).

**August 15, 2026**
- **Fixed a language-selection bug (Raspberry Pi / English operating systems):** the program now **always starts in Turkish** on first launch. Previously, if the user had never picked a language, the program looked at the computer's/browser's operating-system language (`navigator.language`); on devices with an English OS (e.g. some Raspberry Pi setups) this made the program open directly in English without ever showing Turkish. That fallback has been removed entirely. A language the user **manually selected** is still remembered exactly as before — it's kept even after the program or computer restarts; only the incorrect OS-language fallback used when no choice had ever been made was fixed.
- **Added a prayer-conflict warning to the bell table:** on the main schedule table, when Prayer mode is active and a row's bell time conflicts with a prayer time (± tolerance), that row's **Notes** column now shows a red warning (e.g. *"Öğle Ezanı Saati. Ses Kapalı"* / "Noon Prayer Time. Sound Off"). Previously this conflict was only visible at the moment the bell was due to ring (via a toast notification); now it can be spotted ahead of time directly in the table. Only bells that are actually enabled (and would otherwise ring) are checked — disabled bells don't trigger a warning.

**August 1, 2026**
- **Fixed a permanent settings-loss issue:** the kiosk Chrome profile is now kept inside the program folder (`chrome-profil/`) instead of `%TEMP%` — some computers periodically clear the TEMP folder, which used to wipe localStorage (and therefore all settings).
- **Added a server-side settings backup:** the weekly bell schedule (row ticks, weekend bell ticks, manual edits) and school info (see the October 7, 2026 note) are now also written to `zil-ayarlar.json` via `zunucu/app_settings.py`. On every startup, the program reads this file first and writes it back into localStorage — so settings survive even if the browser profile is wiped entirely. New endpoints: `GET/POST /api/app-settings`.
- Confirmed that weekend bell checkboxes (Saturday/Sunday) are disabled by default.
- Removed the static "Last updated" line on the Manifest page (it needed manual updates and kept going stale). Fixed a few missing/incorrect lines: `zil-start.bat` → `zil-baslat.bat`, added the new `/api/app-settings` endpoints and the `zilAccordionView` localStorage key.
- Removed the unused, outdated root-level `en.json`/`tr.json` files — the app only ever used `locales/en.json` and `locales/tr.json`; the old files were a confusing duplicate missing 385 keys.

**July 1, 2026**
- **Plan C — Block Lessons** completely redesigned. The old "cut point" logic is replaced by a **group-based structure**: each group is defined as a Block Lesson or a Single Lesson, with how many lessons to merge, their duration, and the following gap (break/lunch) each configurable separately. Lessons within a block group are merged with no bell between them.
- **↺ Reset button:** the `↺ Default` button in the tab bar and the `↺ Reset` button in the toolbar were merged into a **single Reset button**. Pressing Reset now returns every day of the week to Plan A (previously `_gunPlanlar` wasn't reset, so days on Plan B/C didn't revert to A — fixed).
- **USB Arduino connection hardened:** added `arduino-usb-fix.bat` (disables USB Selective Suspend). Added `port.forget()` support in the Web Serial API — when the Arduino is unplugged and replugged, the browser cache is cleared and it reconnects. The port is now closed properly on `beforeunload`. USB `connect`/`disconnect` events are now listened for.
- The **Sound tab** was renamed to "Bell Sound Files".
- **About panel:** added a WhatsApp icon next to the phone number; clicking the icon opens WhatsApp Web (the number itself is no longer clickable, only the icon).
- Removed the version history from the Manifest page.

**June 20, 2026**
- Sound/announcement files selected from the Sound tab are now saved **automatically and permanently** — no need to press "Save" or reselect them; the setting survives a full restart.
- **Default bell sound (fallback):** if no custom file is uploaded for Break, Student, Teacher, or Assembly bells, they now automatically play the general `zil.mp3` — previously these bells stayed completely silent without a dedicated file; this is now fixed. In the settings panel, bell types running on the default sound show in orange, ones with a custom file show in green.
- The VU meter animation was rewritten so it no longer jitters the volume sliders next to it.
- The phone number in the About panel now opens a WhatsApp chat directly when clicked.

**June 16, 2026**
- Bell sounds were split apart: Break, Student, Teacher, and Assembly bells can now each use their own sound file (`zil_tenefus.mp3`, `zil_ogrenci.mp3`, `zil_ogretmen.mp3`, `zil_toplanma.mp3`). The old single `zil.mp3` is now used only for the manual button/RF remote.
- Added a new announcement for the break-exit bell (`anons_tenefus.mp3`).

---

## 👨‍💻 Developer Info

- **Design:** Mustafa Necati BOZOK
- **Coding:** Claude (Anthropic)
- **License:** Free for educational use
- **Last Updated:** December 9, 2026

---

*This README is written so that someone who has never seen the system before can follow every step and complete the installation.*
