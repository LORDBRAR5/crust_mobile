# CRUST MOBILE — Bluebox Studios

This is the isolated Godot game project. It does not replace or modify the existing AtxCloud control-plane application.

## Current playable build

The current branch contains an offline third-person combat build with:
- Foundry arena geometry, collision, lighting and cover.
- A low-poly operator model with procedural limb movement for the local player and enemy bots.
- Switchable first-person / third-person camera, aim-down-sights zoom, a first-person weapon viewmodel, hitscan firing, automatic fire cadence, ammo and reload.
- Mobile virtual joystick, touch look, firing, jumping, reloading, FPP/TPP and aim controls, plus keyboard/mouse controls. Camera sensitivity is configurable and saved locally.
- A training range with five damageable targets and a clear condition.
- A five-minute offline TDM mode with four AI opponents, line-of-sight checks, strafing, damage, eliminations, respawns, team score and match results.
- SOULS and SANDS naming rules and the victory phrase WIN O WIN CHAMPION.

**This is not yet a finished commercial game.** The current TDM opponents are AI, not internet players. The current build is a local offline combat slice, not the final online release. There is no online matchmaking, hosted authoritative server, account login, friends/lobby service, saved progression, real currency wallet, battle royale mode, finished production art/audio, or verified release build. The procedural character and arena art are functional placeholders for the final asset pipeline, not final-quality art.

## Android target
- Godot 4.7.2 / GDScript
- Compatibility renderer (OpenGL 3)
- Android minimum API: 24 (Android 7.0)
- ARMv7 (`armeabi-v7a`) and ARM64 (`arm64-v8a`) enabled in the Android export preset
- CI attempts a debug APK export and stores it as a GitHub Actions artifact when successful. A debug APK is not a Play Store release and still requires installation and device testing.

## Open locally
1. Install Godot 4.7.2 and Android export templates.
2. Import this folder as a project.
3. Run `project.godot`.
4. For Android, configure the Android SDK/JDK in Godot and select the `Android` export preset.

## Zero-cost infrastructure policy

The offline game must remain playable without a paid backend. Online multiplayer needs a separate server-authoritative service and hosting. Supabase may be used for account/profile/progression metadata only after a separate project is provisioned and free-tier limits are checked. Never embed service-role credentials in the APK. Do not reuse or modify unrelated existing Supabase projects.

## Validation

GitHub Actions imports the project, loads the main scene and attempts an Android debug export. A successful headless load confirms parsing and scene loading only; an APK artifact confirms export only. Neither proves runtime gameplay, online multiplayer, performance, or compatibility on a physical Tecno KE5. Those require actual device testing.
