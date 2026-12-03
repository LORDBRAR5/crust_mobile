# CRUST MOBILE — Bluebox Studios

This directory is the isolated Godot game project. It does not replace or modify the existing AtxCloud control-plane application.

## Current status

The project now has a Godot 4.7.2 third-person practice prototype with a procedural Foundry-style range, keyboard movement, mobile on-screen movement/fire/reload/jump controls, touch-drag camera input, a simple hitscan weapon, ammo/reload loop, five static practice targets, and a local target-clear victory banner. The menu identifies SOULS (premium currency / UC-equivalent) and SANDS (standard currency / BC-equivalent), and uses the phrase WIN O WIN CHAMPION.

This is still an offline prototype, not a finished battle royale, production TDM match, or release APK. Online matchmaking, authoritative servers, account/profile persistence, real currency transactions, production character rigs, full maps, audio, animation, and Android export/device validation remain incomplete.

## Toolchain
- Godot 4.7.2
- GDScript
- Compatibility renderer (OpenGL 3)
- Android export target planned: armeabi-v7a and arm64-v8a
- Minimum Android API target: 24 (Android 7.0), pending device verification

## Open locally
1. Install Godot 4.7.2.
2. Import this folder as a project.
3. Run project.godot.

## Zero-cost infrastructure policy

The client must remain playable without a paid backend. A separate server-authoritative multiplayer service is planned. Supabase may be used for account/profile/progression metadata only after a separate project is provisioned and the free-tier limits are checked. Never embed service-role credentials in the APK. Do not reuse or modify unrelated existing Supabase projects.

## Validation
GitHub Actions runs a Godot headless import and main-scene load check. A passing check confirms project parsing and scene loading only; it does not prove mobile performance, multiplayer, APK export, or device compatibility.
