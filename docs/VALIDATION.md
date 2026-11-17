# Validation

The release is tested on a Linux dedicated server with two stock Linux clients. Tests use an isolated network, synthetic account services and null rendering. They do not use real Steam accounts.

## Projectile damage and burst timing

The damage release passed 62 gameplay checks on a dedicated server with two stock clients. All 49 choices were spawned at 100%, 0% and 200% and their initialized server damage fields checked against stock. Separate impact and bile damage fields were checked where present. At 1%, a Husk LAW reduced an unarmored test player's health by 2 on an unarmed hit and 9 at the center of a blast. At 100%, the same hits dealt 200 and 950. Hand-grenade and pipe-bomb fragments inherited their parent's percentage. At 0% the healing dart and medic grenade still healed, and the ZED Mk II secondary still zapped.

Both clients received eight flamethrower tendrils, one LAW, one Seal Squeal harpoon and twenty flares for the four configured zed attacks. In game time the first and last tendrils were 0.515 seconds apart and the first and last flares were 0.956 seconds apart. Damage percentages saved independently across map travel and a full process restart. Four browser tests passed in Firefox and Chromium. Tested package SHA-256 is `b7985f1aeae07a6d4ddcaa8822f8ac28162228d7782b438b3cddabeade69ab2a`.

## Fragment settings

Ten detonation tests covered hand grenades and pipe bombs with two stock clients. Each projectile passed at the stock range, zero, a fixed count, reversed bounds and the 128-fragment maximum. Changing a fixed count of three to zero while the projectile was in flight left that explosion at three. At zero, each spawned zero damaging fragments. The target still lost 209 health to the grenade blast and 479 to the pipe bomb blast at the test position.

WebAdmin saved independent ranges across map travel and a full server restart. Four ModernAdmin checks passed in Firefox and Chromium. The clients used null rendering, so the checks establish replication and gameplay behavior. Visual appearance was not measured.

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
| Compatibility | Stock fallback, incorrect mutator order, custom boss-controller preservation, existing gameplay mods and native addons |
| Network | Two clients with 2% packet loss and 40 ms delay in each direction |

The browser save-payload checks use a local preview; separate HTTP tests perform real saves on the game server. Native-addon compatibility is tested separately from the standalone baseline. The mod does not require those addons.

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
