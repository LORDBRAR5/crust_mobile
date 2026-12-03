# Roadmap and acceptance gates

## M0 — project foundation
- [x] Isolated Godot project folder
- [x] Branded application identity
- [x] Lightweight 3D sandbox scene and basic third-person camera/controller scaffold
- [x] Architecture and asset-license policy
- [ ] Run Godot headless import and parser checks
- [ ] Verify on an actual Android 7 device

## M1 — playable offline vertical slice
- [ ] Production third-person character rig and animation state machine
- [ ] Touch joystick, camera drag and configurable HUD
- [ ] Weapon data resources, reload, ammo, recoil and hit feedback
- [ ] Bot targets and round reset
- [ ] TDM arena with spawn points and scoring
- [ ] Low-memory profile and device benchmark

## M2 — online foundation
- [ ] Dedicated authoritative server
- [ ] Versioned client/server protocol
- [ ] Login and profile integration
- [ ] Matchmaking, reconnect and party invites
- [ ] Server-side anti-cheat validation and rate limits
- [ ] Load and latency tests

## M3 — battle royale
- [ ] Island map with streaming sectors and LOD
- [ ] Loot tables and inventory
- [ ] Safe-zone phases and damage
- [ ] Solo/duo/squad teams
- [ ] Spectating, revive and results
- [ ] Match server scaling and cleanup

## M4 — release candidate
- [ ] ARMv7 and ARM64 Android exports
- [ ] Android 7+ install and launch verification
- [ ] Performance tests on 2 GB RAM device
- [ ] Crash-free soak tests and multiplayer soak tests
- [ ] Accessibility, privacy and license screens
- [ ] Signed release APK and reproducible build notes

A checkbox is only marked complete after the corresponding implementation or test exists. FPS targets are measured per device and graphics preset; they are not guaranteed by configuration alone.
