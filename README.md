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

1. Go to the official releases page: **https://github.com/vpinball/vpinball/releases**
2. Pick the newest release for your computer. 10.9 builds may still be marked "Pre-release"; 10.8.x is the last stable one.
3. Under **Assets**, download the file for your system. On Windows its name looks like
   `VPinballX-10.x.x-…-Release-win-x64.zip`.
   Skip any file with **Debug** in its name.
4. Unzip it into a folder of its own, for example `C:\Visual Pinball\`.
5. Start VPX once to make sure it runs. On first launch, Windows may ask
   to install a Microsoft runtime. Let it.

## 2. Get the table

Download or clone this repository, then copy **all of these** into a folder you keep your tables in,
for example `C:\Visual Pinball\Tables\AprilAire\`:

| File | What it is | Needed |
|---|---|---|
| `AprilAire.vpx` | the table: playfield, toys, lights, sounds, music and the script with all the rules | always |
| `AprilAire.nix` | the Score View layout: one smooth 640 × 400 screen for the info panel | VPX 10.9 |
| `AprilAire.FlexDMD/` | the info panel's font, Poppins Bold, as bitmap fonts (`poppins16` … `poppins64`, a `.fnt` and a `.png` each) | VPX 10.9 |

**Keep them side by side, with these exact names.** The table looks for `AprilAire.FlexDMD/` and
`AprilAire.nix` next to `AprilAire.vpx`.

- If the font folder is missing, the table doesn't crash: it falls back to the classic info panel.
  The script log says why, on a line starting with `INFO PANEL:`.
- Copy the **whole folder**, not just the `.vpx`. Importing only the table (for example on iPad)
  also gives you the classic panel.
- `images/Poppins-Bold.ttf` in this repository is the source font. The table already has it built in, so you
  don't need to copy it.

## 3. Play

1. Start VPX.
2. **File → Open**, and choose `AprilAire.vpx`.
3. Press **F5**, or click **Play**.
4. Press **5** to add a coin, then **1** to start a game.
5. Before your first ball reaches the top lanes, **hold the left flipper and tap the right one** to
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

You can change any key in VPX under **Preferences → Keys**.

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
