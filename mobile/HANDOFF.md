# Android 0.1 | 2026-12-28

Built from 8b936e7 on game/android-first. Package com.hubcitygames.fatebreakers, arm64-v8a, API 24 minimum, target 36. Debug SHA256 22ff94af2b9cd465d8f2d4718ca9891ab90a905a88f5a14a97c2a6dea879d60f.

Rebuild from mobile with Godot 4.8 stable, matching Android templates, JDK 17, Android SDK platform 36, build tools 36.1.0, platform-tools and cmdline-tools/latest. Configure SDK, JDK and local debug key in editor settings. Never commit signing keys. Fresh environments may need setup again. Different debug signatures require uninstalling the previous test app, which removes its local save.

Run godot --headless -- --test and check for PASS and no errors. Run godot --headless --export-debug Android ../Fatebreakers-0.1-debug.apk. Check export logs even on zero exit. Validate using apksigner verify --verbose, zipalign -c -P 16 4, aapt manifest inspection and unzip -tq.

Three simulations passed. APK passed signature, alignment, launcher, landscape, asset and archive checks. Default icon, placeholder visuals, no device validation. Test first race without Overdrive to see the final stretch surge. Retry with Overdrive. Check touch targets, persistence after restart and frame pacing on S21 FE. Next add original launcher art, input and save regression tests, progression and cinematic replay. No multiplayer yet.

## Android 0.2 | 2026-12-28

Debug SHA256 83e256d75f5a05d0958bc2844b64263d1b22baee680551220dc71fefb1ecde0c. Use Fatebreakers-0.2-debug.apk with the above commands. New temporary debug key, separate package com.hubcitygames.fatebreakers.trial02 so 0.1 and its save stay intact. Never commit keys. Plan stable private signing before long-term progression.

WATCH FINISH replays six positions, reveal camera and HUD from 275 m through finish. Current race only, memory only. New trial replaces the clip. No video export yet. Headless tests passed for replay completion, early exit, input isolation, retry replacing footage, once-only boost, cinematic pause and baseline finish/awakening. Signature v2/v3, alignment, APK integrity, landscape launcher, scene and ARM64 checks passed. Missing custom icon diagnostic persists. No physical device run. Next test touch layout, add saved training and durable replay.

## Android 0.3 | 2026-12-28

Fatebreakers-0.3-debug.apk SHA256 90de1f6f98ef22067b5ce0df5f8ac9826b7cd24e3bd31c682f32a37af622c829. Same trial02 package and signing certificate as 0.2, code 3. Keep signing key private and reuse if available. Upgrade expected, untested on hardware.

Each completed race earns one point up to 50. Ten ranks per stat. First four add 2% per rank to corresponding stage, Willpower extends Overdrive by 0.2s per rank. Training uses validated local config plus backup independent of limit.save. Headless tests passed for reward and replay isolation, spend limits, modifiers, reload and backup recovery, earlier race checks and layout at 1280/1560 by 720. APK signature, alignment, launcher, integrity and ARM64 passed. Missing custom icon diagnostic remains. Next test actual device upgrade, add durable replay and progression beyond training. Review difficulty as training increases.

## Android 0.4 | 2026-12-28

Fatebreakers-0.4-debug.apk SHA256 edca2ae3a30801c9b67afcd4f84b8307fd4469d2076f3152d118895c33bced0a. Fresh workspace required new debug key and trial04 package. Separate saves from 0.3. Reuse private key if available. Original vector icon added. No export errors. Verified APK v2/v3 signature, alignment, integrity, launcher, landscape and ARM64.

Latest completed finish and first completed awakening saved separately from 275 m on. Local game data only. Headless suite passed including malformed clip isolation. Two-process check using fresh XDG_DATA_HOME passed after two races, startup playback of both clips and button spacing at 1280 and 1560 by 720. No device test. Next address cross-install save continuity, course variety and animated fighter design. No video sharing yet.

## Android 0.5 | 2026-12-28

Fatebreakers-0.5-debug.apk SHA256 3f8b3d5eda02e3d8c35a1596dce34fe3e9fa96a357deceb7ef9d13f6c6173b2c. Fresh debug key and trial05 package to protect prior app. No progress transfer. Resolve secure signing continuity and save transfer before distributing further routine builds.

Finish trial 01 once to unlock 02 Headwind. Same route with orange markers and 40% penalty from 140 m inclusive to 200 m exclusive. Active Overdrive cancels penalty. Rival 1 uses 6.5 m/s. With zero ranks and awakening spent, early boost placed second in 69.07 s vs timed first in 62.88 s. Headless regressions, two-process unlock, layout and replay passed. APK v2/v3 signatures, alignment, launcher, landscape, ARM64 and archive checked. Device testing outstanding. Review highly trained balance, character animation and profile continuity next.

## Android 0.6 | 2026-12-28

Fatebreakers-0.6-debug.apk SHA256 3afe8b9454b49ea88e4df4bc3a10891c07e8bfd2040c09144b18e681737ef5bb. Separate trial06 package due to unavailable 0.5 key. Reuse private signing key if available. FB1 transfer starts here. Export current code after a finish, restore on blank compatible install before racing. Carries finishes, ranks, remaining points, Headwind eligibility and awakening flag. No clips or pre-0.6 import. Offline test format only, typo check is not proof of ownership. Never trust for competitive or unique item state.

Regression suite passed. Separate source and target directories across three Godot processes confirmed UI transfer, restart, Willpower, unlock and no repeat surge. APK verified v2/v3, alignment, archive, launcher, landscape and ARM64. No physical keyboard, clipboard or S21 FE testing. Next improve character animation and presentation. Keep FB1 compatibility.

## Android 0.7 | 2026-12-28

Fatebreakers-0.7-debug.apk SHA256 011d9480164d8c0c4935bddab9cc2a2c142414b64717abe4cb2a5fee44480139. Separate trial07 package after fresh environment. Reuse private key if present. Verified FB1 migration from actual 0.6 source to 0.7 in separate data directories before racing, including Willpower, awakening and unlock. Clips remain local.

Articulated procedural prototype racer with distance-based stage movement and reveal pose. Headless pose repetition, stage samples and regression suite passed. APK v2/v3, alignment, integrity, launcher, ARM64 and packaged fighter script verified. No rendered or physical device check. Prioritize actual visual inspection, motion transitions, stage clarity and draw-call profiling. Avoid treating the prototype rig as final character art.

## Android 0.8 | 2026-12-28

Fatebreakers-0.8-debug.apk SHA256 ad6c9ee82e3e8baf0f6c3fd8fa619135d7a4e2f1790e70748d9f54794951f918. Separate trial08 install. FB1 transfer from 0.7 verified with independent data folders. Copy before racing. Replays stay local. Reuse private debug key if present.

Added six-lane course map with active stage and live Headwind band, instanced track marks, ground crossings replacing overhead bars and slope-aware camera. Headless suite passed including 401 camera samples for lane centers, plus two-width layout and replay data checks. APK signatures, alignment, archive, launcher, ARM64 and scripts verified. Xvfb could not listen on local sockets. No rendered or phone verification. Prioritize hardware visual QA and progression balancing.

## Android 0.9 | 2026-12-28

Fatebreakers-0.9-debug.apk SHA256 8a49c66ab9c9892a4ee6e9afee84b863839d2f5da7c3ef533b00e270ec60f3e6. New debug key and separate trial09 package. Tested 0.8 FB1 import before racing. Replays stay local. Reuse private signing key if available.

Skybreak cycles after Headwind at 30 finishes. Wind 310–370 m with stronger AI. Equal ranks 6 and 10 won with 310 m boost vs fifth and second with immediate use after awakening. Sub-tick crossing order verified. New frames store wind start and accept old frames. Headless regressions, migration, replay, unlock boundary and APK signature, alignment, contents, launcher and landscape passed. No physical phone or rendered test. Next prioritize device visual QA, cinematic polish and stage-specific progression.

## Android 0.10 | 2026-12-28

Fatebreakers-0.10-debug.apk SHA256 c17d65d0a934a17cc05a4fe886fd385b1181ff602cc2acc14b51ed31ee7d77a4. Separate trial10 package after key reset. Restore 0.9 FB1 before racing. Reuse private key if present.

Added synchronized Limit Breaker camera, 48 instanced sparks, title and letterbox. Awakening preview available only after unlocking without a saved local awakening clip. Uses staged positions, never writes rewards or clips. Headless regression suite, 150 preview frame projection checks and actual 0.9 transfer + early exit + next-race test passed. Verified signatures, alignment, archive, scripts, ARM64 and landscape launcher. No rendered/device check. Prioritize device framing and performance, gameplay feedback and earned progression. No video export yet.

## Android 0.11 | 2026-12-28

Fatebreakers-0.11-debug.apk SHA256 47d6b30eafee3b954885b65198317f33767a289a64cae549f220e63dc2083df1. Separate trial11 install after debug key reset. FB1 0.10 import verified before racing. Reuse signing key if available. Local records.cfg and clips excluded from transfer.

Four interpolated stage times vs prior fastest complete race per trial. Activation distance shown. Surge races unranked. Regression suite, restart, slower retry, replay isolation and 1280/1560 layout bounds passed. APK v2/v3, alignment, archive, script, ARM64 and landscape launcher verified. Device performance and rendering unverified. Next focus on earned progression and mobile visual QA.

## Android 0.12 | 2026-12-28

Fatebreakers-0.12-debug.apk SHA256 f0f707b2da8bc86893c1d047161033dda35f592f82f8b7197ad65e07d88601c6. Separate trial12 after signing key reset. Reuse private debug key when available. Restore FB1 before racing. Clips and records stay local.

Rebuild lets players redistribute earned points between races. 15 headless PASS groups including cancel, reset, budget, cap and save. Tested 0.11 profile import, 1280 and 1560 wide layout bounds, changed Willpower, cold restart, retained awakening and 6s boost. APK v2/v3 signatures, alignment, archive, scripts, ARM64 and landscape launcher verified. No rendered or phone test. Next check device touch and framing, preserve records across installs and expand progression.

## Android 0.13 | 2026-12-28

Fatebreakers-0.13-debug.apk SHA256 60ee33768e0fe4a360613df6fa26b8b79f47d039dd721aa5f9e1d5075a2f0b07. Separate trial13 after signing key reset. Reuse key if available. Before first race import FB1 (no times) or FB2 (three fixed slots, four millisecond splits each). Clips stay local. Profile snapshots now back up records. FB1 still generated without records.

16 headless PASS groups. Additional 0.12 FB1 import, single late wind record FB2 UI round trip, tamper rejection and cold restart passed. APK v2/v3 signatures, alignment, archive, assets, ARM64 and landscape launcher verified. No phone test. Next prioritize touch and rendered QA, replay controls and earned progression.

## Android 0.14 | 2026-12-28

Fatebreakers-0.14-debug.apk SHA256 e17a4a20951128968125aa6971ee5a970761319cfd0d7b121ee553310c076d31. Separate trial14 after key reset. Reuse private signing key when available. FB1/FB2 restore before racing. Clips remain local.

Replay controls for pause, ±2 seconds, half speed, jump to first awakening frame and progress. 17 headless PASS groups. Simulated screen touches on preview at 1280x720 and 1560x720 passed for pause, forward, awaken, speed and exit. APK v2/v3, alignment, archive, launcher, ARM64 and landscape verified. Physical rendering and performance untested. Next consider a clean capture mode for screen recording, device QA and progression.

## Android 0.15 | 2026-12-28

Fatebreakers-0.15-debug.apk SHA256 43bd9af1a2f4484b01104f3faab337423b76eeb92bf50893c79cd7227fa8d93a. Separate trial15 after debug key reset. Reuse key if available. FB1/FB2 before first race. Clips stay local.

Clean Loop restarts the replay at selected speed and hides controls, map and race text. Tap anywhere to pause and return. Requires phone screen recorder for video. 19 headless PASS groups plus godot --headless --script replay_touch_test.gd at 1280, 1560 and 1600 wide. APK signatures, alignment, archive, ARM64, launcher and landscape verified. Rendering, recording and performance on device untested. Next prioritize earned progression and device QA.

## Android 0.16 | 2026-12-28

Fatebreakers-0.16-debug.apk SHA256 1c89764c1c296f9f33f35418c6da605debfb9c00fcdae61f7f65a64eac4f8048. Separate trial16 after key reset. Restore FB1/FB2 before racing. Only FB2 includes records. Clips stay local.

Gold targets 60/56/52 seconds from per-stage milliseconds. Each ranked best earns a cosmetic scarf ribbon at target or faster. Replay displays current outfit. 20 headless PASS groups, simulated touch at three widths, all gold runs, cold restart and fresh FB2 restore passed. Fixed Headwind hint overlap. Skybreak max ranks early 55.145 vs timed 49.817. APK v2/v3 signatures, alignment, archive, ARM64 and landscape launcher verified. Device rendering and performance still untested. Next test on device, tune targets and expand trial variety.

## Android 0.17 | 2026-12-29

Fatebreakers-0.17-debug.apk SHA256 13ed2faecdaf5ba89335662909375cf5a6ba7d4b60c31b22dba596e0164330a5. Separate trial17 after key reset. Restore FB1/FB2 before first race. Only FB2 includes records. Clips remain local.

Live elapsed clock, gold countdown and cumulative best comparison at each 100 m. Surge and replay hide it. Record replacement now uses per-stage milliseconds matching FB2 and gold. 22 headless PASS groups, simulated replay touch at three widths, Skybreak layout/clock checks at 1280 and 1560, signature v2/v3, zip alignment, archive, scripts, ARM64 and landscape launcher passed. No phone rendering or performance check. Next expand course variety and device QA.

## Android 0.18 | 2026-12-29

Fatebreakers-0.18-debug.apk SHA256 0609c4987cfa2a65ba136dfa0db66cddf53eadb36286f5d66a1678e051010a85. Separate trial18 after key reset. Import FB1/FB2/FB3 before racing. Fourth record activates FB3. Clips local.

Undertow after 40 finishes, green swim current 240–300 m halves speed outside boost. Gold 51 s. Rank 8 early fifth 60.464 vs timed first 51.847. 23 headless PASS groups, simulated replay touch at three widths, 0.17 FB2 to four ribbons, cold restart, two layout widths, v2/v3 signatures, archive, alignment, launcher, landscape and ARM64 passed. Device rendering and performance still unverified. Next focus course selection and device QA.

## Android 0.19 | 2026-12-29

Fatebreakers-0.19-debug.apk SHA256 c6ed2927e23daae24ce6f0419d4d334ad7a4fc9e72788079a1f6a0b15240eeee. Separate trial19 after key reset. Restore FB1/FB2/FB3 before first race. Replays remain local.

Choose Trial opens four cards with hazards, gold times, unlock progress, personal records and gap to gold. Direct selection replaces cycling. 24 headless PASS groups plus six simulated replay and selector touch groups at 1280, 1560 and 1600 wide. APK v2/v3, alignment, archive, scripts, ARM64 and landscape launcher verified. No phone rendering or device performance test. Next prioritize device QA and improving the first race experience.

## Android 0.20 | 2026-12-29

Fatebreakers-0.20-debug.apk SHA256 884003a77514aba64e7891f6dedbab78010a012eefab6139fa987c57aeadd938. Separate trial20 after key reset. Restore FB1/FB2/FB3 before first race. Replays stay local.

UI tap_action adds 3-second start lights before physics. Direct press remains immediate for simulations. Hazard prompts, boost meter and first point reminder. 24 headless PASS groups, 9 touch groups at three widths. Fresh first surge, replay isolation and timed Headwind win passed with identical 62.875833 seconds with and without countdown. APK v2/v3 signatures, alignment, archive, scripts, ARM64 and landscape launcher verified. Device rendering and performance still unverified. Next consider pause/resume on interruptions and device QA.

## Android 0.21 | 2026-12-29

Fatebreakers-0.21-debug.apk SHA256 7fa01825bbfcf9bb45e605dddcb93a46b039c87eff9f3c74c15847b6eedff594. Separate trial21 after key reset. Restore FB1/FB2/FB3 before racing. Clips local.

Manual pause plus focus loss, OS pause and Back while racing or replaying. Explicit resume only. In memory only, no process death recovery. 25 headless PASS groups, 12 touch groups at three widths. Extra 300-tick interruption produced identical 62.4025 s finish, clean replay interruption froze cursor. APK signatures v2/v3, alignment, archive, assets, ARM64 and landscape launcher passed. Physical interruption and rendering untested. Next prioritize on-device QA and interrupted trial recovery.

## Android 0.22 | 2026-12-29

Fatebreakers-0.22-debug.apk SHA256 eb76320bb2c15745f73286428b22097ec2415447510d61e9a220a59cfc54d50b. Separate trial22 after key reset. Import FB1/FB2/FB3 before racing. Clips and paused trials local.

On pause save profile-bound tick and activation data. Cold start rebuilds offline simulation and replay, waiting for explicit resume. No recovery without a successful pause save. Reset reveal timer on new trials. 25 regression and 12 simulated touch groups passed. In mobile run export XDG_DATA_HOME=$(mktemp -d) FB_RECOVERY_TEST=isolated then for m in start reveal boost finish done; do timeout 10 godot --headless --script recovery_test.gd -- "$m" || break; done. Countdown, awakening and Overdrive matched across processes, 62.875833 s finish, clips and single rewards verified. Stale and damaged checkpoints ignored. APK v2/v3, alignment, archive, ARM64 and landscape launcher verified. Physical testing and recovery latency still open. Next prioritize device QA and progression.

## Android 0.23 | 2026-12-29

Fatebreakers-0.23-debug.apk SHA256 d099185592e97acdea6844170de2085b36a9d8991b18927981d5b356c9e9a162. Separate trial23 after signing key reset. FB1/FB2/FB3 before racing. Local clips and checkpoints.

Limit Breaker cosmetic mantle uses eight instanced crystals. Reveal tied to cinematic phase, fans spread in flight and turn gold during surge/boost. Replay frame field five stores appearance, legacy frames supported. 26 regression and 12 simulated touch groups plus five recovery phases passed. Tip projection bounds checked at 401 course and 150 reveal samples. Xvfb could not open display sockets. Actual rendering, clipping and phone performance need visual QA. APK v2/v3, alignment, archive, scripts, ARM64 and landscape verified.

## Android 0.24 | 2026-12-29

Fatebreakers-0.24-debug.apk SHA256 917159f180d33d471cdcecc9d2f94c7d44b51d1eff2ad1c6d1efeadd1fc4dd7a. Separate trial24 after key reset. FB1/FB2/FB3 before racing. Graphics Test safe before import.

Choose Trial > Graphics Test. 14.5 s demonstration of all stages and Limit Breaker with resolution, average process FPS, longest interval and count over 50 ms. Preview only. 26 regression, 15 simulated touch and five recovery phases passed. Real-time headless preview exited with empty profile. APK signatures v2/v3, alignment, archive, assets, ARM64 and landscape verified. Actual Galaxy rendering and frame pacing still unknown. User reported prior links opened blank chat. Offer Library search fallback.

## Android 0.25 | 2026-12-29

William installed 0.24 on Galaxy S21 FE. His two Graphics Test screenshots at 2340×1080 showed 58.4 average process FPS, 492.8 ms longest interval, one >50 ms on first run, then 60.1 average, 60.7 ms longest and one >50 ms on immediate repeat. Prototype-only process timing, no rendered-frame guarantee. Initial loading or shader stutter is a hypothesis. Compare the same two runs on 0.25 against the 60 FPS target.

[Fatebreakers-0.25-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-e0da95cea78c819187407d3a20b17072_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-e0da95cea78c819187407d3a20b17072_ff42dff4b4d081919d9fd54f2d291234
SHA256 cdb13df4193ddc1d4e0ccbc632435e0f609f4374da568f95265f8ad1bb352a6d
27723469 bytes. Separate trial25 due to fresh debug signing key. Keep 0.24 installed. Transfer FB1/2/3 before racing. Graphics Test safe before transfer.

Articulated underdog prototype with tapered face, coils, fade, layered hood, cross-body pouch, clasp, cargos and high-tops. Six cosmetic presets, no creator UI yet. Base mesh instances per fighter 20 to 11, triangles 540 to 2064, excluding mantle and earned ribbons. Inspected projected geometry and checked finite vertex bounds. No new device rendering measurements. Godot 4.8 stable, SDK 36, build tools 36.1.0. Fixed ribbon attachment regression. Passed 26 race/profile checks, 15 touch checks and five recovery phases. APK v2/v3 signatures, alignment, ZIP, launcher, landscape, ARM64 and compiled assets checked.

Next bounded pass is water contact, wake and strokes. Then climbing holds and foot placement, flight posture and banking, terrain, camera and charge. Preserve Graphics Test and profile compatibility. Keep future character creation cosmetic with diverse Black facial structures, coils, locs, braids, fades and afros. Keep identity recognizable through growth, permanent visible scars and evolving rebirth mark, earned signature clothing and a single fixed power-linked aura. Power changes traversal, baseline traversal eventually available to all eligible entrants.

Future ten-second start has three normal timing locks and recoverable misses. Keep exceptional legendary eligibility and fourth lock completely undisclosed in player UI. Solo rebirth increases grind and mastery demands, carries real stat benefits, removes gear on success and silently returns limited gear to the world without fixed location or public timer. Failure consequences and rarity quantities undecided.

## Android 0.26 | 2026-12-29

[Fatebreakers-0.26-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-e7d7ca4f0910819194c2d0cfdebfe478_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-e7d7ca4f0910819194c2d0cfdebfe478_ff42dff4b4d081919d9fd54f2d291234
SHA256 ce5a9bbba8de5171623973cf03683e5f4f1aa38ce7ae440dca8f3a588ea15f51
27727565 bytes. Separate trial26 after debug key reset. Keep original installed. Transfer FB1/2/3 before racing. Graphics Test safe before transfer.

All lanes use distance-driven crawl, roll, kick, hand contact spray and pooled wake. No race logic, profile or benchmark changes. 27 regression checks including bilateral contact, foam visibility and deterministic seek, 15 touch and five recovery checks passed. Headless test checks CPU foam centers because dummy renderer returns identity for instance transforms. Median six-racer swim pose CPU time across five 600-step runs after warmup was 60.2 us in 0.25 and 244.6 us in 0.26 on this build host. No GPU timing. Godot 4.8 stable, SDK 36, v2/v3 signatures, alignment, ZIP integrity, launcher, ARM64, landscape and assets verified. Compare cold and immediate repeat on Galaxy with 0.24 evidence above. Water contact appearance and device FPS still unverified. Next bounded pass is climbing holds and foot placement.

## Android 0.27 | 2026-12-29

[Fatebreakers-0.27-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-1d84ee2f25cc81918e21931f8d2b7bdc_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-1d84ee2f25cc81918e21931f8d2b7bdc_ff42dff4b4d081919d9fd54f2d291234
SHA256 1d6b53b953cc6e7d732352bc90793a088546eeee566a9b251210ba33735cbc47
27731661 bytes. Separate trial27 with fresh debug signing key. Keep previous install and transfer FB1/2/3 before racing. Graphics Test safe before import.

Climbing prototype with instanced rungs, coordinated opposite limbs, two-link joint solutions, articulated ankles and slope blending. Corrected reversed foot phase. 28 regression checks including 216 world-space contact samples against rung transforms within .001 units, ankle reset and seek, 15 touch and five recovery checks passed. Six-racer climb pose CPU median across five warm 600-step runs on this host rose from 53.0 us in 0.26 to 114.7 us in 0.27. No rendered frame or new phone measurements. Compare first and immediate repeat Graphics Test on Galaxy against 0.24 above. Godot 4.8 stable, SDK 36. APK v2/v3 signatures, alignment, ZIP, launcher, ARM64, landscape and compiled assets verified. Race rules and profiles unchanged. Next bounded pass is flight posture, banking and transitions.

## Android 0.28 | 2026-12-29

[Fatebreakers-0.28-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-769dc34f7284819192893684fc42206e_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-769dc34f7284819192893684fc42206e_ff42dff4b4d081919d9fd54f2d291234
SHA256 b2bd8a56fdef263170d448d425e01e0f6b90470facba553becef133c96fe55e4
27731661 bytes. Separate trial28 with fresh debug key. Keep previous install and transfer FB1/2/3 before racing. Graphics Test safe before import.

William's Dec 29 Galaxy S21 FE screenshot evidence at 2340×1080. Columns are prototype process measurements only. GPU frame timing, final art performance and first-run cause remain unknown. Loading or shader stutter is a hypothesis.

| Build | Run | Avg process FPS | Longest ms | Intervals >50 ms |
|---|---|---:|---:|---:|
| 0.24 | First | 58.4 | 492.8 | 1 |
| 0.24 | Immediate repeat | 60.1 | 60.7 | 1 |
| 0.27 | First | 59.1 | 304.3 | 1 |
| 0.27 | Immediate repeat | 60.1 | 20.8 | 0 |
| 0.32 | One reported run | 60.1 | 30.0 | 0 |

0.28 adds pitched flight, bank into lateral curves, extended arms, trailing legs, launch and landing tuck, wide tracking into side flight and front finish. Distance drives pose and view. Rules, inputs, saves and benchmark sequence unchanged. Godot 4.8 stable, SDK 36. 29 regressions including 1051 six-lane flight samples, touchdown and camera seek, 15 touch and five recovery tests passed. APK v2/v3 signatures, 16 KB alignment check, archive, ARM64, launcher, landscape and assets passed. Two headless six-flyer pose benchmark medians (five warm 600-step batches each) were 137.5/134.1 and 75.1/87.2 us for 0.27/0.28 respectively. Host variability precludes a performance conclusion. Compare two Galaxy runs and check racer visibility, terrain occlusion and input readability.

Next bounded milestone is richer terrain. Continue directed terrain and rivalry shots with readable timing, occasional rear only. Preserve cosmetic proportions and movement personality, subtle training physique, independent growth, dramatic power motion, exertion cues and readable environmental responses.

Design record only. Numbered alternate Earth per server, forgotten resets, hidden survivors, mysterious power and trial origins. Reality-specific probabilistic, finite and one-of-one scarcity, quantities TBD. Superseding older failure note, failed rebirth keeps incarnation and gear with retry cooldown. Sacrifice only on success. Mentors require two rebirths and gain prestige only. First-rebirth graduates choose once from three bounded nonstacking nontransferable boosts with equivalent independent path and anti-farming limits.

## Android 0.29 | 2026-12-29

[Fatebreakers-0.29-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-4b1b4cf8a8908191a1ec27ae27bbeadc_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-4b1b4cf8a8908191a1ec27ae27bbeadc_ff42dff4b4d081919d9fd54f2d291234
SHA256 6dc61305dfedc3639cd0e1d32e05ed6ecf871ab4c6b354ca040d11b4a91f3fac
27739853 bytes. Separate trial29 with fresh debug key. Keep previous install, transfer before racing. Graphics Test safe before import.

Terrain prototype. Four static district meshes with terraced city, amethyst basalt, broken aqueduct and floating islands replace 82 posts and 80 separate boundary tiles. Scene geometry nodes 319 to 161. New meshes have 3156, 3702, 4044 and 2964 triangles. Five warm headless scene creation trials on build host gave median 27.286 ms in 0.28 and 38.482 ms in 0.29. No GPU timing or device results yet. Compare two Galaxy Graphics Tests against the 0.24/0.27 table above. Check sight lines in close races and first-load pacing.

30 race checks including scenery lane limits, camera to racer center rays against near ledges at 401 aligned samples, 15 simulated touch and five recovery tests passed. Godot 4.8 stable, SDK 36. APK signatures v2/v3, alignment, archive, landscape, ARM64, launcher and compiled assets verified. Rules, benchmark, camera and profiles unchanged. Next pass on directed rivalry shots and timing readability. Keep the ten-second charge as its own subsequent gameplay milestone.

## Android 0.30 | 2026-12-29

[Fatebreakers-0.30-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-b81d595b928881919d64970b4b17b5c6_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-b81d595b928881919d64970b4b17b5c6_ff42dff4b4d081919d9fd54f2d291234
SHA256 1c1b4a69bbd475f4d675b54bd659c0e608fad36ef446f6cc8915fb276dcd0d32
27739853 bytes. Separate trial30 with fresh debug key. Keep previous install, transfer before racing. Graphics Test safe before import.

Rivalry pass. Terrain-specific angles blend toward adjacent lanes based on recorded distances. Wide framing at gates, transitions and finish. Last 20 m before hazards now show distance and wait cue, then tap cue at entry. No changes to scoring, profile, replay format or Graphics Test schedule. 31 regression checks including 968 crossover samples, 18 simulated touch checks at three widths and five recovery checks passed. Godot 4.8 stable, SDK 36. Verified v2/v3 signatures, archive, alignment, ARM64, launcher, landscape and compiled scripts. Five warm batches of 400 headless six-racer view updates gave medians 126.3 us for 0.29 and 105.4 us for 0.30. Ranges overlap. No device speedup inferred. Compare first and immediate repeat against Galaxy table in 0.28 section. Check actual visibility and camera comfort during passes. Next bounded gameplay milestone is the agreed ten-second charge start with recovery and compatible resume tests.

## Android 0.31 | 2026-12-29

[Fatebreakers-0.31-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-7c72b959ef8481919c13f62972c7d1c8_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-7c72b959ef8481919c13f62972c7d1c8_ff42dff4b4d081919d9fd54f2d291234
SHA256 81cf688cf597657505cbf5b6eb90a44921f65e5892bee9f6aa9131322f5b98cf
27743949 bytes. Separate trial31 after debug key reset. Transfer before racing and keep prior version installed. Graphics Test safe before transfer.

Ten-second launch prototype. One second ready then three 3 s sweeps with one press each. Provisional green zone ±0.30 s around each midpoint. Each lock adds 12% base speed for 120 ticks, independently of Overdrive. Misses retain previous locks and subsequent attempts. No legendary eligibility source exists yet. No extra lock enabled. Checkpoint records tried and hit masks and accepts previous seven-field saves. Profiles and Graphics Test unchanged.

31 regression, 21 touch, five process recovery and four launch checks passed. Use recovery_test.gd -- launch in a separate isolated data directory. Zero through three locks yielded 12, 13.44, 14.88 and 16.32 m after two seconds on fresh Ascension, then baseline speed. Countdown CPU medians over five warm headless batches were 2.61 us/tick in 0.30 and 7.18 in 0.31. Godot 4.8 stable, SDK 36. APK signatures v2/v3, alignment, archive, ARM64, landscape, launcher and compiled assets verified. No new phone data. Compare first and repeat Graphics Test against 0.28 table and test touch timing separately in a race. Next bounded pass is charge animation, launch camera and feedback without moving the target or changing the race rules.

## Android 0.32 | 2026-12-29

[Fatebreakers-0.32-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-5c46ecf631788191af35ccf25a5933d1_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-5c46ecf631788191af35ccf25a5933d1_ff42dff4b4d081919d9fd54f2d291234
SHA256 e95e2c6cd91df2f72dd3b0909a864c657faa0d00a3bae464402d67ebab67c6f5
27748045 bytes. Separate trial32 after debug key reset. Keep prior app and transfer before racing. Graphics Test safe before transfer.

All six crouch with fixed sole targets and breathing. Front three-quarter push-in, lock-scaled track arcs and launch streaks, then return to tracking. Timing geometry, race rules, saves and Graphics Test unchanged. 31 regression, 21 simulated touch, five process recovery and eight launch checks passed including camera/torso recovery, anchored soles, pause and FX counts. Zero through three locks still give 12, 13.44, 14.88 and 16.32 m after two seconds. Five warm 600-tick headless perfect starts measured 6.21 us/tick median in 0.31 and 65.99 in 0.32. GPU and phone appearance unmeasured. Verify launch separately in a live race plus two Graphics Test runs against the table in 0.28. Godot 4.8 stable, SDK 36, APK v2/v3 signatures, alignment, ZIP, ARM64, launcher, landscape and compiled assets verified. Next bounded pass should focus on dynamic Crimson Overdrive feedback with clean replay and no input interruption.

## Android 0.33 | 2026-12-29

[Fatebreakers-0.33-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-a8582ce8b9dc819186a53d148052ddb4_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-a8582ce8b9dc819186a53d148052ddb4_ff42dff4b4d081919d9fd54f2d291234
SHA256 3df8e4cef953d880b6afcef6afc4b51b1b4bc43d3bcabd50648cc69a91b6f4ff
27752141 bytes. Separate trial33 with new debug key. Keep previous app, transfer before racing. Graphics Test safe before transfer.

Crimson Overdrive now pulses the field of view, expands a pressure ring and emits two terrain-following trails. Awakening takes precedence. No rule, speed, timing, profile or Graphics Test changes. Six-field clip frames store age and remaining seconds in Vector2. Legacy three-to-five-field frames play without inferred effects. Only the existing closing stretch from 275 m is recorded. Try activation around 320 m then seek backward in Watch Finish.

Fixed a MultiMesh duplication error with an independent pool. Clean rerun passed 33 race, 21 simulated touch, five process recovery and eight launch checks including saved timing, reverse seek, cleanup, legacy frames and invalid clock rejection. Five warm 400-sample boosted headless view batches gave median 115.5 us/update in 0.32 and 148.9 in 0.33. No on-device timings for this build. Compare Galaxy runs to table in 0.28 and evaluate live boost separately. Godot 4.8 stable, SDK 36. APK v2/v3 signatures, alignment, ZIP, ARM64, launcher, landscape and compiled assets verified. Next candidate is a bounded replay highlight for earlier activations without replacing saved awakening or finish clips.

## Android 0.34 | 2026-12-29

[Fatebreakers-0.34-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-2d2d1c810e44819199a36706fc68e1b4_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-2d2d1c810e44819199a36706fc68e1b4_ff42dff4b4d081919d9fd54f2d291234
SHA256 aaf3b002625c3944a21158ca868bfa8cf90280f7920ab235bf6b0685817c807c
27752141 bytes. Separate trial34 with new debug key. Keep previous app, transfer before racing. Graphics Test safe before transfer.

William's 0.32 Galaxy S21 FE screenshot is recorded in the table under 0.28. He found the camera angles vastly improved, loved the ten-second start, achieved level three and felt the faster launch. Timing was a little too easy. Provisional green windows now span 600, 400 and about 267 ms with the same centers, ten seconds total and one attempt per sweep. All three remain available independently. Camera, v0.33 Overdrive, profiles and Graphics Test unchanged.

Passed 33 race regressions, 21 simulated touch checks including recovery after a narrow second miss, five cross-process phases including second-lock restoration, eight launch checks and three full sweeps covering all 540 ticks. Two-second distances remain 12, 13.44, 14.88 and 16.32 m. Median time per tick over five warm headless perfect starts was 77.39 us in 0.33 and 81.39 us in 0.34 with overlapping ranges. No phone performance conclusion. Godot 4.8 stable, SDK 36, signatures v2/v3, 16 KB alignment check, archive, ARM64, launcher, landscape and compiled assets verified. Pending live timing feedback and two consecutive Graphics Test runs on phone. Next candidate is a replay highlight for earlier activations without replacing saved awakening or finish clips.

## Android 0.35 | 2026-12-29

[Fatebreakers-0.35-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-c878121005488191808e319bf56925ed_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-c878121005488191808e319bf56925ed_ff42dff4b4d081919d9fd54f2d291234
SHA256 e399423a62e8ac25e5f6df1b2d35fcd8e2345898741e047be300bb4639764d56
27756237 bytes. Separate trial35 with fresh debug key. Keep prior installation and transfer profile before racing. Clips stay local to each app.

Last completed race with Overdrive saves a separate in-game replay from activation through expiry or player finish, capped at 600 samples. No pre-roll or video export. Finish and awakening retain independent slots. No change to provisional 0.34 timing, camera direction, profile or Graphics Test. Test early activation, finish, tap OVERDRIVE at bottom left, seek and exit. Compare two Galaxy Graphics Tests and live start difficulty. No new physical measurements yet.

Clean run passed 74 checks including all three touch widths, exact pending clip restoration at 140 m, reload of 301 samples and retention across an unboosted finish. Median headless time over five warm 301-tick early boosts was 147.96 us/tick in 0.34 and 144.35 in 0.35. Ranges overlap, no GPU inference. Godot 4.8 stable, JDK 17, SDK 36, APK signatures v2/v3, alignment, ZIP, ARM64, launcher, landscape and compiled assets verified. Next candidate is a short lead-in for highlight context with deterministic launch camera and streaks on immediate boosts.

## Android 0.36 | 2026-12-30

[Fatebreakers-0.36-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-f7286b73a8ac81918e423cafc18efd86_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-f7286b73a8ac81918e423cafc18efd86_ff42dff4b4d081919d9fd54f2d291234
SHA256 8c743570b4b4571d0db2217d890041618a6cd4a69333ca786acca15cd9525bdd
27756237 bytes. Separate trial36 with a fresh debug key. Keep earlier app and transfer profile before racing. Clips remain local.

OVERDRIVE includes up to 90 prior ticks (1.5 s), with BOOST jumping to activation. Early samples store launch tick and power for camera, posture and streaks during seeking. Immediate boosts begin at activation. No change to provisional three-window timing, race balance, profiles or Graphics Test. No video export.

79 checks passed, including 27 simulated touch checks at three widths, live versus saved launch pose/camera/FX after reverse seek, checkpoint lead-in restoration, legacy drive loading and invalid clip rejection. Use FB_RECOVERY_TEST=isolated with fresh XDG_DATA_HOME for replay_touch_test.gd as well as recovery_test.gd because both write test clips. Median headless tick over five warm 600-step batches with activation at tick 270 was 250.35 us for 0.35 and 223.82 us for 0.36. Ranges overlap, no device speed conclusion. Godot 4.8 stable, JDK 17, SDK 36, v2/v3 signatures, alignment, ZIP, launcher, landscape, ARM64 and assets verified. Pending phone check of early boost, BOOST jump, launch difficulty and two Graphics Tests. Next candidate is terrain detail visible in directed water shots with bounded geometry and unchanged contacts.

## Android 0.37 | 2026-12-30

[Fatebreakers-0.37-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-ff0b81f30e648191aa3dabaedcac4351_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-ff0b81f30e648191aa3dabaedcac4351_ff42dff4b4d081919d9fd54f2d291234
SHA256 21f188ac4c4b3323dacd2f99d31fde95ddd9272dc0b998cf93400939e7360e2a
27760333 bytes. Separate trial37 with fresh debug key. Keep earlier app and transfer profile before racing. Clips remain local.

Swim deck now uses opaque turquoise facets with darker aqueduct bands and distance-driven moving glints. Two surfaces totaling 3168 triangles replace 360 box marks (4320 triangles), one extra surface submission. Contact plane, stroke, camera, race logic, profile, provisional charge timing and Graphics Test route unchanged.

80 headless checks passed, including bank bounds, waterline, glint reverse seek, hand contacts, all three touch layouts and checkpoint recovery. Median headless six-swimmer view update over five warm 400-sample batches was 260.03 us on 0.36 and 248.63 us on 0.37. Ranges overlap. No GPU inference. Display unavailable, no rendered or phone QA. Godot 4.8 stable, JDK 17, SDK 36, v2/v3 signatures, alignment, ZIP, launcher, landscape, ARM64 and assets verified. Compare two S21 FE Graphics Tests and inspect the 200–300 m swim for shimmer, lane readability and wake contrast. Next candidate is cliff depth and handhold readability while preserving 216 contact checks.

## Android 0.38 | 2026-12-30

[Fatebreakers-0.38-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-c56518d914b88191950e118b68fb0e78_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-c56518d914b88191950e118b68fb0e78_ff42dff4b4d081919d9fd54f2d291234
SHA256 326599f5fb6da0aaae5fbb4d5b243c72fb1c4946c0c094c8751afd14f418657f
27772621 bytes. Separate trial38 with a fresh debug key. Keep previous app and transfer profile before racing. Clips stay local.

Climb now has a faceted basalt surface and tapered grips with amber contact faces, lighter lips and darker sides. 828 grips at 10 triangles each plus 1344 rock triangles total 9624 vs 9936 for the previous boxes. One extra static surface. No change to movement, profile, camera, provisional timing or Graphics Test route.

81 headless checks passed including grip coverage, 216 hand and foot contacts, bank and camera clearance, replay, checkpoint and touch. Two comparisons of six-climber view updates (five warm 400-sample batches per build, order reversed on repeat) gave medians in us for 0.37 vs 0.38 of 234.77 vs 272.24 and 158.14 vs 156.41. Inconclusive, no GPU or phone measurement. Godot 4.8 stable, JDK 17, SDK 36, v2/v3 signatures, alignment, ZIP, launcher, landscape, ARM64 and assets verified. Pending rendered QA. Inspect 100–200 m contacts and lane visibility, compare two consecutive Galaxy Graphics Tests. Next candidate is aerial course depth and speed cues with flight and input visibility checks.

## Android 0.39 | 2026-12-30

[Fatebreakers-0.39-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-357df956ed248191b3bcb6053ad81901_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-357df956ed248191b3bcb6053ad81901_ff42dff4b4d081919d9fd54f2d291234
SHA256 85532897267c67e68c63138eff490f67a70fe7f7b56cb9fa376b43508428a86b
27776717 bytes. Separate trial39 with a fresh debug key. Keep previous app and transfer profile before racing. Clips stay local.

Replaced the flight road and arrows with takeoff and landing decks, open air at 305–390 m, gold edge markers and a lower city of 120 buildings. Baked together with the floating islands in the district mesh, 5436 triangles within the 6000 cap. No changes to flight speed, camera, controls, provisional timing, profiles or Graphics Test route.

82 headless checks passed including platform and rooftop clearance, camera rays, flight continuity and touchdown, replay, recovery and touch. Median six-flyer view update over five warm 400-sample batches was 129.81 us in 0.38 and 132.19 us in 0.39. Overlapping ranges, no GPU inference. Godot 4.8 stable, JDK 17, SDK 36, APK v2/v3 signatures, alignment, ZIP, ARM64, launcher, landscape and compiled assets verified. Rendered QA pending. Inspect altitude, group readability and Skybreak gates, then compare two consecutive S21 FE Graphics Tests. Next candidate is a distinct starting street and launch markings that retain charge contrast.

## Android 0.40 | 2026-12-30

[Fatebreakers-0.40-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-844c714e6c9c819190f290c9fdff7509_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-844c714e6c9c819190f290c9fdff7509_ff42dff4b4d081919d9fd54f2d291234
SHA256 44d965c2afc872d6ea16607dfaeb19dd1e9cad68822f569f9a4d45742ff2eb21
27780813 bytes. Separate trial40 with fresh debug key. Retain previous app and transfer profile before racing. Clips stay local.

Baked a city street, crossings, launch bays, viaduct and lit windows into the starting district (4684 triangles under 6000). Crimson brackets identify the player's bay. Each lock adds two lights beside the player until 1.25 seconds after release. Recorded early launches use the same light state. Camera, provisional timing windows, profile and Graphics Test route unchanged.

83 headless checks passed including street clearance, zero through three lock light counts and cleanup, 12/13.44/14.88/16.32 m launch distances, checkpoint recovery, touch and replay. Five warm 600-tick perfect starts gave medians of 109.78 us/tick in 0.39 and 116.29 in 0.40. Ranges overlap. No GPU or device inference. Godot 4.8 stable, JDK 17, SDK 36, v2/v3 signatures, alignment, archive, ARM64, launcher, landscape and compiled assets verified. Pending rendered phone QA. Check charge timing and street contrast in live trial separately from two consecutive Galaxy Graphics Tests. Next candidate is improving character identity at close range with original cosmetic hair and facial silhouettes while preserving the rig.

## Android 0.41 | 2026-12-30

[Fatebreakers-0.41-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-0257ed1de7a48191acae6f5c71dcb24b_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-0257ed1de7a48191acae6f5c71dcb24b_ff42dff4b4d081919d9fd54f2d291234
SHA256 98e074722ba73a518631012cb37e1a7e6baff00b815e3c377f40618536b3bae4
27784909 bytes. Separate trial41 with fresh debug key. Retain previous app and transfer profile before racing. Clips remain local.
[Fatebreakers-0.41-meshes.png](https://chatgpt.com/library?file_id=libfile_fde3_f-c78e21639cb08191982a0bfa3b9b2089_ff42dff4b4d081919d9fd54f2d291234&account_id=personal) is an orthographic CPU projection of torso geometry for inspection, not a phone screenshot.

Six fixed cosmetic designs with varied jaw, cheek, nose, lip and eye proportions. Short coils, afro, low fade, locs, braided rows and puffs. No character selection yet. No changes to stats, progression, provisional timing, rig or Graphics Test. 84 headless checks passed including identity across transformations and seeking, touch and recovery. Six torso surfaces total 8624 triangles vs 7272 before. Five warm headless six-racer construction batches took 7.48 ms median vs 7.07 before. This measures setup only. Godot 4.8 stable, JDK 17, SDK 36, v2/v3 signatures, alignment, archive, ARM64, launcher, landscape and compiled assets verified. Pending Galaxy close-up and two Graphics Tests. Next candidate is independent cosmetic choice with saved identity and replay compatibility.

## Android 0.42 | 2026-12-30

[Fatebreakers-0.42-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-1e73e908103c81918bae535ea1e396b8_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-1e73e908103c81918bae535ea1e396b8_ff42dff4b4d081919d9fd54f2d291234
SHA256 4b4488261a4eb166f33366341abee9846df71d7efd62dede1b798835ba761464
27789005 bytes. Separate trial42 with fresh debug key. Retain previous app and transfer profile before racing. Clips and appearance stay local.

Choose Trial → Appearance. Six faces, hair styles and tones selected independently with rotation and local save. Prototype geometry. Recorded identity restored during saved replay, legacy clips use default. Kept earned ribbons attached when replacing the rig. No stat, profile code, race camera, provisional timing or Graphics Test changes.

88 headless checks passed including touch at three widths, Android Back simulation, save and scene reload, legacy playback, recovery, all three sweeps and launch distances of 12/13.44/14.88/16.32 m. All 216 looks constructed with one torso surface and unchanged player phase. Eleven alternating warm six-racer setup batches had medians of 31.955 ms on 0.41 and 30.132 ms on 0.42 with overlapping ranges. Setup only, no GPU inference. Godot 4.8 stable, JDK17, SDK36. Verified APK v2/v3 signatures, alignment, archive, ARM64, launcher, landscape and compiled assets. Pending Galaxy portrait framing, in-race identity, timing feel and two consecutive Graphics Tests. Next candidate is portable appearance with legacy profile imports preserved.

## Android 0.43 | 2026-12-30

[Fatebreakers-0.43-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-cdd09dafd6748191b70e8d1f74522686_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-cdd09dafd6748191b70e8d1f74522686_ff42dff4b4d081919d9fd54f2d291234
SHA256 b7e8fef265c4bf73ff09c67c32af4bb8a881000a622f1e3d4b87a4f620dfd69b
27789005 bytes. Separate trial43 package with fresh local debug key. Keep the old app and restore before the first race. Source through 157a42ca5f9119363c88092a5fec19854f09be1f.

Transfer now exports FB4 after racing. It wraps progress with the saved look. FB1–FB3 restore progress while keeping the destination look. A 0.42 code cannot supply its local appearance, so reselect it once. Replays remain local. Appearance shares the atomic training snapshot and backup. Race checkpoint identity stays independent of cosmetics.

89 headless regression checks passed including full records, typo rejection, failed write rollback, overwrite protection, restart, replay, three touch widths and launch distances 12/13.44/14.88/16.32 m. Three supplemental checks covered FB1, bad appearance with valid check digits and all 216 looks transferred with unchanged progression and final reload. No race-loop, geometry, camera, provisional charge or Graphics Test changes. Godot 4.8 stable matching templates, JDK 21 and Android SDK 36. Verified v2/v3 signatures, alignment, archive, ARM64, launcher, landscape and compiled assets. No physical timing for this build. Next candidate is a bounded cosmetic posture preview for body and motion variation. Compare two Galaxy Graphics Tests with the recorded baseline on the next visual build.

## Android 0.44 | 2026-12-30

[Fatebreakers-0.44-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-2270b8a77c68819189ab3173facb6803_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-2270b8a77c68819189ab3173facb6803_ff42dff4b4d081919d9fd54f2d291234
SHA256 66ac9014ecafa1b0c22c29b5a561a892375ef2e069eb4bcd1361e65a1fb6b160
27793101 bytes. Separate trial44 with temporary debug key. Keep earlier install and restore before racing. Source through 88433f36ad5b1a6d9f9b6dba195a926e18dd4503.

Choose Trial → Appearance → Run style previews Balanced, Drive and Glide in motion. Rotate for side views. Upper body lean, twist and arm swing only, fading out from 91 to 98 m. No simulation, timing, race camera or Graphics Test changes. FB4 remains for Balanced and FB5 carries new styles. Clips preserve recorded style and stay local. Prototype rig.

90 headless checks across the final touch suite and race/recovery suites, including three touch widths, live/seek parity, recorded style restoration and legacy clips. Supplemental FB4/FB5 boundary and pose parity checks passed. Eight warm 600-pose batches gave median microseconds per headless pose of 17.77 for v0.43 vs 20.93 Balanced, 18.95 Drive and 21.76 Glide. No device or GPU conclusions. Godot 4.8 stable, JDK21, SDK36. APK signatures v2/v3, alignment, ZIP, ARM64, launcher, landscape and compiled assets verified. Pending two consecutive Galaxy Graphics Tests and side-view review. Next candidate is cosmetic physique variation with contact and silhouette checks.

## Android 0.45 | 2026-12-30

[Fatebreakers-0.45-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-f4a21a09cb3481918531d7dc30fe099b_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-f4a21a09cb3481918531d7dc30fe099b_ff42dff4b4d081919d9fd54f2d291234
SHA256 fb08eca8c7bb588e877197eecfc5bcc715f20b0e43c43b4a646e54e29f1c0189
27793101 bytes. Separate trial45 with temporary debug key. Keep old app and transfer before racing. Source through 7d928b2c850f83c1f05de3673e8b51200bd50335.

Choose Trial → Appearance → Build cycles Classic, Lean and Broad in the moving preview. Prototype torso, clothing and limb widths only. Same height, stats, rig, timing and camera. New builds use FB6 and clip version 4. Classic retains FB4/FB5. Replays stay local.

91 headless regression checks (33 final touch/rig checks plus 58 race and recovery checks). Verified head vertices, chest widths and joint transforms at 11 distances, recorded physique restoration, three layouts and launch/recovery. Supplemental full-record FB4–6 boundary and invalid build tests passed. Twelve warm construction samples per variant gave medians of 13.61 ms in 0.44 and 12.80/12.41/12.39 ms for Classic/Lean/Broad. Setup only, no phone FPS inference. Godot 4.8 stable, JDK21, SDK36. APK signatures v2/v3, alignment, ZIP, ARM64, landscape, launcher and compiled assets verified. Pending Galaxy silhouette review and two consecutive Graphics Tests against prior evidence. Next candidate is cosmetic height with preserved terrain contacts.

## Android 0.46 | 2026-12-30

[Fatebreakers-0.46-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-a981f2f0cac88191b994ef7a431135f4_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-a981f2f0cac88191b994ef7a431135f4_ff42dff4b4d081919d9fd54f2d291234
SHA256 ca9c52bf1302354d96c189b4dd69ead3a979df424b8f18193b2ed35e32468668
27797197 bytes. Separate trial46 and temporary debug key. Retain old app and restore before racing. Source through ef0ce53cecac7e66becf65e7fe156f5e6258e953.

Choose Trial → Appearance → Height. Standard, Short and Tall vary torso length by up to 0.065 units and move head, shoulders, clasp, scarf and mantle with it. Lower body stays fixed. Climbing solver uses adjusted shoulders. FB7 and clip v5 preserve nonstandard heights. Standard retains previous formats. Prototype art, unchanged stats, camera direction, provisional timing and Graphics Test.

92 checks passed on clean headless rerun including 108 palm and sole targets across all heights, touch at three widths, recorded height restoration, launch and recovery. Supplemental full-record FB4–7 boundaries passed including invalid height rejection. Twelve warm construction samples per variant gave median 2.803 ms in 0.45 vs 2.879/2.717/2.944 ms for Standard/Short/Tall. Setup only. Godot 4.8 stable, JDK21, SDK36. APK v2/v3 signatures, archive, alignment, landscape launcher, compiled assets and ARM64 verified. ADB daemon unavailable after export. No device run. Pending Galaxy height and camera review and two Graphics Tests. Next candidate is visible exertion and recovery with deterministic replay.

## Android 0.47 | 2026-12-30

[Fatebreakers-0.47-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-c9e79acfc46c8191b76b0e5d61e9177b_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-c9e79acfc46c8191b76b0e5d61e9177b_ff42dff4b4d081919d9fd54f2d291234
SHA256 e5984c223f0a59760f05f8c5cd0ab3695ee6a2dd95e0f712ec03722d88b9341c
27797197 bytes. Separate trial47 with temporary debug key. Keep earlier install and restore before racing. Source through b2c4220197280ae9e086e98bfd70b3ad4ec78345.

Visual exertion follows distance on all six rigs. Running shoulders round and swings shorten, swim kicks weaken and airborne elbows and knees bend. Overdrive uses its live or recorded clock to recover form and ease back. No stamina penalty, profile or replay format change. Climb contacts, provisional charge timing, directed cameras and Graphics Test route unchanged.

93 headless checks passed including recovery, reverse seeking, rival isolation, charge and legacy clips. Supplemental comparison to 0.46 matched 2406 root transforms plus running/climbing ankles and climbing/swimming hands. Ten warm alternating 400-sample batches gave median 122.39 vs 130.08 microseconds per six poses. Ranges overlap. No GPU or device inference. Godot 4.8 stable, SDK36, JDK21. Verified v2/v3 signatures, alignment, ZIP, ARM64, launcher, landscape and assets. ADB unavailable after export. Pending two Galaxy Graphics Tests and review of Overdrive around 75 m or 350 m in live race and replay. Next candidate is post-finish breathing and recovery with replay-safe timing.

## Permanent character roadmap and 0.47 audit | 2026-12-30

William liked the African American hairstyles and requested broader representation and fully developed male and female options. The current prototype uses a single shared rig and base body. Six face presets bundle jaw, cheek, eye, lip and nose choices. Six tones, six hairstyles, three physiques, three heights and three running styles are independently selectable. Both playable models do not yet exist. No dual-model QA claim.

1. Develop male and female models with equivalent detail on the shared traversal rig. Keep physique, height, movement personality and appearance independent of gender and stats. Preserve existing characters, transfer codes and recorded identity. Start with model selection and silhouette comparisons.
2. Preserve and expand short coils, afros, fades, locs, braided rows and puffs. Add straight, wavy, curly and coily textures with short, medium, long and tied options across genders. Provide a broader tone range and independent facial controls for eyes, lips, nose, jaw and cheeks. Support combinations reflecting mixed heritage without ethnicity locks or stereotypes. Basic representation stays free.
3. Verify both models across all body sizes, outfits, hair, terrain contacts, camera angles, pauses, replay, transformations, scars, power-linked aura, earned clothing and rebirth marks. Compare race results with identical inputs and verify equal opportunities, no gender-based performance modifiers. Check clipping and frame pacing on device. Retain post-finish breathing and recovery on the roadmap.

## Android 0.48 | 2026-12-30

[Fatebreakers-0.48-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-3fe532ecc3cc819180a1db5a3b8b306e_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-3fe532ecc3cc819180a1db5a3b8b306e_ff42dff4b4d081919d9fd54f2d291234
SHA256 aee4ae4c412c61a3596906cd3c2a21b8fa0d8aaaa9ebf260b95a9e50e0d4f934
27797197 bytes. Separate trial48 with temporary debug key. Keep prior installation and restore before racing. Source through ba4cd79fab8810531cca05a83455ac1ad354adfb.

William found 0.47 still too easy. Provisional 10-second start retains one ready second and three 3-second sweeps. Centers 2.5/5.5/8.5 s. At 60 Hz the actual accepted tick counts dropped from 37/25/17 to 29/13/5 (483/217/83 ms). Middle rail speeds 200/300/400 logical pixels per second with slower outer travel. First press consumes the opportunity. Early or late costs one earned lock down to zero, skipping keeps banked locks. Remaining sweeps still count. No added hidden path or player hint. Eligibility is not implemented. Fixed full camera blend rounding for exact pause restore.

94 clean headless passes including all 540 positions, touch at three widths, early/late loss, duplicate rejection, interrupted charge and replay. Two-second launch distances remain 12/13.44/14.88/16.32 m. Supplemental reload after second miss recovered to one on third. Ten warm 600-tick HUD batches showed median 7.13 vs 6.86 microseconds per update with overlapping ranges. No device inference. Godot 4.8 stable, SDK36, JDK21. Verified signatures v2/v3, alignment, archive, ARM64, launcher, landscape, icon and assets. Pending Galaxy tap feel and missed lock feedback. Next follow character roadmap above.

## Android 0.49 | 2026-12-30

[Fatebreakers-0.49-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-4316ce14f13881918305184b4ba626f8_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-4316ce14f13881918305184b4ba626f8_ff42dff4b4d081919d9fd54f2d291234
SHA256 b9a1ca244761f2896aada7cd8081e11abae5626d94e9872698e34382376787c8
27797197 bytes. Separate trial49 with temporary debug key. Keep the old app and import its transfer code before the first race. Source through 1c787e4c5d0102abe63f5e38faf441c50613cb53.

The single-body audit above is superseded by two selectable prototype meshes on the shared rig. Male retains legacy geometry. Female varies jaw, brow, jacket contour and limb tailoring at the same geometry budget. Both have the same six hairstyles, six face presets, six tones, three builds, three heights and three strides. FB8 and clip v6 preserve new identities. Older codes and clips retain the original model. No changes to launch, race stats or camera. Keep the 0.48 timing provisional pending phone feedback.

94 clean headless passes including 540 timing positions, touch at three widths, recovery, 216 climbing targets, joint parity and replay restoration. Additional FB4–FB8 full-record boundary round trips and invalid 11664 rejection passed. Separate fresh runs at looks 5831 and 11663 with taps at ticks 150/330/510 and Overdrive at 840 both finished first in 61.6825 seconds, same order, 4738 ticks and matching frame array hash 1923908355. Twelve warm headless builds per variant gave median 5.881 ms for 0.48 and 4.985/5.857 ms for 0.49 male/female. This measures construction only. Godot 4.8 stable, SDK 36, JDK 21. Verified APK signature v2/v3, alignment, ZIP integrity, ARM64, launcher, landscape, icon and game assets.

Next compare motion and clothing fit from multiple angles on phone, run Graphics Test twice and measure third-lock success and recovery. Expand the shared hairstyle range and independent texture, complexion and facial controls per roadmap. Full outfit, awakening and rebirth visual parity remains open.

## Android 0.50 | 2026-12-30

[Fatebreakers-0.50-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-d2b6b7a6faa08191ac0334df5baad508_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-d2b6b7a6faa08191ac0334df5baad508_ff42dff4b4d081919d9fd54f2d291234
SHA256 29be0641daf7dffb41b1327d11719c76957564a7345c74716ca082c32b8a6623
27801293 bytes. Source through 6c01e6d33971f12a34e653f4af1030f69537a1c6. Separate trial50 debug install. Keep prior app and transfer before racing.

Both prototype models share 12 free cuts. Added straight bob, side sweep, loose waves, curly fringe, high ponytail and twisted knot. New cuts use FB9 and replay v7. Kept old identity codes. No stat, camera or timing changes. Retain provisional 0.48 tuning until phone feedback.

94 headless passes including new-cut touch save and replay, three layout widths, recovery and 540 sweep positions. Supplemental FB4–FB9 boundary transfers with full records passed including invalid upper bound rejection. Checked model and hair arithmetic for 23328 IDs. 144 model/face/cut combinations generated distinct cuts per face and model. All 72 legacy torso vertex arrays matched 0.49 exactly. Old/new peak torso vertices 1134/915, one surface each. Headless build medians 13.897/13.996 ms during parallel tests, construction only. Godot 4.8 stable, SDK 36, JDK21, verified v2/v3 signatures, archive, alignment, ARM64, launcher, landscape, icon and scripts.

Pending Galaxy visual inspection especially ponytail/hood and fringe/eyes in motion, Graphics Test and charge feedback. Next expand independently selectable complexion range while preserving previous IDs. Independent facial features and texture choices still open.

## Android 0.51 | 2026-12-30

[Fatebreakers-0.51-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-d565231750c88191a0b1f5b3bb2defec_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-d565231750c88191a0b1f5b3bb2defec_ff42dff4b4d081919d9fd54f2d291234
SHA256 77fdcb06c9cc537220562954310e79cde6e91e279641845d328b5cf7ab71e940
27805389 bytes. Source through eb0bd6563099ced19d3bed591523beafcbafcae9. Separate trial51 debug app. Keep old app and transfer before racing.

Shared portrait palette, 18 free tones including original six. Hair selection now preserves upper tone digits. New tones use FB10 and clip v8, old identities retain their codes. No changes to camera, stats or provisional 0.48 timing.

97 headless checks passed including all swatches at three widths, touch and recovery, replay of new shade and 540 sweep positions. Supplemental tests covered FB4–10 transfers with full records including IDs above 65535, rejection at 69984 and tone arithmetic on every valid ID. Across 432 model/hair/tone combinations with one face per cut, torso geometry matched 0.50, 18 color arrays were distinct per model/cut and 144 legacy color arrays matched exactly. Headless median construction 3.098 ms original tones vs 3.000 ms new, no device inference. Godot 4.8 stable, SDK36, JDK21. Verified ARM64, launcher, landscape, scripts, icon, archive integrity, alignment and v2/v3 signatures.

Next independent facial controls. Texture selection still open. Pending real Galaxy palette, graphics and start timing feedback.

## Android 0.52 | 2026-12-30

[Fatebreakers-0.52-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-8ab5139bd970819191eb83f431bcbd2f_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-8ab5139bd970819191eb83f431bcbd2f_ff42dff4b4d081919d9fd54f2d291234
SHA256 9a4cdcd2457e17a7186a17f89ee692a7e425d47e89082e51d7b51d77ecd9a206
27809485 bytes. Source through 3dc9d9352eb8abdb997044c71351dc327d077d34. Separate trial52 debug install. Transfer before racing and keep old installation.

Appearance > Face Details independently adjusts jaw width, cheek width, nose width, lip fullness and eye spacing. Three settings each, both models. Reset retains other choices. New adjustments use FB11 and clip v9. Defaults keep old IDs. No stat, camera or provisional 0.48 timing changes.

100 clean headless passes on final layout including three widths, touch, reset, recovery, replay, timing and launch. Additional FB4–11 boundary transfers with full records passed. Tested 243 configurations on each of six faces per model (2916 total), distinct vertex hashes per preset, same vertex count and one torso surface, 12 unchanged defaults matched 0.51 exactly. Headless median construction 7.046 ms default and 6.451 ms adjusted under concurrent load, unequal samples, no device inference. Godot 4.8 stable, SDK36, JDK21. Verified ARM64, launcher, landscape, icon, scripts, alignment, ZIP integrity and v2/v3 signatures.

Next independent hair texture options. Pending phone checks for facial proportions, clipping, graphics and charge difficulty. No real-device claim for this build.

## Android 0.53 | 2026-12-30

[Fatebreakers-0.53-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-3d367895fd848191964f461f03c6f930_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-3d367895fd848191964f461f03c6f930_ff42dff4b4d081919d9fd54f2d291234
SHA256 9d432dca9c6a27eea72071ec5a31b9ebed9b21823a0b4445d50f9df78723d008
27809485 bytes. Source through c6eb7d662d16bab9f66ae60f431434d3c89335de. Separate trial53 debug installation. Keep prior app and transfer before racing.

Appearance > Texture cycles Original, Straight, Wavy, Curly and Coily independently of all 12 cuts on both models. Prototype changes to strand geometry, volume and baked highlights retain the defining style. No race modifiers. Face reset preserves texture. New variants use FB12 and clip v10. Prior appearance IDs retain Original.

103 headless passes including touch at three widths, replay, charge timing, recovery and profile. FB4–12 boundaries with full records passed. 720 mesh cases across both models, six face bases, twelve cuts and five settings. 144 Original vertex arrays matched 0.52. Each override adds 308 vertices at build time on the same single torso surface, peak 1134 to 1442. Median headless construction 2.662 vs 3.180 ms, no device inference. Godot 4.8 stable, SDK36, JDK21. Verified ARM64, launcher, landscape, icon, scripts, alignment, archive and v2/v3 signatures.

Next check in-motion clipping, silhouette consistency and preview lighting. Pending S21 FE graphics repeats and human charge feedback. Keep provisional 0.48 tuning unchanged until tested. Future work includes exertion and recovery animation, identity preservation through transformations and full visual parity.

## Android 0.54 | 2026-12-31

[Fatebreakers-0.54-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-547a7ce5911081918f15c8bdb7192e7b_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-547a7ce5911081918f15c8bdb7192e7b_ff42dff4b4d081919d9fd54f2d291234
SHA256 2c591057f429bd28e1d5fc851f0a6aa82196e7f6ae1673e34d8f92c0b2ca11cf
27817677 bytes. Source through e149332e5f20416cecc1aec676f2a89eeafe6119. Separate trial54 debug install. Keep previous installation and transfer before racing.

Choose Trial > Start Practice. Ten standalone starts, next on demand. Snapshot the tenth result before New Set or Exit. Focus loss or Back exits the session. No rewards, records or replay writes. Per-sweep hits, early/late offsets relative to center at 60 Hz, skips, final level and cumulative perfect launches. Practice omits race rendering load. No device latency or human difficulty inference.

106 clean headless passes including touch at 1280/1560/1600, recovery, ten attempts and reset, skip, late press, exit and profile isolation. Compared 0.53 live start to 0.54 practice across 600 ticks for indicator, target and button plus 1260 scoring cases. Exact match. Provisional 29/13/5 accepted ticks (483/217/83 ms), 200/300/400 logical px/s central speeds, one lost lock per mistimed attempt. Godot 4.8 stable, SDK36, JDK21. Verified ARM64, launcher, landscape, icon, scripts, alignment, ZIP and v2/v3 signatures.

Pending Galaxy practice screenshot and live comparison, graphics repeat and hair/clothing silhouette review. Next resume visual clipping checks and recovery animation.

## Android 0.55 | 2026-12-31

[Fatebreakers-0.55-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-fdbcb88f95a48191a5a0f0968e27038d_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-fdbcb88f95a48191a5a0f0968e27038d_ff42dff4b4d081919d9fd54f2d291234
SHA256 66850874113bb220bc80ef8e93447ccb6612bb993f7baf69742f3250715a2b28
27817677 bytes. Source through 2aaaa7605e2cd9076033f21df6b28d81274b1881. Separate trial55 debug installation. Keep prior app and transfer before racing.

All six racers absorb touchdown, lean forward and recover over 5.8 s with planted feet and individual breathing phase. Replay derives age from the first recorded 400 m sample per lane. Clips starting after a crossing use the clip start. Live results continue breathing after the last recorded sample. No profile, replay schema, race scoring, timing or camera changes.

107 headless passes. Full simulated race 61.6825 s, 4738 ticks. 36 reverse seeks matched all six live torso, scarf and limb transforms, exit restored results pose. Sampled both models, 12 styles, five textures, three heights and 71 finish times per combination. Local vertical separation of hair and scarf at least .0396 across 25560 samples. Other contacts still require review. Six pose CPU median 52.3 microseconds baseline vs 87.9 with recovery and history lookup in a headless synthetic benchmark. No phone FPS inference. Godot 4.8 stable, SDK36, JDK21. Verified ARM64, launcher, landscape, icon, scripts, alignment, ZIP and v2/v3 signatures.

Next review in-motion clothing contacts and framing during the finish. Pending S21 FE graphics repeats, practice screenshot and live charge feedback.

## Android 0.56 | 2026-12-31

[Fatebreakers-0.56-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-36ee1661d08c8191a0a1cc5e35713ed0_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-36ee1661d08c8191a0a1cc5e35713ed0_ff42dff4b4d081919d9fd54f2d291234
SHA256 b93972505e9970d6280d6612fcc6b8d7a6b1a26fdc8ca6701c1a2b768f8c2fad
27821773 bytes. Source through 9ff2c7fb70c992398e05ea76ebd92e54b94aeb77. Separate trial56 debug installation. Keep prior app and transfer before racing. Clips stay in old installation.

After a race choose Finish or Watch Finish then Landing. The camera arcs within the player's lane from two seconds before crossing (or earliest available frame) to three seconds after. The view tightens from 63 to 44 degrees. For short clips the pose clock continues on the last recorded positions. Tap to return early or wait for paused replay. Regular replay and Clean Loop lengths unchanged. No charge, profile, live camera or scoring changes.

Godot 4.8 stable and matching template, Java 21, SDK 36. Final isolated run passed 110 headless checks including both models, 540 sweep ticks, loss, recovery, duplicates, practice and replay touches at 1280/1560/1600. An earlier test harness reused a populated save and failed its fresh-start precondition. Use separate fresh XDG_DATA_HOME directories for main, touch and recovery suites, sharing only within recovery. Simulated 61.4994 s race, 4889 ticks. All 301 reverse seeks matched camera and six torso transforms. Minimum camera clearance over projected deck slope 0.953. Nine 120-sample batches gave median headless replay CPU 154.9 vs 157.7 microseconds per sample for normal vs Landing. No device FPS inference. ARM64, launcher, landscape, icon, compiled assets, 16 KB alignment check, archive and v2/v3 signatures verified. Downloaded saved Library copy matched exported bytes exactly.

Next review motion and clothing contacts. Pending Galaxy S21 FE Landing footage, first and repeat Graphics Test, ten-start practice summary and live feel. Keep provisional 0.48 timing pending human evidence.

## Combined locomotion milestone, first source increment | 2026-12-31

William's 0.56 feedback was that climbing looked like hill running and flight looked like sliding uphill with arms out. Finish both systems before offering the next APK. No intermediate playtest needed. Source through f77ffca2c9dae332c088557ea03ff83c6b5a6d00. No package version bump yet.

Replaced the 35 degree ramp with an 83.48 degree wall, 52.5 rise over 6 depth, 60 holds per lane. Course distance stays unchanged. Strength's existing 2 percent per rank speed gain drives faster pulls via recorded distance. Chest and hips pull inward each stroke while the joint solver preserves opposing palm and sole anchors. Wall camera follows the exposed face then rises toward the lip. Updated district depth, gates, wake pitch, water and finish checks for the new world coordinates. Never infer race meters directly from negative world Z beyond 100.

111 clean isolated headless passes including 216 lane contacts plus 216 model and height checks, camera and reverse seeks, charge, recovery, profiles and race outcomes. Initial tests caught old water elevation and an incorrect sign in the landing clearance assertion. Both corrected. Over 9601 interior samples at .01 race meter spacing the largest palm or ankle displacement was .01343 or less, minimum knee or elbow center clearance from the wall plane .217. Seven batches of 600 six-racer poses gave median 302 vs 236 microseconds before and after on a variably loaded host. No GPU or speedup claim.

Next implement dedicated entry catch and lip plant, mantle and dive into water. Current endpoint blends remain provisional. Check wall penetration at both ends and improve visible grip alternation. Then build aerial trajectory, pose, progression, camera and landing with replay parity, full tests and combined Android delivery. Do not ask for intermediate phone feedback. Preserve 0.48 charge tuning and existing avatar parity.

## Combined locomotion milestone, second source increment | 2026-12-31

Through 3b4067cf81fb749ac753dd2ba0ce22074b62111a. Added approach crouch and wall catch over 97–102 m, right hand and opposite sole fixed to the first two holds, then a two-palm press on a new rim, hip vault, reach and dive into swim over 197–202 m. Solving against a fixed target after release caused a sharp elbow reversal. Freeze the release angles before extending. All transforms derive from distance. No race, profile or charge changes.

112 headless passes (44 main, 48 touch, 20 recovery). Fixed the test to measure the sole instead of ankle and to reacquire the rig after appearance swaps. 6012 transition samples across both models and three heights, 1212 reverse seeks. Additional six-lane sweep passed. Sampled palm drift at the rim below .000007 world units. Joint checks do not establish full mesh clearance or rendered quality. Six simultaneous transition poses, nine batches of 300, headless median 144.5 to 235.8 microseconds. Phone performance unknown.

Next work on flight. Keep the approach and landing decks aligned to point(), offset in open air with a continuous trajectory and orient along its tangent. Revisit gate positions, camera, Overdrive trails, visibility and flight assertions. Derive skill from recorded data or explicitly persist it with backward compatibility. Retain the baseline Graphics Test and profiles. No new APK until both systems integrated. Then verify, save and retrieve exact Library bytes and request combined S21 FE feedback.

## Android 0.57 | 2026-12-31

[Fatebreakers-0.57-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-f7228a3405e88191933108bedeb0eed8_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-f7228a3405e88191933108bedeb0eed8_ff42dff4b4d081919d9fd54f2d291234
SHA256 f3470f94f664e4a9b25b883f72e2952e936677b022517a6c2a09e2468c737fe3
27829965 bytes. Source through f014858e0352d09d520e87b6fe6b55889f30ba83. Separate trial57 debug installation. Keep prior app and transfer before racing. Clips stay with the old install.

Combined prototype includes both wall increments above. The flight corridor between decks now bends laterally and accelerates into two drops (7.7 and 8.7 world units) with a 24.7 unit climb between. Pitch and yaw follow the route, with banking, asymmetric reach, swept arms on dives, more novice corrections and stronger elite climbs. Agility retains its existing race effect. Clip v11 captures rank for replay after retraining. Versions 1–10 use novice flight. Profile format, charge and scoring remain unchanged. Camera, gates and boost trails follow the new path. Initial clearance test found a marker blocking the camera. Lowered beacons along the flight route.

113 clean headless passes (45 main, 48 touch, 20 recovery), including six lanes, both models at ranks 0/5/10, 6006 flight poses, 1506 reverse checks, landing deck ankle clearance, wall transitions and contacts. Additional full race with 193 reverse camera/wrist checks at saved rank 10 after resetting live rank. Eleven alternating 300-step six-flyer batches measured median 317.6 vs 419.6 microseconds for old vs new path and poses on a busy headless host. No GPU or phone FPS claim. Godot 4.8 stable, JDK21, SDK36, build tools 36.1.0. Verified ARM64, launcher, landscape, compiled assets, archive, alignment and v2/v3 signatures. Retrieved Library copy matched byte for byte.

Pending William's S21 FE installation, visual judgment on catch, mantle, dive and flight, first and immediate repeat Graphics Test. Retain provisional timing pending practice feedback. Next review full mesh clearance and perceived speed, camera visibility in separated fields and device feedback. Continue broader roadmap. No public release.

## Flight sightlines | 2027-01-01

Source increment 4f274f8499b59a4cd39513fa2754e6586380b96a after 0.57. A near-lane opponent 1.5 m ahead almost completely aligned with the player at 342.8 m. The camera now favors the downhill side using the grade over eight meters, rising up to 2.7 more units. Deterministic from distance, unchanged race and replay format. Include in the next meaningful APK. The 0.57 download predates this fix.

An identical headless sweep across 501 flight distances and 25 rival offsets from -6 to +6 m reduced samples with rival chest center within .4 units of the camera-to-player chest segment from 191 to zero of 12525. Minimum clearance .030 to .747. These are centerline proxies only. No rendered occlusion or phone claims. Permanent regression covers 1206 formations, three near lanes, framing and continuity. Corrected camera test variable types after initial parse failure. Final 114 passes with no logged errors or warnings. Eleven alternating 2000-call headless batches for track_field with fixed rider transforms and changing distances measured median 15.17 vs 23.17 microseconds under concurrent load.

Next inspect mesh and clothing clearance at launch and landing, and retain 0.57 device feedback as pending. Keep current timing until human evidence.

## Character fidelity, first visual source increment | 2027-01-01

William installed 0.57 and explicitly liked the climbing and flying overhaul. His latest unrecorded Galaxy S21 FE Graphics Test screenshot was reported at 2340×1080, average process FPS 60.1, longest interval 24.0 ms, zero >50 ms. He also supplied a screen recording and approved the visual roadmap (character fidelity, fluid contacts and animation, environment, awakening, cohesive interface). This is user-supplied prototype telemetry and visual feedback, not GPU frame timing. The flight sightline fix above is retained. Retain prior charge tuning until new practice feedback.

First source-only character pass: reshape the face with intermediate chin/jaw/cheek/temple sections, sculpted nose bridge/tip, nostril shading, rounded ears, tapered outlined eyes and smaller irises; contour the jacket pelvis, waist, ribs, shoulders and waistband, and taper the cargo thighs, calves, sleeves and forearms. Original palette, appearance codes, face controls, haircuts and textures, skeletal anchors, both models, motion, charge, gameplay and profile/clip formats are unchanged. One static ArrayMesh surface per joint, no extra materials or per-frame geometry. This is an incremental stylized mesh improvement, not final character art.

Godot 4.8 headless verification: 115 passes (47 main, 48 touch, 20 recovery) with no logged errors or warnings. Added permanent 120-case mesh regression spanning both models, 12 cuts, 5 textures, varied skin, facial settings, builds and heights. Supplemental old/new comparison: 120 looks × 13 distances, 1,560 exactly matched torso and ten limb transforms; 12 ArrayMesh surfaces per rig before/after, sampled full-rig peak 3,284→4,068 triangles. Default six-torso count 8,624→10,064 (cap 10,400; initial higher-detail experiment exceeded the budget and was reduced). Single alternating construction sample per look gave median 5,391→3,463 μs under varying host load; no GPU or phone-performance inference. CPU software projection of actual mesh arrays inspected front/three-quarter views for both default bodies; morphology improved but cloth joins, hands, shoes, expressions and hair still need work. Not an in-engine rendered or device screenshot.

This execution environment lacks Android SDK, build tools, matching export templates and functioning display server. No new APK or version bump; verified 0.57 remains the current install. Next refine the original character art (clothing joins, boots, hands, hair silhouette, expressions and material/light presentation) while preserving the proven motion, inspect actual in-engine renders and mobile cost when available, and export/verify a meaningful new APK in the equipped build environment. Continue the approved animation, environment, awakening and UI phases in order. No public release.

## Android 0.58 | 2027-01-01

[Fatebreakers-0.58-debug.apk](https://chatgpt.com/library?file_id=libfile_fde3_f-eff190c1bedc81919103fc08144084b2_ff42dff4b4d081919d9fd54f2d291234&account_id=personal)
Library ID libfile_fde3_f-eff190c1bedc81919103fc08144084b2_ff42dff4b4d081919d9fd54f2d291234
SHA256 a85a8686c027cb21b2f04b3a2d6925614191ad3227e3c11926fa4196a99c776b
27838157 bytes. Source through b3d14547e37616b453ac4d7472ebc9253068269e. Separate trial58 debug installation. Keep prior app and transfer before racing. Clips stay with the old installation.

Includes post-0.57 flight sightlines and first character pass above. Added mirrored thumbs, curled knuckles, layered laced high-tops and sole alignment to the sloped landing surface. Initial mesh exceeded 4200 triangles. Reduced hidden and narrow cuff and pocket facets. Sampled peak now 4188 across 120 looks with 12 static surfaces per rig. 1680 before/after pose comparisons matched torso and ten limb transforms exactly. Landing deck reference-plane penetration across both default models from 390 to 400 m sampled every .05 m improved from .08435 to .00314 units worst case, .08295 to zero at finish. Mesh-only alignment resets on reverse seek. Fourteen 600-step headless pose batches measured median 38.4 vs 33.9 microseconds under variable load. No phone inference.

116 passes (48 main, 48 touch, 20 recovery), no final logged script errors or warnings. Inspected software projections of actual mesh arrays on both bodies. Virtual display could not open a socket. In-engine appearance, physical install and phone performance pending. Godot 4.8 stable, matching Android templates, Java 21, SDK36, build tools 36.1.0. Verified v2/v3 signatures, 16 KB alignment check, archive, launcher, landscape, ARM64, compiled assets and byte-identical Library download.

Next refine hair silhouettes and expression, cloth joins and player readability. Preserve face independence, cross-model parity, timing and traversal. Request a short recording for motion and separate unrecorded Graphics Test for process intervals. Keep 0.57 user evidence above distinct.

## Hair silhouettes | 2027-01-01 | source after 0.58

Android branch 92a5af01847fb7f5d486aa3a5f436150aad0181c. Varied curl height, direction and baked highlights deterministically across coils, afro, puffs, fringe and knot. Tapered and bent the locs with 28 triangles per strand (previously 32), wrapped braid roots around the temples, adjusted bob, side sweep and ponytail tips. No new saved fields, per-frame work or surfaces. All styles and textures remain available on both bodies. Prototype art.

Godot 4.8 headless isolated tests passed 48 main, 48 touch and 20 recovery with no logged warnings or errors. 120 looks across both bodies retained peak 4188 triangles and 12 joint surfaces. Reviewed before/after software projections of 12 portrait meshes. Separate geometry probe found zero frontal hair intersections at 480 sampled eye centers per revision (12 cuts × 5 textures × 2 scalp widths × 4 eye positions). These checks leave moving camera angles and phone performance unverified.

SDK and matching Android templates absent here. No new APK. Keep 0.58 as latest verified package. Next focus on expression and cloth joins, review both models in motion and wide shots before packaging the next visual milestone. Preserve 0.57 locomotion and existing gameplay.

## Android 0.59 | 2027-01-01 | character expression and clothing

Fatebreakers-0.59-debug.apk (27838157 bytes), com.hubcitygames.fatebreakers.trial59, version 59. Source through a4620c313a409234911ed24360833b91a408f870.
SHA-256 9075b7eb80c9cbde149800b5493e81be89a66309f57e264c249d533c3d9d4c7c
Library libfile_fde3_f-fed24109b9a081918a6dd2d624090df4_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000e03491fd96ecff6c7102089e, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-fed24109b9a081918a6dd2d624090df4_ff42dff4b4d081919d9fd54f2d291234&account_id=personal
Saved copy retrieved into a fresh directory, hash and byte comparison matched. Separate installation. Keep the old app for clips and copy TRANSFER into the empty new profile before racing.

Includes hair pass above. One normalized facial blend shape on the existing torso changes brows, eyes and mouth with set tension, exertion, awakening and recovery. Race distance and existing clocks drive it for repeatable seeks. Refit front/back webbing and pouch, revised strap after software mesh preview showed clipping. Reviewed neutral and focused projections for both bodies. These are prototype assets. No balance, camera, profile schema or traversal changes.

Godot 4.8 stable with matching templates, Java 21, SDK 36 and build tools 36.1.0. Final isolated tests 48 main, 48 touch, 20 recovery with no logged errors or warnings. 120 looks checked for localized expression, reverse seek and reset, 12 joint surfaces, peak 4180 triangles (was 4188), six default torsos 9960. Headless pose benchmark with rigs in scene tree, 12 alternating measured batches of 600 poses per revision, median 99.78 before vs 99.12 microseconds after under concurrent load. Excludes rendering and Android blend shape cost. Verified archive, v2/v3 signatures, 16 KB zip alignment, ARM64 only, launcher alias, landscape and compiled project assets.

Pending S21 FE install, visual review and unrecorded Graphics Test against 0.57 baseline. No new phone or GPU timing evidence. Next inspect player readability in wide shots and natural running and water contacts while preserving wall and flight work. Retain broader roadmap.

## Android 0.60 | 2027-01-01 | planted running stride

Fatebreakers-0.60-debug.apk (27838157 bytes), com.hubcitygames.fatebreakers.trial60 version 60. Source through 3559ea07fd38e6fbd495c3cde5907120909d0a60.
SHA-256 f2b0041df0eb694d2e29fae5ac4f981ee87dda97b712bc5ae5c1bd6327c7ebe4
Library libfile_fde3_f-785ba72ed1848191809f38f5dc74a4c4_ff42dff4b4d081919d9fd54f2d291234, backing file_0000000069e89212971226af318b3eb9, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-785ba72ed1848191809f38f5dc74a4c4_ff42dff4b4d081919d9fd54f2d291234&account_id=personal
Saved download independently retrieved and byte-compared successfully. Separate debug install. Copy TRANSFER code into empty profile before racing and keep previous install for clips.

Opening road now uses two-link leg solves and alternating fixed 0.64 m stance intervals, heel lift, knee drive and ankle pitch with hip compression and a pre-wall gather. Kept original cadence and distance clock, movement personality, profile and race rules. Reviewed 12 side projections of actual leg joints. Headless reference-plane sampling over 7084 planned contact samples on the two default models reduced worst longitudinal offset from 0.072133 to 0.000011 and vertical offset from 0.134137 to below 0.000001 world units. This comparison is against the intended stance anchors and excludes charge release overlays. 6062 before/after pose pairs from 97 through 400 m matched root, torso and ten limb transforms exactly. Optimized full street branch matched 1942 pre-optimization pose samples. Two alternating old/new street benchmarks of 12 measured 600-pose batches per revision gave median microseconds 15.02/14.89 and 160.58/147.64 under highly variable load. No phone speed inference.

Final isolated Godot 4.8 suite logged 117 passes (49 main, 48 touch, 20 recovery), no errors or warnings. Includes 10632 stance checks across six looks, heel/toe clearance through 97 m and knee continuity. Wall-to-run seek now checks restored moving ankle transform. Matching templates, Java 21, SDK 36, build tools 36.1.0. Verified v2/v3 signatures, 16 KB zip alignment, archive integrity, ARM64, launcher, landscape and compiled assets. ADB daemon unavailable after export. S21 FE installation, in-motion review and process telemetry pending. Next assess swim stroke and wake cohesion, preserve wall and flight work, then review player prominence in wide shots and continue approved roadmap.

## Android 0.61 | 2027-01-01 | swim and collar

William played 0.60 and reported improved running with a bounce from foot to foot. No new performance measurements. He identified the stick-like flapping back accessory and agreed to remove unnecessary attachments and make earned fabric react naturally. Kept the running motion. Replaced universal rigid scarf with a fitted folded collar and four independently earned short split-hem tabs with anchored tops, ripple and terrain/Overdrive response. Rivals have no trailing tabs. Preserved record eligibility, transfer and colors.

Fatebreakers-0.61-debug.apk (27842253 bytes), com.hubcitygames.fatebreakers.trial61 version 61. Source through bd941a8edd943e39976947b91ab81115f4a3dce0.
SHA-256 d5f47dac61183e6e682a2b69b21835c7fa2ed9e0a0818f169f065687aea00996
Library libfile_fde3_f-450c522be78481918043b63009a20ce8_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000d1289210852cab6f22d5518f, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-450c522be78481918043b63009a20ce8_ff42dff4b4d081919d9fd54f2d291234&account_id=personal
Retrieved saved bytes and checked SHA-256 and byte equality. Prior Library navigation sometimes opened an empty chat. Use actual APK bytes. Keep old install for clips and copy TRANSFER into fresh app before racing.

Slower reach into the water, stronger pull, elbow-led recovery and stroke pulses carried downstream by the same 20 foam instances per racer. Across 3600 hand samples on six lanes the above-water elbow-lead criterion (hand >.03 above water, elbow >.05 above hand) rose from 180 to 714 samples. Forward submerged reach samples rose from 260 to 278. Across both models 6084 sampled poses outside the swim interior matched 0.60 exactly for root, torso and limbs.

Final isolated Godot 4.8 tests logged 118 passes (50 main, 48 touch, 20 recovery), no warnings or errors. Includes reverse seek, pinned hems at the collar, both bodies and three heights, original movement and profile checks. Peak base rig 4184 triangles across 120 looks. Headless 12 alternating batches of 600 swimming poses with four ribbons measured median 70.07 to 86.11 microseconds per rig after other jobs ended and 187.54 to 224.47 under concurrent load. Increased cost needs monitoring, no GPU or phone inference. Godot 4.8 matching templates, SDK 36, Java 21, build tools 36.1.0. Verified archive, 16 KB ZIP alignment, v2/v3 signatures, ARM64, landscape, launcher and compiled assets. ADB daemon unavailable. S21 FE install, unrecorded Graphics Test and visual inspection pending. Next review swimmer/cloth performance and player readability in wide shots, then course scenery and awakening visuals.

## Android 0.62 | 2027-01-01 | wide-shot player framing and wake cost

Fatebreakers-0.62-debug.apk (27842253 bytes), com.hubcitygames.fatebreakers.trial62 version 62. Source through 60759856d65df0c8f3288848defdd5be6eda7fc7.
SHA-256 27d41b863de06085f40001065315c7356b79e38401563079c51758e9c6ca298d
Library libfile_fde3_f-57850e645d008191a5f0e29998895f18_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000d60c921290122ed682ab64cd, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-57850e645d008191a5f0e29998895f18_ff42dff4b4d081919d9fd54f2d291234&account_id=personal
Retrieved the saved APK independently and verified SHA-256 and byte equality. Use actual download bytes. Keep old install for clips and copy TRANSFER into empty profile before first race.

Move the camera closer along the player's sightline in road, channel and flight pack shots. Preserve the wall view, opening, finish, full rivalry framing and original angles. An initial version crowded the adjacent flight rival. Squared the fade during close passes and preserved the existing crossover bounds. New projection test uses 4.9% of viewport height per meter at the chest during the full push (initial 6.2% estimate exceeded the measured 5.0% minimum). In a 2340×1080 headless SubViewport, mean pixels per camera-facing meter at player chest across 100 even-field samples per stage changed from 41.53 to 51.01 road, 61.99 unchanged wall, 39.61 to 51.32 swim, 46.35 to 53.28 flight. This is a geometric projection proxy. No new phone measurements.

Split hand spray from wake calculations, reused transforms and initialized static droplet colors once. All 58,680 sampled foam centers matched 0.61. Twelve alternating headless 600-pose swimming batches across six rigs without earned tabs gave median 75.83 to 58.87 microseconds per pose after export and 235.75 to 229.99 under load. Rendering excluded. No GPU or phone speed claim.

Final isolated 119 passes (51 main, 48 touch, 20 recovery), no errors or warnings, including 1602 pack shots across both models plus reverse seeks. Godot 4.8 matching templates, SDK 36, Java 21, build tools 36.1.0. Verified v2/v3 signatures, archive, 16 KB ZIP alignment, ARM64, launcher, landscape and compiled project assets. ADB daemon unavailable. Physical S21 FE install, readability and unrecorded Graphics Test pending. Next add course scenery and lighting detail under existing camera and geometry constraints. Preserve later power-linked awakening and UI plans.

## Android 0.63 | 2027-01-01 | Dusk basin

Fatebreakers-0.63-debug.apk (27846349 bytes), com.hubcitygames.fatebreakers.trial63 version 63. Source through 80aae8040caf20b93df1f61cba992785d855f827.
SHA-256 0b65e1e6dd40625e728ad98b050d632196e94535a0508873a52776cdc1e338a7
Library libfile_fde3_f-b1dda576f4488191aacad3c8dabc6107_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000aec8920997136ccda5006d16, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-b1dda576f4488191aacad3c8dabc6107_ff42dff4b4d081919d9fd54f2d291234&account_id=personal

Retrieved the Library file and compared every byte and SHA-256 to the signed export. Separate debug key and install. Keep old install for clips and use TRANSFER on the empty profile before racing.

Added one static panorama with two parallax ridges, spires and a warm sun. Baked cool base shadows and warm upper accents into tall structures, added 12 road lamps and broken painted reflections clear of crosswalks. No dynamic lighting or new per-frame scripts. Road triangles 4684 to 5380, remaining districts unchanged at 3702, 4044, 5436. Separate sky 1440. In 31 alternating headless samples after three warmups per version, median one-time construction and disposal of four District meshes plus the new sky when present went from 15.551 to 20.887 ms in isolation (28.861 to 37.894 under load). Rendering excluded.

Godot 4.8 stable with matching templates, SDK 36, build tools 36.1.0 and Java 21. All 120 checks passed without errors or warnings (52 main, 48 touch, 20 recovery), including both models, camera clearance, reverse seeks, launch and replay. APK v2/v3 signatures, 16 KB ZIP alignment, archive, ARM64, launcher, landscape and compiled project assets verified. ADB unavailable. No phone or rendered frame verification. Check sky seams, lamp shimmer, player contrast during flight and Graphics Test first/repeat on S21 FE. Next focus on the original power-linked awakening effect, preserving player readability, then UI. Keep the broader roadmap.

## Android 0.64 | 2027-01-01 | Limit Breaker

Fatebreakers-0.64-debug.apk (27850445 bytes), com.hubcitygames.fatebreakers.trial64 version 64. Source through 9fb276801a749250ee9e0eae509679779fb806c4.
SHA-256 a2f2b0dfeade7549c7dcdc5bd321d090ad9e13f8d35f6ed5adc8ac5e3d360f56
Library libfile_fde3_f-015c5f91b3e08191ab9ec9c3f58d1b7f_ff42dff4b4d081919d9fd54f2d291234, backing file_0000000087e8920b91be34cfa0635ac2, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-015c5f91b3e08191ab9ec9c3f58d1b7f_ff42dff4b4d081919d9fd54f2d291234&account_id=personal

Retrieved Library copy, verified hash and byte equality. Separate debug install and key. Keep old install for clips. Use TRANSFER into empty profile before racing.

Replaced the solid yellow torus and box sparks with one 72-instance additive mesh (576 triangles). Six violet branches contract, flash and break into gold streaks behind the player. This visual is specific to Limit Breaker. Live, preview and replay share the same 2.5 s timeline, existing camera and simulation. No profile, movement, balance or reward changes.

121 clean headless passes (53 main, 48 touch, 20 recovery) including 151 forward/reverse phases. External headless check of 150 preview poses per model kept the upper body reference in frame and at least 0.519 units ahead of the effect plane. Alternating 21 measured batches of 150 cinematic.sample calls per version after three warmups gave median 92.3 to 107.9 microseconds per call on a repeat run. Excludes old torus updates, GPU and rendering. Godot 4.8 stable, matching templates, Java 21, SDK 36 and build tools 36.1.0. Restored missing Android command line tools and passed export, v2/v3 signatures, archive, 16 KB ZIP alignment, ARM64, landscape, launcher and compiled awakening assets. No ADB device available. S21 FE visual check of additive brightness, silhouette and replay, and first/repeat Graphics Test still pending. Next improve UI hierarchy and player readability under the existing camera and touch constraints. Keep broader roadmap.

## Android 0.65 | 2027-01-01 | Wide-shot player identification

Fatebreakers-0.65-debug.apk (27854541 bytes), com.hubcitygames.fatebreakers.trial65 version 65. Source through 35891bd864c2347d4671af37b009d9e1de0237be.
SHA-256 c70071a67b92b3b97944a8e03eff0050dab2b58e6f4ad4132e76b4b491efd077
Library libfile_fde3_f-3dd52478c71c81918424267cb694eb78_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000cba891fa8ef53a75d4f6567d, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-3dd52478c71c81918424267cb694eb78_ff42dff4b4d081919d9fd54f2d291234&account_id=personal

Read back the saved file and confirmed byte equality and SHA-256. Separate debug key and install. Keep previous build for clips and use TRANSFER into the empty profile before racing.

Linked the map's highlighted player lane to a red and white downward crest projected above the player's torso. The marker fades as the camera moves in, stays off during launch, awakening, landing close-ups and clean playback, and ignores touch. Added active terrain shading, course divisions and player progress fill. No simulation, camera, timing, profile or replay format changes.

Godot 4.8 stable and matching templates, Java 21, SDK 36 and build tools 36.1.0. Passed 53 main, 48 touch and 20 recovery checks without warnings or errors. Expanded 1602 pack projections with marker alignment and seek checks. External test at 1280, 1560 and 1600 by 720 across both models sampled 2406 positions, 2244 with marker present, zero intersections with map, action or transport when shown. Headless 31 batches of 40 map draw calls, median per call 20.175 to 36.925 microseconds after export, plus 2.84 microseconds median for locating the player. No GPU timing. Verified signatures v2/v3, 16 KB ZIP alignment, archive integrity, compiled map and race, ARM64, launcher and landscape. ADB unavailable. S21 FE visual readability and first/repeat Graphics Test pending. Next bring the live race status and Overdrive feedback into the same visual style while preserving button targets and replay text compatibility.

## Android 0.66 | 2027-01-01 | Live race dashboard

Fatebreakers-0.66-debug.apk (27854541 bytes), com.hubcitygames.fatebreakers.trial66 version 66. Source through 26d98ca9433353d2cda6c977f399f0e87559c4d9.
SHA-256 1ac397fe7d82669b409910fdfa76455843d06d95df0b1b764384be77c3eb2dad
Library libfile_fde3_f-a1fddcd2aa7c8191a16f9abea00d749a_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000a20491f5ba00d54b152363f7, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-a1fddcd2aa7c8191a16f9abea00d749a_ff42dff4b4d081919d9fd54f2d291234&account_id=personal

Retrieved the saved file, checked SHA-256 and byte equality. Separate debug install and key. Keep prior install for saved clips. Use TRANSFER on the empty profile before racing.

William noticed the background difference in 0.63, questioned why awakening appeared only in Graphics Test and described 0.64 as more dramatic but a little dull. Graphics Test always previews it. The unchanged live rule triggers once per profile when behind a rival at or after 300 m. The dashboard shows first awakening eligibility, active +45% surge or previous awakening, rank, terrain, distance and hazards. Overdrive distinguishes ready, hazard opportunity, active countdown and spent. Original clip text and race math retained.

124 clean headless passes (53 main, 51 touch, 20 recovery) including 1280/1560/1600 widths. Additional synthetic race checked trailing before 300 m, leading at 300, falling behind afterward, cinematic, surge, spent boost and retry without another awakening. Status text 432 of 484 logical pixels. Median new status update 4.044 microseconds across 31 batches of 1000 calls under load, excluding rendering. Godot 4.8 stable and matching templates, SDK 36, build tools 36.1.0, Java 21. Verified v2/v3, 16 KB ZIP alignment, archive, launcher, landscape, ARM64 and new dashboard strings in compiled race.gdc. No ADB device. S21 FE layout, saturation and repeat Graphics Test still pending. Next address feedback on dramatic impact through transformation pose, contrast and release timing while preserving identity, visibility and replay.

## Android 0.67 | 2027-01-01 | Limit Breaker impact

Fatebreakers-0.67-debug.apk (27858637 bytes), com.hubcitygames.fatebreakers.trial67 version 67. Source through 30ada292ac20197bf5f27592c90e007277854034.
SHA-256 2d1b8a168159387ac29bf5317f2ca9fd74e34e941f4b34a4d3535f157522140f
Library libfile_fde3_f-2fdccab7a3b08191b599a7e1792a66bf_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000a3a0922f97d03d7779ec0c30, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-2fdccab7a3b08191b599a7e1792a66bf_ff42dff4b4d081919d9fd54f2d291234&account_id=personal

Retrieved the saved Library bytes and confirmed byte equality and SHA-256. Deliver the APK directly. Keep prior install for clips and use TRANSFER into empty profile before racing. Separate debug key and install.

A tucked brace, twisting chest release and staggered arm extension replace the static spread at peak. Mantle opens over 0.40 s instead of 0.85 s. Camera pulls back in two stages and the violet background shade fades behind the player as energy turns amber. Same 2.5 s timeline, conditions, boost and replay data.

125 clean headless passes (54 main, 51 touch, 20 recovery). Compared 150 forward and reverse poses per model including torso, elbow, knee, camera and shade. External projection of the face reference at five flight distances stayed between y 224 and 487 in a 1560 by 720 viewport. Two runs of 17 alternating 150-frame batches measured median pose, mantle and cinematic sampling at 95.98 to 110.13 and 155.60 to 163.77 microseconds per sample respectively. Rendering excluded. New translucent shade is a 32-triangle fan, phone fill cost unknown.

Godot 4.8 stable with matching templates, SDK 36, build tools 36.1.0 and Java 21. Verified signatures v2/v3, archive, 16 KB ZIP alignment, ARM64, launcher, landscape and compiled assets. ADB unavailable. Check contrast, release impact and first/repeat Graphics Test on S21 FE. Next examine how the transformation carries into flight and return to normal gameplay while preserving player readability and one fixed aura.

## Android 0.68 | 2027-01-01 | Limit Breaker to flight

Fatebreakers-0.68-debug.apk (27862733 bytes), com.hubcitygames.fatebreakers.trial68 version 68. Source through e448a4355c4781682fff225b512f687b2b4df35f.
SHA-256 125bc03a0bb6bcbc66cc83ad64fea48db2fc0c99cf4181244002cc00141d8b4f
Library libfile_fde3_f-87574a76c3b081919048f1195fff40cd_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000bbf89212a12a74ca691153a5, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-87574a76c3b081919048f1195fff40cd_ff42dff4b4d081919d9fd54f2d291234&account_id=personal

Retrieved Library bytes and verified SHA-256 and byte equality. Deliver actual APK. Separate debug key and install. Keep previous install for clips and use TRANSFER before racing.

Orbit to the current field camera over 0.875 s while fading bars and title. Sweep crystal fans back into flight, return to spread before landing. No extra aura, race math, timing or save changes. Initial exit test found residual body movement on a close shot. Eased the last 0.22 s of pose weight and reran all checks. Across 12 fixed fields (six distances, both models), worst final camera position step went from 14.219 scene units with old camera code on current poses to 0.000090. Largest step during the new exit was 0.536 or less. Face framing and reverse seeks passed.

126 clean headless passes (55 main, 51 touch, 20 recovery). Median cinematic sample with camera reset across 17 alternating 150-frame batches after export rose from 132.05 to 151.02 microseconds. Rendering excluded. Godot 4.8 matching templates, Java 21, Android SDK 36, build tools 36.1.0, v2/v3 signatures, ZIP integrity and 16 KB alignment, ARM64 landscape, launcher and compiled assets verified. ADB unavailable. Check phone camera comfort, fan clearance and Graphics Test first/repeat. Next address the transition into the cinematic, including rival occlusion in packed flights.

## Android 0.69 | 2027-01-01 | Limit Breaker entrance

Fatebreakers-0.69-debug.apk (27862733 bytes), com.hubcitygames.fatebreakers.trial69 version 69. Source through 38be173dd44d470f895177c566ec807dcca7dfcf.
SHA-256 bfda9c69d5dd6f56b8c5ae21735023d755dd74f7b19c1787275229a90319aec1
Library libfile_fde3_f-a86bad4729188191b7f2becd6512603c_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000a14091f5b3a7fabe1090a536, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-a86bad4729188191b7f2becd6512603c_ff42dff4b4d081919d9fd54f2d291234&account_id=personal

Retrieved saved bytes and verified SHA-256 and byte equality. Separate debug install and key. Keep previous install for clips and use TRANSFER before racing.

Start from the actual field camera, move inside the lane before orbiting, then complete the turn before widening again. Fade captions and bars during entry. No hidden racers or changes to gameplay, profile, clip format or cinematic duration. A first attempt passed too near a rival. Tightening the intermediate radius to 1.98 raised minimum rival chest clearance to 0.931 scene units across 5400 poses (two models, six distances, three adjacent offsets, 150 ticks). Face and chest reference points stayed in view. This geometric test does not rule out limb or scenery occlusion. Largest initial jump from the same frozen field dropped from 19.566 to 0.000016 scene units. Maximum single step 0.738.

127 clean headless passes (56 main, 51 touch, 20 recovery). Median cinematic sample with camera reset across 17 alternating 150-frame batches under load was 56.62 to 58.59 microseconds, rendering excluded. Godot 4.8 matching templates, SDK 36, Java 21, build tools 36.1.0. Verified v2/v3, ZIP integrity and 16 KB alignment, launcher, ARM64, landscape and compiled assets. ADB unavailable. Physical camera comfort, contrast and first/repeat S21 FE Graphics Test pending. Next focus on character close-up expression and eye direction during the brace and release while preserving customization and model parity.

## Android 0.70 | 2027-01-02 | Limit Breaker expression

Fatebreakers-0.70-debug.apk (27866829 bytes), com.hubcitygames.fatebreakers.trial70 version 70. Source through 7b0857afb9fbe6524437e37add9cbe7d9d5aba29.
SHA-256 8e09244dca7d6c23fe9d1b685d69354c6195674972bb092e87d7bc56cbb98e27
Library libfile_fde3_f-7301d29497748191af7d0fef78d0f7c7_ff42dff4b4d081919d9fd54f2d291234, backing file_00000000ff609206885b781f989a1521, version 0.
https://chatgpt.com/library?file_id=libfile_fde3_f-7301d29497748191af7d0fef78d0f7c7_ff42dff4b4d081919d9fd54f2d291234&account_id=personal

Retrieved the saved copy and checked SHA-256 and byte equality. Separate debug install and key. Keep prior installation for clips and use TRANSFER before racing.

Two player-only facial targets compress lids, knit brows and tighten lips into the brace, then lift the gaze with both catchlights and open the mouth on release. Uses the existing 2.5 second awakening clock. Rivals retain Resolve alone. Gameplay, timing, camera, profiles and clips unchanged. Prototype art.

127 headless passes with no errors or warnings (56 main, 51 touch, 20 recovery). Tested 120 appearances, maximum 4184 triangles across 12 joint meshes, both models at 151 samples forward and backward with normalized weights and matching seeks. Median headless player pose cost rose from 72.53 to 76.64 microseconds across 17 alternating 150-sample batches under load. Excludes rendering and GPU memory cost.

Godot 4.8 stable and matching templates, SDK 36, build tools 36.1.0 and Java 21. Installed missing command line tools and re-exported successfully. Verified v2/v3 signatures, ZIP integrity, 16 KB alignment, ARM64, landscape launcher and compiled assets. ADB unavailable. Pending S21 FE close-up readability, first and repeat Graphics Test process telemetry. Next check the camera and light on the eyes across hair silhouettes and skin tones, then improve directional face lighting for the awakening without losing identity or adding per-racer lights.
