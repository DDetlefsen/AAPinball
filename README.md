# AprilAire Pinball

An original, indoor-air-quality-themed pinball table for **Visual Pinball X (VPX)**.
Keep the air in the house healthy: upgrade the furnace filter, clean up the air-quality
readings, hit the perfect temperature and humidity, and blast germs with UV light.

It's built as a **beginner-friendly** table. Every player can choose **Easy** or **Hard** rules,
every feature runs on its own, and the lights and the info panel always show what to shoot next.

➡️ **[How to Play](HOW_TO_PLAY.md)**: every feature, mode and bonus explained.

---

## What you need

- **Visual Pinball X 10.8** or newer, on Windows, macOS, Linux or iPad.
- **VPX 10.9 or newer is recommended.** It draws the info panel on top of the table, using
  VPX's built-in FlexDMD plugin. On 10.8 the table plays the same, with the classic info panel.
- Nothing else. This is an original table, so it needs **no ROMs, no VPinMAME and no B2S backglass**.

## 1. Download and install Visual Pinball X

Go to the official releases page: **https://github.com/vpinball/vpinball/releases**

**VPX 10.9 (recommended).** Pick the newest 10.9 release. As of December 22, 2026 that is the
**10.9.0 Release Candidate**, which GitHub still marks "Pre-release". Under **Assets**, download the file for your system:

| System | File name ends in | Then |
|---|---|---|
| Windows | `windows-x64-Release.zip` | Unzip it into a folder of its own, for example `C:\Visual Pinball\` |
| Mac, Apple silicon | `macos-arm64-Release.dmg` | Open it and drag VPX to Applications |
| Mac, Intel | `macos-x64-Release.dmg` | Open it and drag VPX to Applications |
| Linux | `linux-x64-Release.tar.gz` | Unpack it into a folder of its own |
| iPhone, iPad, Android | | Install **Visual Pinball** from the App Store or Google Play |

On Windows, skip the files with **Legacy** in their name. They're for people who still want the old Windows editor.

**VPX 10.8 (the last stable release).** On that release's page, Windows players can download
`VPX8setup.exe`, the installer. The table plays the same, with the classic info panel.

Start VPX once to make sure it runs before you add the table.

## 2. Get the table

Download or clone this repository, then copy **all of these** into a folder you keep your tables in,
for example `C:\Visual Pinball\Tables\AprilAire\`:

| File | What it is | Needed |
|---|---|---|
| `AprilAire.vpx` | the table: playfield, toys, lights, sounds, music and the script with all the rules | always |
| `AprilAire.nix` | the Score View layout: one smooth 640 × 400 screen for the info panel | VPX 10.9 |
| `AprilAire.FlexDMD/` | the info panel's font, Poppins Bold, as bitmap fonts (`poppins16` … `poppins64`, a `.fnt` and a `.png` each) | VPX 10.9 |
| `medias/` | the round AprilAire picture for the table menu, `(Wheel) AprilAire.png` | optional, VPX 10.9 |

**Keep them side by side, with these exact names.** The table looks for `AprilAire.FlexDMD/` and
`AprilAire.nix` next to `AprilAire.vpx`, and VPX's table menu looks for `medias/` there.

- If the font folder is missing, the table doesn't crash: it falls back to the classic info panel.
  The script log says why, on a line starting with `INFO PANEL:`.
- If `medias/` is missing, the table menu shows a plain blue circle with the table's name. Nothing else changes.
- Copy **everything in the list**, not just the `.vpx`. Importing only the table (for example on iPad)
  also gives you the classic panel. For a phone or tablet, put the files in a folder, zip it, change
  `.zip` to `.vpxz`, and import that one file.
- `images/Poppins-Bold.ttf` in this repository is the source font. The table already has it built in, so you
  don't need to copy it.

## 3. Play

1. Start VPX and open the table:
   - **VPX 10.9** opens on its table menu. The first time, set **Settings → Frontend Settings → Table
     Folders** to the folder you keep your tables in. Then use the flipper keys to move to
     **AprilAire** and press **Enter**. If a menu opens, choose to play the table.
   - **VPX 10.8** on Windows opens on its editor. Choose **File → Open**, pick `AprilAire.vpx`, and press **F5**.
2. Press **5** to add a coin, then **1** to start a game.
3. Before your first ball reaches the top lanes, **hold the left flipper and tap the right one** to
   switch between **Easy** and **Hard**.

### Default controls

| Key | Action |
|---|---|
| **Left / Right Shift** | left / right flipper. Tapping them also shifts lit lanes, and chooses letters for a high score name. |
| **Hold Left Shift + tap Right Shift** | switch Easy / Hard, before your first ball reaches the top lanes |
| **Enter** | pull and release the plunger |
| **1** | Start. Press it again during player 1's first ball to add players, up to 4. It also picks each letter of a high score name. |
| **V** | next player view: 8 camera angles, any time, even with the ball in play |
| **5** | insert a coin |
| **Z / /** (slash) and **Space** | nudge left / right / forward |
| **Esc** | pause menu, where you can quit |
| **F12** | the in-game menu: table options and the camera ("point of view") |

You can change any key: on VPX 10.9 press **F12** and open **Input Settings**; on 10.8 use **Preferences → Keys** in the editor.

### Table options

Press **F12** while playing and open the **Table Options** page:

| Option | Choices |
|---|---|
| **Screen shape** | **Wide** (a computer screen) or **Tall** (an iPad or phone held upright) |
| **Info panel** | **Score View (on top of the table)** or **Classic (under the glass)**. Only shown on VPX 10.9 with the font folder in place. |
| **High scores** | **Keep** or **Clear when this menu closes**, which puts both boards back to their starting scores. To clear them again later, set it back to **Keep** and close the menu first. |

VPX remembers your choices for this table.

The Score View panel needs VPX's **Score View** turned on, which it is by default. If the panel
disappears, check the Score View setting in VPX, or choose **Classic**. In the tall layout, where the
Score View sits on screen is VPX's own setting.

### High scores

The table keeps a top 5 for Easy and a top 5 for Hard. [How to Play](HOW_TO_PLAY.md#high-scores)
explains how to enter a name.

VPX saves them in `user/VPReg.ini`, next to the table you're playing, along with your free games and
player view:
- **Updating the table:** replace the table files but keep the `user` folder, and your scores stay.
- **Sharing the table:** leave the `user` folder out, or your scores go with it.
- **Two copies of the table** in different folders keep separate scores.

### Changing the view

Press **V** to step through 8 camera views, from almost straight down to just above the flippers.
The table remembers your choice. They're listed in [How to Play](HOW_TO_PLAY.md#player-views). V does
nothing in the **Tall** screen shape or on a cabinet, which have their own view.

To fine-tune the camera yourself, press **F12** while playing and go to the **Point of View** page:
- **Magna-save** keys (**Left/Right Ctrl**) move between lines.
- **Flipper** keys change the value.
- **1** saves.

Changes made there are saved in `AprilAire.ini` next to the table. Delete that file to go back to the default.

---

## For table builders

### Test mode and cheat keys

Open the table's script in the VPX editor. Near the top:

```vb
Const TEST_MODE = False
Const DEBUG_LOG = False
```

Both are off for normal play. Set `TEST_MODE` to `True` and keyboard **cheat keys** fake switch hits, so you can try every
feature without a ball. Examples: **K** puts a ball in the IAQ Monitor kicker, **'** puts a ball in
the UV kicker, **/** picks the next UV Mystery award, **,** ends the ball (and shows the bonus),
**Backspace** starts a ball search, **F** cycles the music scenes, and **P** prints every feature's
status. The full list is in the comment block at the top of the script.

Set `DEBUG_LOG` to `True` as well and each feature prints what it's doing to VPX's script debugger
window. Real problems, such as a missing part, are always printed.

**Set both back to `False` before sharing a build for normal play.** Otherwise a stray key press
starts modes. Scores made in test mode are never kept on the high score boards.

### How the script is organised

Every feature is a separate, clearly marked section, written as an explicit **state machine**: named
states, one place where the state changes, and a state table in the section's header. Comments say
**why** the code does what it does. The sections:

- Play mode (Easy / Hard, per player)
- Skill shot and top lanes
- MERV filter levels
- Air-monitor bumpers and the IAQ Monitor
- Heat/Cool and Humidity
- Heat Blast
- Thermostat/Humidifier selector
- UV, the UV ladder and the UV Mystery
- Zoning lock and multiball
- Feature win lights
- Game events (tells the bonus and the phone what just happened)
- Scoring (one lookup table of point values)
- End-of-ball bonus (the Healthy Air Report)
- Match
- High scores (the boards and name entry)
- Game flow (1–4 players, 3 balls)
- Ball save and auto-plunger
- Ball search
- Music, GI moods and attract light shows
- Screen layout (wide / tall)
- Player views (the V key)
- Info panel, and the info panel on FlexDMD (VPX 10.9)
- Phone toy

Player progress in every feature is saved and restored ball by ball.

**Adding a toy or display:** features don't know who is listening. They announce what happened through
`GameEvent`, and the end-of-ball bonus and the phone react to it. To add another listener, give it
its own routine and call it from `GameEvent`. No feature has to change.

**Changing the starting high scores:** they're in `HighScoreSeeds`, in the High scores section. They only
show on a table with no saved scores, or after the boards are cleared.

**Changing a player view:** each view is one line in `ViewDefine`, in the Player views section.

**The info panel on FlexDMD:** the info panel section decides every page. On VPX 10.9 the
FlexDMD section draws those pages into the Score View, on top of the table. It's used only when
VPX is 10.9 or newer and every font file is in `AprilAire.FlexDMD/`. Without them, FlexDMD would
crash the player, not just the script. VPX 10.8 crashed with it every time, so it's never used there.
To make the font files again, render Poppins Bold as BMFont `.fnt` + `.png` at sizes 16, 20, 24,
28, 40, 48 and 64, named `poppins<size>`.

---

*AprilAire and its product names are trademarks of their respective owner. This is a fan-made
table for fun and education. It isn't an official product, and the in-game advice is for play,
not for servicing real equipment.*
