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

## Curriculum rules

- All content comes from `tools/curriculum.py` (قراءتي الجديدة — الأول الابتدائي, وزارة
  التربية العراقية; the PDF is `book/reading1.pdf`, its text `book/book.txt`): 6 units,
  their letters, and a word list per letter. Never add letters or words from outside the
  book. `gen_content.py` takes the unit letters straight from `curriculum.UNITS`, so a
  letter cannot be dropped from the course in one place only.
- The book's 29 lesson letters, in order: أسرتي (ب م د ف) · مدرستي (ر س ن ت ة) · وطني
  (و ي ق ل ط ع) · صحتي وبيئتي (ح ش ز ج ص) · هواياتي وألعابي (أ ض خ ث ك) · العالم من حولي
  (غ ه ذ ظ). Every one of them must have levels; `tests/prompt_match_check.gd` and the
  level list are the place to notice a missing one.
- `gen_content.py` walks one letter at a time, in book order:
  `letter` (hunt) → `short` (بَ بُ بِ) → `long` (بَا بُو بِي) → `word_start` (كلمات تبدأ بـ)
  → `word_end` (كلمات تنتهي بـ), then the next letter. A letter with fewer than three
  book words in either direction falls back to a single `words` stage.
- Level ids must stay sequential from 1; the level screen and `SaveGame` unlock by id.
  The five challenge races are appended last (ids after the curriculum levels).
- `question_builder.gd` matches the two book stages through `kind` (`short` / `long`),
  not through the madd id, and a single-letter hunt level draws its distractors from all
  letters.

## Commands

```bash
# run
godot --path godot/ArabicLettersRacing

# headless visual regression: writes 26 screenshots to shots/ and asserts the
# question sets (3 options, exactly 1 correct) plus the memory-mode reveal
xvfb-run -a godot --path godot/ArabicLettersRacing --rendering-driver opengl3 \
  --audio-driver Dummy res://tests/dev_harness.tscn

# every level must build a valid question set (run after touching content/levels)
godot --headless --path godot/ArabicLettersRacing --script res://tests/check_levels.gd

# every question must ask for something its three boards actually show
# ("ask_<x>" only when <x> is an option; the answer must be among the options)
godot --headless --path godot/ArabicLettersRacing --script res://tests/prompt_match_check.gd

# boots the real game on one level and checks rows, roadside signs and traffic tags
godot --headless --path godot/ArabicLettersRacing res://tests/smoke.tscn

# one word stage played to the end (pass "word_end" for the other stage); asserts
# six correct answers, the finish arch and three stars
xvfb-run -a godot --path godot/ArabicLettersRacing --rendering-driver opengl3 \
  --audio-driver Dummy res://tests/word_level_check.tscn -- word_start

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
- While a question is read the car must not move: `race_manager` sets `car.hold = true`
  and holds it for `Sound.voice_queue_length(clips)` seconds, so the freeze matches the
  real audio even when the driver reports no playback. Never gate the hold on
  `Sound.is_voice_playing()` alone.
- Star meshes come from `scripts/world/props.gd` (`Props.star`); gifts and the reward gate
  both use it, so a star looks the same everywhere.
- Roadside lesson signs (`scripts/world/lesson_sign.gd`, two recycled boards in
  `race_manager._spawn_lesson_signs`) repeat the element of the current question so the
  child sees the shape of the sound while driving. The car drives towards -z, so a sign is
  still ahead while `sign.position.z <= car.position.z`; recycle it only once it is behind.
  Sign colour comes from `Content.level_color()` — word stages carry the pseudo-madd
  `words`, which has no colour of its own and must not fall back to white.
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
- Prompts use one clip per target: `ask_<audio id>` ("شَا، شَا. اذهب إلى طريق شَا"),
  generated by `tools/gen_audio.py`. `race_manager._prompt_clips` falls back to
  target + options when the clip is missing, so new content must be re-voiced.
- A wrong answer never advances the question: `race_manager._retry_row` rebuilds the row
  120 m ahead and the same question is asked again (`resume_after_feedback`). Only
  `GameState.question_index` decides when the level is over.
- `level.hide_cards` hides the HUD option strip (levels 1-3 are sound-first); the letters
  then live only on the 3D gates. `hud.set_cards_visible()` owns that state.
- Steering is continuous: `car.steer_by_pixels()` from a drag, `car.release_steer()` snaps
  to the nearest lane. Do not reintroduce hard lane teleports or drag-to-lane jumps: the
  child must be able to hold the middle lane (`LANE_MAGNET` pulls the car into the centre).
- Difficulty is data driven: `base_speed`, `speed_step` and `crawl` per level in
  `tools/gen_content.py` (9 m/s → 24 m/s, crawl 0.42 → 0.64). `ROW_SPACING` is 200 m.
- `traffic.gd` must never place a car within `GATE_CLEARANCE` of a question row and dodges
  the player at `DODGE_DISTANCE`, otherwise cars hide the letters or get driven through.
- Cars are downloaded open source models, not built in-engine: `assets/models/real/`
  holds `carconcept.glb` (Khronos glTF Sample Assets, CC BY 4.0 — player car and most
  traffic), `ground-vehicle.glb` and `milk-truck.glb` (Cesium sample data, Apache 2.0).
  Add the source and licence to the README when swapping one. `CarBuilder` and
  `traffic.gd` must go through `ModelKit.aabb_in()` to drop a model onto the road
  (their pivots sit at the body centre) and `ModelKit.paint(node, "paint", color)` to
  recolour body panels. The Ferrari model from three.js needs Draco and fails to import
  in Godot — do not add Draco or meshopt compressed GLBs without a decoder plugin.
- Skies and ground textures come from Poly Haven (CC0) in `assets/hdri/*.hdr` and
  `assets/textures/pbr/<slug>/{albedo,normal,rough}.jpg`; `Mats.sky(name)` feeds
  `PanoramaSkyMaterial` and `Mats.pbr(slug, tiles_x, tiles_y, tint)` builds the ground.
  Use only "puresky" HDRIs: panoramas with ground or buildings show up as floating
  skyline in the sky. Keep `env.fog_sky_affect = 0` or the distance fog greys the
  photographed sky out.
- Visuals use the CC0 Kenney GLB kits in `assets/models/`: `cars`, `city`, `nature`,
  `race`, plus the open-world kits `commercial`, `suburban`, `industrial`, `roads` and
  `water`. They come from the `shorepine/kenney` GitHub mirror (`3d/<kit>/<model>.glb`)
  and keep Kenney's file names. Kits whose GLBs reference `Textures/colormap.png` need
  that PNG next to them or Godot imports them as flat white — after adding a kit, delete
  its `*.glb.import` and run `godot --headless --import` so the texture actually binds.
  Access models only through `ModelKit` (`spawn`, `recolor`, `tint`, `tune_materials`,
  `mesh_entry`, `pick`) so scaling and material overrides stay in one place. Do not
  re-introduce box-built cars or cone-built trees.
- The world is one continuous open world: `REGION_CYCLE` rotates through every
  environment every `REGION_LEN` metres with a `REGION_BLEND` cross-fade of sky, fog and
  sun (`_region_mix`), and each chunk picks its own region for ground and props
  (`_env_for_chunk`). A level's `environment` is only the starting region.
- Prop kinds are data driven through `props` in `ENVIRONMENTS`; every kind maps to a
  ready-made kit in `_add_prop_group` (`building`, `warehouse`, `house`, `tree`, `pine`,
  `palm`, `bush`, `rock`, `cliff`, `dune`, `cactus`, `sign`, `hill`, `mountain`, `grass`,
  `flower`, `camp`, `boat`, `cone`). Grass and flowers go through `ModelKit.mesh_entry`
  and a MultiMesh, everything else is an instanced GLB.
- Night cities darken the commercial buildings with `building_tint`; keep that key when
  adding an environment or the skyline washes out.
- `ModelKit.tune_materials()` kills the `metallic = 1` Kenney exports on untextured
  materials; `ModelKit.recolor(node, "leaf"|"wood", color)` gives foliage a natural green.
- The HUD header is a single centred `HBoxContainer` (question counter + target chip) so
  the two can never overlap; the swipe hint stays short because a wide label overflows
  under the speaker button and the "بانزين" pedal.
- `GameState.correct_count` counts first-try hits only (`_missed_current`), so accuracy
  and stars can never exceed the question total after a retry.
- Gate panels need their dark backing plate (`gate.gd`): the additive energy panel alone
  washes the Arabic letters out against the bright sky.
- `PROMPT_DISTANCE` is 28 m so the child hears the question while the three barriers are
  already large on screen; `THINK_CRAWL` 0.62 plus the holdable "بانزين" pedal lets them
  decide fast instead of waiting.
- First run shows `screen_profile` (name + boy/girl, saved in `SaveGame`); praise speaks
  "أحسنتَ يا <name>" through the device TTS (`sound.gd`), falling back to the clips.
- `tests/world_gallery.tscn` renders every environment plus a gate close-up in one run —
  use it instead of the long `dev_harness` when only visuals changed.
