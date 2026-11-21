# Validation

The release is tested on a Linux dedicated server with two stock Linux clients. Tests use an isolated network and synthetic account services. The flare visibility test captures both game clients with rendering enabled. They do not use real Steam accounts.

## Patriarch machine gun

On Siren’s Belch, all four Patriarch skins fired 20 flares through each of four attack paths. The controller, the boss pawn, and the stock timers in `RunSomewhere` and `SyrRetreat` each started a burst. Both clients received all 20 projectiles every time. The server recorded zero stock machine-gun traces during replacement. In a separate rendered Circus run, both game clients displayed the burst and created 20 stock flare trails each.

The tested build had SHA-256 `116acc34c40e561493110019d950adbf048c95dfa35d469d05a396fbf5da6084`.

## Player blast knockback

Twenty dedicated-server checks exercised the blast settings with two stock clients connected. At full exposure the Husk LAW added 300 units/s outward and 160 upward and took 5 HP. Farther away, the same shot added 87 and 46.4 units/s. Behind solid cover it added zero. An unarmed hit took 5 HP with zero push. Centered blasts at 0 HP and −5 HP delivered the same impulse as the damaging blast.

The checks also covered stock momentum, disabled push, independently zeroed axes, repeat callbacks, and other projectile families. The measurements are changes to server-authoritative pawn velocity. WebAdmin saved separate values across map travel and a full restart.

Tested package SHA-256 is `e35395c706cf58b9e5177c4d46fd72774aa84a06f366fc6e3c7c14dceb8a1203`.

## Signed projectile health

All 49 projectile types changed an unarmored player's health from 50 to 43 at `7`, to 57 at `-7`, and left it at 50 at `0`. From 98 HP, a seven-point heal stopped at 100. The tests used server-side impact callbacks, including skeletal traces for precision rounds and real detonations for grenades. The LAW also passed separate unarmed contact and centered blast tests at `5`, `0` and `-5`. Hand-grenade and pipe-bomb fragments inherited their parent's setting.

Two stock clients received all eight Bloat flame projectiles, the Husk LAW, the Patriarch harpoon and all twenty flares. The flame and flare bursts spanned about 0.51 and 0.96 game seconds respectively. The server retained separate signed settings after map travel and a full restart. Both browsers accepted a negative value in the settings form.

Tested package SHA-256 is `7d0d65fe8a7e0d1457666238cfba797a4d6eada155f3fef2dacc7ccd503c6e95`.

## Fragment settings

Ten detonation tests covered hand grenades and pipe bombs with two stock clients. Each projectile passed at the stock range, zero, a fixed count, reversed bounds and the 128-fragment maximum. Changing a fixed count of three to zero while the projectile was in flight left that explosion at three. At zero, each spawned zero damaging fragments. The target still lost 209 health to the grenade blast and 479 to the pipe bomb blast at the test position.

WebAdmin saved independent ranges across map travel and a full server restart. The clients used null rendering, so the checks establish replication and gameplay behavior. Visual appearance was not measured.

With fragments set to zero, a 12-second load test requested 64 hand grenades every half second. The 30 Hz server started 22 of 24 volleys. Its 95th-percentile tick interval was 138 ms against a 33.3 ms budget. The load measurement completed, but the run failed its warning check on one stock Husk `KFMonster.TakeDamage` warning about `LastDamagedBy`. This short sample measures an extreme volley on this guest.

Tested fragment-settings package SHA-256 is `7b637b4ceaf9e4cdaae9fc92db6831b046670121479a56df40b9ef70b757466d`.

## Original release coverage

| Area | Checks |
| --- | --- |
| Projectile catalog | 784 cases: 49 stock choices through all four attack slots and four seasonal zed families; both clients receive stock actors, never private adapters |
| Precision damage | Actual animated attacks, body collisions and player health changes for twelve bullet/pellet/arrow/blade choices; stock client collision flags retained |
| Behaviors | 2,164 configuration assertions per campaign: stable per-zed choices, weighted per-attack choices, malformed/disabled pools and PlayInfo; runtime checks cover live changes, volley snapshots, intervals and cancellation |
| Boss behavior | Replaced machine-gun attacks do not call stock hitscan; healing and damage-triggered interruption remain available |
| Other effects | 49 effect checks: damage/healing for applicable choices and the stock ZED MkII zap effect; additional checks cover grenade fuses/fragments, shootable pipe bombs and projectiles surviving the source zed |
| Configuration | Standard WebAdmin saves, multiple profiles, map travel and process restart |
| ModernAdmin | Four browser tests across Firefox and Chromium: captured server forms, controls, descriptions, multi-field saves and 1440/900/390-pixel layouts |
| Compatibility | Stock fallback, incorrect mutator order, custom boss-controller preservation, existing gameplay mods |
| Network | Two clients with 2% packet loss and 40 ms delay in each direction |

The browser save-payload checks use a local preview; separate HTTP tests perform real saves on the game server.

## Original release load measurements

One stationary zed requests a volley every 0.5 seconds for 12 seconds. The Ubuntu Hyper-V guest has four virtual CPUs on a Ryzen 9 9950X3D host and 16 GB RAM; the server runs at its 30 Hz baseline. These are short capacity probes, not multiplayer population benchmarks. Timing instrumentation runs without detailed projectile tracing; no other game campaign runs concurrently.

| Projectile | Shots per volley | Server CPU, median / 95th percentile | Slower client CPU, 95th percentile |
| --- | ---: | ---: | ---: |
| Idle | 0 | 0.51 / 0.86 ms | 1.83 ms |
| Flare | 1 | 0.54 / 1.00 ms | 2.37 ms |
| Flare | 16 | 0.70 / 2.83 ms | 6.94 ms |
| Flare | 64 | 2.17 / 10.90 ms | 26.60 ms |
| LAW | 1 | 0.55 / 0.92 ms | 2.26 ms |
| LAW | 16 | 0.66 / 2.98 ms | 7.61 ms |
| LAW | 64 | 2.02 / 10.03 ms | 37.01 ms |
| Hand grenade | 1 | 0.79 / 1.42 ms | 3.04 ms |
| Hand grenade | 16 | 1.82 / 7.32 ms | 10.83 ms |
| Hand grenade | 64 | 14.26 / 216.74 ms | 50.51 ms |

The dense grenade case saturates this lab: 16 of the nominal 24 volleys occur during the sampling window, with a 95th-percentile server frame interval near 184 ms and a 99th-percentile frame workload near 1.37 seconds. It produces thousands of live fragments. The 16-grenade sample starts all 24 volleys but emits 271 of 384 requested shots; the muzzle/line-of-sight check blocks 113. Those samples are not full-rate throughput results. All flare and LAW samples emit their full requested shot counts. No sample crashes or reports a failed projectile spawn.

Start with modest counts and cooldowns. These figures include null-rendered client simulation, not GPU rendering cost; visible effects can cost more. Short samples on one VM do not establish a universal capacity limit.

## Limits

- Stock temporary projectile channels can lose individual effects under packet loss. Damage remains authoritative; this is not a reliable-delivery or client-prediction replacement.
- Null rendering verifies actor replication and gameplay callbacks, not visual appearance. Human visual acceptance remains useful.
- The legacy stock `StunProj` presentation can log its existing `Trail` null warning. Its server adapter avoids that defect. Stock fallback can retain existing stock warnings too.
- Custom attack/controller mods require separate compatibility testing. Arbitrary client-only packages are outside the stock catalog.
- No real Steam/VAC interaction or account progression was tested. Normal stock mutator progression restrictions remain on an unmodified server.

The original release campaigns used package SHA-256 `2300e63ec2c3642da1423ca998cedf922c2f76b60cc4175108912a4ee3e0676e`.
