# AprilAire Pinball

An original, indoor-air-quality-themed pinball table for **Visual Pinball X (VPX)**.
Keep the air in the house healthy: upgrade the furnace filter, clean up the air-quality
readings, hit the perfect temperature and humidity, and blast germs with UV light.

It's built as a **beginner-friendly** table. The rules are simple, every feature runs on its own,
and the lights always show what to shoot next.

➡️ **[How to Play](HOW_TO_PLAY.md)**: every feature, mode and bonus explained.

---

## What you need

- A **Windows PC** (64-bit). VPX also has Linux and macOS builds, but this table was made and tested on Windows.
- **Visual Pinball X 10.8** or newer.
- Nothing else. This is an original table, so it needs **no ROMs, no VPinMAME and no B2S backglass**.

## 1. Download and install Visual Pinball X

1. Go to the official releases page: **https://github.com/vpinball/vpinball/releases**
2. Pick the newest **10.8.x** release that is *not* marked "Pre-release".
3. Under **Assets**, download the zip for Windows 64-bit. Its name looks like
   `VPinballX-10.8.x-…-Release-win-x64.zip`.
   Skip any file with **Debug** in its name.
4. Unzip it into a folder of its own, for example `C:\Visual Pinball\`.
5. Run **`VPinballX64.exe`** once to make sure it starts. On first launch, Windows may ask
   to install a Microsoft runtime. Let it.

## 2. Get the table

Download or clone this repository, then copy these two files into a folder you'll keep your tables in,
for example `C:\Visual Pinball\Tables\`:

| File | What it is |
|---|---|
| `AprilAire-{{date}}.vpx` | the table: playfield, toys, lights, sounds and music |
| `AprilAire-{{date}}.vbs` | the table's script: all the rules |

Keep the two files **side by side with the same name**. When VPX opens `AprilAire-{{date}}.vpx`, it
finds `AprilAire-{{date}}.vbs` next to it and uses that script, so you always run the latest rules
from this repo.

## 3. Play

1. Start **`VPinballX64.exe`**.
2. **File → Open**, and choose `AprilAire-{{date}}.vpx`.
3. Press **F5**, or click **Play**.
4. Press **5** to add a coin, then **1** to start a game.

### Default controls

| Key | Action |
|---|---|
| **Left / Right Shift** | left / right flipper. Tapping them also shifts lit lanes. |
| **Enter** | pull and release the plunger |
| **1** | Start. Press it again during player 1's first ball to add players, up to 4. |
| **5** | insert a coin |
| **Z / /** (slash) and **Space** | nudge left / right / forward |
| **Esc** | pause menu, where you can quit |
| **F12** | settings, including the camera ("point of view") |

You can change any key in VPX under **Preferences → Keys**.

### Adjusting the view

If the table looks too steep, too flat or off-centre, press **F12** while playing and go to the
**Point of View** page:
- **Magna-save** keys (**Left/Right Ctrl**) move between lines.
- **Flipper** keys change the value.
- **1** saves.

Your view is saved in `AprilAire-{{date}}.ini` next to the table. Delete that file to go back to the default.

---

## For table builders

### Test mode and cheat keys

Near the top of `AprilAire-{{date}}.vbs`:

```vb
Const TEST_MODE = True
```

With `TEST_MODE = True`, keyboard **cheat keys** fake switch hits, so you can try every
feature without a ball. Examples: **K** puts a ball in the IAQ Monitor kicker, **'** puts a ball in
the UV kicker, **F** cycles the music scenes, and **P** prints every feature's status. The full
list is in the comment block at the top of the script. Each feature prints what it's doing to
VPX's script debugger window.

**Set it to `False` before sharing a build for normal play.** Otherwise a stray key press
starts modes.

### How the script is organised

Every feature is a separate, clearly marked section, written as an explicit **state machine**.
Each one has its own phases, its own documented cheat keys and its own status line. The sections:

- Skill shot
- MERV filter levels
- Air-monitor bumpers and the IAQ Monitor
- Heat/Cool and Humidity
- Heat Blast
- Thermostat/Humidifier selector
- UV
- Zoning multiball
- Feature win lights
- Scoring (one lookup table of point values)
- Game flow (1–4 players, 3 balls)
- Ball save and auto-plunger
- Music

Player progress in every feature is saved and restored ball by ball.

---

*AprilAire and its product names are trademarks of their respective owner. This is a fan-made
table for fun and education. It isn't an official product, and the in-game advice is for play,
not for servicing real equipment.*
