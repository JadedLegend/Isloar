# Crucible

Isloar is just the folder. Crucible is a working title.

## Play Datura Street

Open [Crucible.exe](build/hollowmere-return/Crucible.exe) on Windows or [Crucible.apk](build/hollowmere-return/Crucible.apk) on Android. You begin at home in the residential lane. Cross the street and talk to Mina at the minimart to start the delivery book quest. Check the streetlamp after bringing back her book. Len can help you investigate the lamp's service room. Bring the note back to him, then walk to the lamp together. You'll reach level 9 when you read the repair tag with him. You can invite Len or keep traveling solo.

You can plant at home or visit the drainage common from the library along the way. Repairs and the drainage choice show up around the street when you return.

After Len’s offer, take the signed **Hollowmere trail** past the minimart. **Return to Datura Street** is at the valley road and at the marked ridge tower. Water you send to the mill brings flour to Mina. Water you send to the grove brings saplings to the trailhead. Repairing both brings both.

On Windows, use WASD or the arrows to walk and E, F, or R to choose the on-screen actions. On Android, drag on the left and tap the actions on the right. After inviting Len, use Tab or the leader button to switch. The garden keeps growing between visits. Your actions save locally, and the next launch starts at home.

## Earlier Reedbank and Hollowmere playtest

Choose **Open Reedbank playtest** from the porch in Datura Street. You can head home from the Hollowmere road. At a first visit to Reedbank, signal the bridge, make a choice at the sluice, and try Mara's practice post. The post teaches Strike, Guard, and Riposte in sequence. The amber warning signals when to guard. Rest at the far gate to save and open the way.

- On Windows, move with WASD or the arrows. Use E, F, and R for visible actions, or click a button. Tab changes leaders once you have a companion.
- On Android, drag the thumbstick on the left and tap action buttons on the right. When you have a companion, tap the leader button to switch.
- If your saved game starts at the open gate, choose **Replay solo starter** to try the new opening in a separate save. **Return to main journey** at the replay gate opens your regular save again. Relaunching the game also opens the regular save.

Walk through the opened gate or choose **Enter Hollowmere** to keep exploring. Survey the mill race and the grove basin before making a choice at the river regulator. The grove raises a second bridge, and the mill gets its grain wheel working. Bring a recovered pin back to the regulator if you want to supply both. At the ridge tower, study the restored current and choose **Look into the Possible**. You can walk back to the mill and nursery to see where your choice might lead. **Return to the Present** takes you back to the saved tower.

Ivo can join near the grove at level 3. Camp saves and shows individual progress. After surveying both outlets, you can send an available companion to repeat the route. They choose where to start based on what they care about and what they have seen.

You can take the other choice at the valley road, **Visit the tower trial**, for combat practice. The practice party is separate from the travelers in your campaign. Start any of the four trials or replay them freely. Click or tap an enemy to focus it. On Windows use Q, E, and R for your role's abilities, Space to pause and issue orders, F to order the Arcanist to interrupt, and 1–4 if you want to switch characters. The on-screen buttons provide the same controls on Android. Use the combat panel's **Reedbank** button to go back to your saved journey.

Open **Tactics / Why?** (T on Windows) to edit a companion. Rules run from top to bottom. The first rule that can act takes priority. The Focus reserve protects energy from automatic use, and you can spend it yourself with a direct order. Change equipment between trials. The editor shows the last ability and why the companion used it. **Save and close** saves the party's setups and your optional note. The tower also remembers which trials you cleared and suggests the next one when you return.


- [Interaction and style references](docs/design/interaction-reference-notes.md) records the MMO comparison and the current playtest changes.
- [Exploration feel](exploration/exploration.tres) holds shared walk speed, acceleration, braking, turn rate, and camera settings.
- [Living design foundation](docs/design/README.md) separates player priorities, experiments and open questions.
- [First playable](docs/sources/PLAN.md) defines the prototype.
- [Manus concept](docs/sources/Party%20RPG%20concept%20and%20development%20spec.md) preserves the longer arc.
- [Movement test](docs/superpowers/plans/2026-12-17-movement.md) is the first experiment, not combat or campaign progression.

Local environment: standalone Godot 4.4.1 in `%LOCALAPPDATA%\Programs\Godot\4.4.1`, matching Windows x64 and Android templates, Java 17, SDK build tools 36.0.0. For Android enable `rendering/textures/vram_compression/import_etc2_astc` and supply a project icon. For Windows disable `application/modify_resources` unless rcedit is configured. Keep generated builds outside the source tree or under `build/`.

## Last Ferry · separate solo study

Open `build/LastFerry.exe` or run [the scene](ferry/present.tscn) with F6 in Godot. Walk between the two teal posts with WASD or arrows, press E or Space, then cross when the bridge lowers. Android: `build/LastFerry.apk` (separate debug app); drag on the left and tap the right. The east bank is the end of this study. Restart to reset. No save, fights or party selection.

Run `& $g --headless -s tests/ferry.gd` with the Godot path below. `./ferry/package.ps1` stages a separate project in a fresh temporary directory and exports both builds without changing the arena startup scene. [Design notes and screenshot](docs/design/README.md).

## Play the movement prototype

Double-click `build/Crucible.exe` on the development machine. Move with WASD or arrow keys; press 1–4 or click a role to change who leads. The gold circle tracks the controlled character. Keep moving while switching to test the handoff. The party follows in a fixed diamond, with a short delay. This build has no combat or progression.

Android: `build/Crucible.apk` is a debug build. Drag on the left side of the screen, then tap a role with a second finger. On a physical device check release, background/resume, text size, and sustained frame rate. APK signing is not device testing.

### Rebuild in PowerShell from this folder

```powershell
$g = "$env:LOCALAPPDATA/Programs/Godot/4.4.1/Godot_v4.4.1-stable_win64_console.exe"
New-Item -ItemType Directory -Force build | Out-Null
New-Item -ItemType File -Force build/.gdignore | Out-Null
& $g --headless --import
& $g --headless -s tests/movement.gd
& $g --headless -s tests/controls.gd
& $g --headless --export-debug 'Windows Desktop' build/Crucible.exe
& $g --headless --export-debug Android build/Crucible.apk
```

All character, prop and environment shapes are generated from Godot primitives in `courtyard.gd`. The icon is an original SVG. No external art packs or runtime services are required.

