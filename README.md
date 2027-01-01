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
- Nothing else. This is an original table, so it needs **no ROMs and no VPinMAME**. It comes with its own
  backglass and short videos, which are both optional.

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

There are two downloads. Click the one you need, then click the **Download raw file** button (the down arrow) on the page that opens.

| Your system | Download |
|---|---|
| Windows, Mac or Linux | **[AprilAire-for-VPX.zip](AprilAire-for-VPX.zip)** |
| The **Pocket Pinball** app | **[AprilAire-for-Pocket-Pinball.zip](AprilAire-for-Pocket-Pinball.zip)** |
| The **Visual Pinball** app on iPhone, iPad or Android | The Pocket Pinball zip, with `.zip` changed to `.vpxz` |

**On a computer:** unzip it into the folder you keep your tables in. You get one `AprilAire` folder with everything in place,
for example `C:\Visual Pinball\Tables\AprilAire\`.

**In Pocket Pinball:** share the zip into the app. Don't unzip it. If the app shows a plain cover, press and hold it and choose
**Add Own Image** to use a picture of your own.

**To update the table,** unzip the new version over the old folder, and replace the files. Keep the `user` folder that VPX made there: it holds
your high scores. On a Mac, Finder replaces whole folders, so open the new `AprilAire` folder and copy **what's inside it** into the old one.

### What's in the computer zip

| File | What it is | Needed |
|---|---|---|
| `AprilAire.vpx` | the table: playfield, toys, lights, sounds, music and the script with all the rules | always |
| `AprilAire.nix` | the Score View layout: one smooth 640 × 400 screen for the info panel and the scores | VPX 10.9 |
| `AprilAire.FlexDMD/` | the info panel's font, Poppins Bold, as bitmap fonts | VPX 10.9 |
| `AprilAire.directb2s` | the backglass: the Healthy Air System shield and a lamp for each of the six features | optional |
| `pupvideos/` | a PuP-Pack: 17 short videos for the game's big moments | optional, VPX 10.9 |
| `medias/` | the round AprilAire picture for the table menu | optional, VPX 10.9 |

**Keep them together, with these exact names.** The table still plays without the optional ones. If the font folder is missing, it
uses the classic info panel, and the script log says why, on a line starting with `INFO PANEL:`.

The phone zip has no backglass file or video files, because the phone layout has both built into the table. Its `pupvideos/` folder
is almost empty on purpose: without it, Pocket Pinball reports it as missing.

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
| **Screen layout** | **Automatic** picks the layout from the screen's shape. Or choose **Wide (computer)**, **Tall (tablet upright)** or **Phone (upright)**. |
| **Info panel** | **Score View (on top of the table)** or **Classic (under the glass)**. Only shown on VPX 10.9 with the font folder in place. |
| **High scores** | **Keep** or **Clear when this menu closes**, which puts both boards back to their starting scores. To clear them again later, set it back to **Keep** and close the menu first. |

VPX remembers your choices for this table.

The Score View panel needs VPX's **Score View** turned on, which it is by default. If the panel
disappears, check the Score View setting in VPX, or choose **Classic**. In the tall layout, where the
Score View sits on screen is VPX's own setting.

**Where the scores are:** in a strip along the bottom of the Score View panel. With the **Classic** panel
they're in boxes at the top left, below the backglass if there is one. On a phone, the scores and messages
are both on the screen in the built-in backglass.

### The backglass

`AprilAire.directb2s` is drawn by VPX's built-in B2S plugin. Each feature's lamp blinks when you win it and
stays lit for the rest of your game. The shield blinks during Heat Blast and multiball.

VPX's own **Backglass** settings decide whether it shows, on which screen, and how big it is:
- **Two screens or a cabinet:** put the backglass on the second screen.
- **One screen:** show it inside the main window. The top left corner is free for it.

To give this table its own backglass position, put a text file named `AprilAire.ini` next to the table. This
one suits a 1440 × 900 screen:

```ini
[Backglass]
BackglassOutput = 2
BackglassWndX = 8
BackglassWndY = 8
BackglassWidth = 400
BackglassHeight = 225
```

### The videos

`pupvideos/AprilAire/` is a **PuP-Pack**, the usual way for VPX tables to play videos. VPX 10.9's built-in
PinUP plugin plays them over the info panel, in the Score View, for 3 to 6 seconds each. They have no sound of their
own, so the table's music and effects carry on. [How to Play](HOW_TO_PLAY.md#the-videos) lists what starts each one.

- **To play without videos,** move the `pupvideos` folder somewhere else.
- **If no videos play,** check that the folder is next to the table, and that the PinUP and Score View settings are
  turned on in VPX.

On a phone, the **Phone** layout shows the same videos on its built-in backglass. They're flipbooks: pictures stored
inside the table and shown 10 a second. Pocket Pinball can only play video files in its own score window, which covers
the backglass, so the phone layout doesn't use the `.mp4` files.

The videos have been tested on a Mac with VPX 10.9, on one screen, and on a phone in Pocket Pinball.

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
nothing in the **Tall** and **Phone** layouts or on a cabinet, which have their own view.

To fine-tune the camera yourself, press **F12** while playing and go to the **Point of View** page:
- **Magna-save** keys (**Left/Right Ctrl**) move between lines.
- **Flipper** keys change the value.
- **1** saves.

Changes made there are saved in `AprilAire.ini` next to the table. Delete that file to go back to the default.
If you also keep a [backglass position](#the-backglass) in it, delete only the camera lines.

---

## For table builders

### Test mode and cheat keys

Open the table's script in the VPX editor. Near the top:

```vb
Const TEST_MODE = False
Const DEBUG_LOG = False
```

Both are off for normal play. Set `TEST_MODE` to `True` and keyboard **cheat keys** fake switch hits, so you can try every
feature without a ball. Examples: **K** puts a ball in the Vent, **'** puts a ball in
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
- IAQ Monitor bumpers and the Vent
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
- Screen layout (automatic / wide / tall / phone)
- Player views (the V key)
- Info panel, and the info panel on FlexDMD (VPX 10.9)
- Phone scoreboard (the backglass built into the phone layout)
- Backglass (the lamps in `AprilAire.directb2s`)
- Videos (the PuP-Pack in `pupvideos/`, and the flipbooks for phones)
- Phone toy

Player progress in every feature is saved and restored ball by ball.

**Adding a toy or display:** features don't know who is listening. They announce what happened through
`GameEvent`, and the end-of-ball bonus and the phone react to it. To add another listener, give it
its own routine and call it from `GameEvent`. No feature has to change.

**Changing the starting high scores:** they're in `HighScoreSeeds`, in the High scores section. They only
show on a table with no saved scores, or after the boards are cleared.

**Changing a player view:** each view is one line in `ViewDefine`, in the Player views section.

**The backglass lamps:** `BackglassLampOn` decides, from what the game is doing now, whether each lamp is on.
The lamp numbers are listed in that section's header.

**The videos:** to change one, replace its `.mp4` in `pupvideos/AprilAire/Moments/` and set its new length in
`VideosDefine`. To add one, put the file there, then add a line in `VideosDefine` and one in `VideoHear`. They're
1280 × 800. Keep the bottom 80 pixels plain, because the table writes the score there, and end in black.

**The phone's copy of a video** doesn't change with the `.mp4`. It's a set of 384 × 240 JPEG pictures in the table, 10 for
each second, named `film_<video>_00`, `_01` and so on. To change one, import the new pictures and update the video's
line in `VideoReelsDefine`, which says when each picture appears.

**The info panel on FlexDMD:** the info panel section decides every page. On VPX 10.9 the
FlexDMD section draws those pages into the Score View, on top of the table. It's used only when
VPX is 10.9 or newer and every font file is in `AprilAire.FlexDMD/`. Without them, FlexDMD would
crash the player, not just the script. VPX 10.8 crashed with it every time, so it's never used there.
To make the font files again, render Poppins Bold (the font file is in `pupvideos/AprilAire/FONTS/`) as BMFont `.fnt` + `.png` at sizes 16, 20, 24,
28, 40, 48 and 64, named `poppins<size>`.

---

*AprilAire and its product names are trademarks of their respective owner. This is a fan-made
table for fun and education. It isn't an official product, and the in-game advice is for play,
not for servicing real equipment.*
