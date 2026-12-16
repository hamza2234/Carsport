# AGENTS.md

Repository notes for coding agents working on Arabic Letters Racing.

## Layout

- `godot/ArabicLettersRacing/` — the game. Open this directory as the Godot project.
- `tools/` — Python generators. `gen_content.py` writes `assets_shared/data/content.json`,
  `gen_audio.py` writes the Arabic TTS pack + SFX, `gen_textures.py` writes textures/icons.
  Generators write into `assets_shared/`, which is then mirrored into the Godot project.
- `assets_shared/` — canonical generated assets; `assets_shared/data/content.json` is the
  question/word/name database.
- `.github/workflows/android.yml` — builds a debug APK on every push and uploads it to the
  `apk-latest` GitHub release.

## Commands

```bash
# run
godot --path godot/ArabicLettersRacing

# headless visual regression: writes 26 screenshots to shots/ and asserts the
# question sets (3 options, exactly 1 correct) plus the memory-mode reveal
xvfb-run -a godot --path godot/ArabicLettersRacing --rendering-driver opengl3 \
  --audio-driver Dummy res://tests/dev_harness.tscn

# Android debug APK
cd godot/ArabicLettersRacing
godot --headless --export-debug "Android" build/android/ArabicLettersRacing.apk
```

Godot 4.4.1 must have Android export templates installed and `export/android/android_sdk_path`
plus a debug keystore configured in the editor settings (`~/.config/godot/editor_settings-4.4.tres`).

## Architecture rules

- Driving physics (`scripts/gameplay/car_controller.gd`, a `CharacterBody3D` using
  `move_and_slide`) must stay independent of the question flow
  (`scripts/gameplay/race_manager.gd`). The race manager only emits
  `prompt_started` / `answer_resolved` / `race_completed`.
- Content is data-driven: add letters, syllables, words or player names to
  `assets/data/content.json`, then regenerate voice clips with `tools/gen_audio.py`.
  Anything added to `names` also needs a `praise_<name>` and `great_<name>` clip; unknown
  names fall back to `ui_correct_hero`.
- 3D geometry is procedural (`scripts/world/*.gd`); do not replace it with sprite images.
- The HUD mirrors the three gates as 2D cards so options stay readable at distance — keep the
  two in sync when changing lane order (lane 0 = left).
- UI is Arabic RTL: set `text_direction` explicitly for numeric or mixed strings.
- Question modes live in `QuestionBuilder.build()` (`hunt`, `listen`, `madd`, `words`,
  `complete`, `train`, `memory`). `memory` sets `hidden: true`, which makes `Gate`/`HUD` show
  `؟` until `race_manager` emits `options_revealed` 18 m before the gates — the reveal must
  stay after the prompt so the HUD already holds the option texts.
- Levels/worlds/modes all come from `tools/gen_content.py`; never hand-edit
  `content.json`, regenerate it and mirror it into the Godot project.
