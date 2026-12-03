# CRUST MOBILE architecture

## Client
Godot 4.7.2, GDScript, Compatibility renderer. Gameplay remains local-first: offline training must launch without network access. Rendering, input, audio and UI are presentation-layer concerns.

## Game simulation
The dedicated match server owns authoritative player state, damage, loot, inventory validation, match phases, safe-zone state and results. Clients send input intents and render interpolated snapshots. Never trust client-reported damage, position, currency or match results.

## Services
- Supabase Auth: account identity and session issuance.
- Supabase Postgres: profile, progression, cosmetics ownership and match summaries.
- Supabase Storage: small user-generated profile assets only, with strict quotas.
- Matchmaker: separate lightweight service; queue allocation and room lifecycle.
- Dedicated game server: UDP real-time simulation; not a Supabase Edge Function.
- Cloudflare Tunnel: suitable for HTTP control-plane access, not assumed to be a low-latency UDP game relay.

## Data boundaries
The client contains only public project configuration and public Supabase anon key. Never embed Supabase service-role keys, database passwords, signing secrets or game-server admin credentials in the APK.

## Expansion seams
Version all network messages and database migrations. Keep gameplay rules in data resources. Use stable player IDs, match IDs and content IDs. Separate ranked and casual queues. Add telemetry with opt-in and no personal secrets.
