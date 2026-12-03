# CRUST MOBILE — Bluebox Studios

This directory is the isolated Godot game project. It does not replace or modify the existing AtxCloud control-plane application.

## Current status

This is the game foundation / prototype stage, not a finished battle royale and not a release APK. The initial project establishes a native 3D third-person test scene, input structure, project settings and an expansion plan. Online matchmaking, production character rigs, full maps, weapons, persistence and Android release signing are not complete.

## Toolchain
- Godot 4.7.2
- GDScript
- Compatibility renderer (OpenGL 3)
- Android export target planned: armeabi-v7a and arm64-v8a
- Minimum Android API target: 24 (Android 7.0)

## Open locally
1. Install Godot 4.7.2.
2. Import this folder as a project.
3. Run project.godot.

The first milestone is a lightweight third-person movement/combat sandbox. It is not yet a multiplayer match.

## Zero-cost infrastructure policy

The client must remain playable without a cloud account. Supabase may later store accounts, cosmetics, progression and inventory metadata. Real-time match state must be handled by an authoritative game server, never by database row updates. Do not put service-role keys or server secrets in the APK.

## License

Original code in this directory is licensed under MIT unless a file says otherwise. Third-party assets must be recorded with their exact source and license in THIRD_PARTY_ASSETS.md.
