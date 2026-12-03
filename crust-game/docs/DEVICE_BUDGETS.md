# CRUST MOBILE — Device and Performance Budgets

The minimum target is Android 7+ with both ARMv7 (32-bit) and ARM64 exports. The reference low-end device class is 2 GB RAM and an older entry-level mobile GPU.

## Performance targets (targets, not measured results)
- Low preset: aim for stable 30 FPS first; 40–60 FPS is a stretch goal only after profiling on real devices.
- Medium preset: 30 FPS target on supported mid-range hardware.
- High preset: optional; never required for competitive play.
- First scene: keep visible geometry and draw calls low; avoid expensive real-time shadows on low.
- Use simple collision, object pooling, capped particles, and distance-based visibility.
- No large uncompressed textures; use compressed GPU textures and small atlases.
- Keep startup and memory budgets conservative; avoid loading all maps and cosmetics at boot.

## Build matrix
- Android 7+ minimum API compatibility must be verified with the actual export template and runtime.
- Produce separate ARMv7 and ARM64 APKs initially; a universal package can follow after validation.
- Test install, launch, touch input, suspend/resume, audio, and thermal throttling on physical devices.
- Do not advertise 60 FPS or Android 7 compatibility until those tests pass.

## Network
- Gameplay state must be server-authoritative.
- Client prediction/interpolation should hide latency but never decide final damage or inventory.
- Use a small initial player cap and measure bandwidth/latency before increasing it.
- Supabase is for account/profile/progression data, not per-frame movement replication.
- Never ship service-role credentials inside the APK.

## Release gate
A build is not a release candidate until CI exports it, the APK installs on both ABI targets, and a physical-device smoke test passes.