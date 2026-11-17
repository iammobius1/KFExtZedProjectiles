# Validation

The release is tested on a Linux dedicated server with two stock Linux clients. Tests use an isolated network, synthetic account services and null rendering. They do not use real Steam accounts.

## Coverage

| Area | Checks |
| --- | --- |
| Projectile catalog | Every stock choice through all four attack slots and four seasonal zed families; both clients receive stock actors, never private adapters |
| Precision damage | Actual animated attacks, body collisions and player health changes for twelve bullet/pellet/arrow/blade choices; stock client collision flags retained |
| Behaviors | Stable per-zed choices, weighted per-attack choices, malformed/disabled pools, live changes, volley snapshots, intervals and cancellation |
| Boss behavior | Replaced machine-gun attacks do not call stock hitscan; healing and damage-triggered interruption remain available |
| Other effects | Damage/healing checks for all applicable choices, the stock ZED MkII zap effect, grenade fuses/fragments, shootable pipe bombs and projectiles surviving the source zed |
| Configuration | Standard WebAdmin saves, multiple profiles, map travel and process restart |
| ModernAdmin | Captured server forms in Firefox and Chromium; controls, descriptions, multi-field saves and 1440/900/390-pixel layouts |
| Compatibility | Stock fallback, incorrect mutator order, custom boss-controller preservation, existing gameplay mods and native addons |
| Network | Two clients with 2% packet loss and 40 ms delay in each direction |

The browser save-payload checks use a local preview; separate HTTP tests perform real saves on the game server. Native-addon compatibility is tested separately from the standalone baseline. The mod does not require those addons.

## Load measurements

One stationary zed requests a volley every 0.5 seconds for 12 seconds. The Ubuntu Hyper-V guest has four virtual CPUs on a Ryzen 9 9950X3D host and 16 GB RAM; the server runs at its 30 Hz baseline. These are short capacity probes, not multiplayer population benchmarks. Timing instrumentation runs without detailed projectile tracing; no other game campaign runs concurrently.

| Projectile | Shots per volley | Server CPU, median / 95th percentile | Client CPU, 95th percentile |
| --- | ---: | ---: | ---: |
| Idle | 0 | 0.35 / 0.54 ms | 1.14 ms |
| Flare | 1 | 0.35 / 0.71 ms | 1.37 ms |
| Flare | 16 | 0.57 / 2.55 ms | 6.08 ms |
| Flare | 64 | 1.15 / 8.36 ms | 20.67 ms |
| LAW | 16 | 0.53 / 2.57 ms | 6.23 ms |
| LAW | 64 | 1.14 / 9.69 ms | 27.30 ms |
| Hand grenade | 16 | 1.57 / 6.22 ms | 10.43 ms |
| Hand grenade | 64 | 14.07 / 201.75 ms | 35.79 ms |

The dense grenade case saturates this lab: 17 of the nominal 24 volleys occur during the sampling window, with a 95th-percentile server frame interval near 198 ms. It produces thousands of live fragments. The 16-grenade sample also records one volley blocked by the muzzle/line-of-sight check. Neither result is hidden as a successful full-rate firing run.

Start with modest counts and cooldowns. These figures include null-rendered client simulation, not GPU rendering cost; visible effects can cost more. Short samples on one VM do not establish a universal capacity limit.

## Limits

- Stock temporary projectile channels can lose individual effects under packet loss. Damage remains authoritative; this is not a reliable-delivery or client-prediction replacement.
- Null rendering verifies actor replication and gameplay callbacks, not visual appearance. Human visual acceptance remains useful.
- The legacy stock `StunProj` presentation can log its existing `Trail` null warning. Its server adapter avoids that defect. Stock fallback can retain existing stock warnings too.
- Custom attack/controller mods require separate compatibility testing. Arbitrary client-only packages are outside the stock catalog.
- No real Steam/VAC interaction or account progression was tested. Normal stock mutator progression restrictions remain on an unmodified server.

Build hashes and detailed campaign results are recorded with the release evidence. No live server deployment is part of this validation.
