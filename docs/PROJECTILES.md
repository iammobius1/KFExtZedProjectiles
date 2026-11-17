# Projectile choices

The four attack assignments share the same catalog. Values are stable INI IDs; WebAdmin shows names. `-1` means **Stock attack**: the behavior's count, interval and spread are ignored.

## What the choice changes

| Family | Behavior to expect |
| --- | --- |
| Pellets, bullets, arrows, blades | One physical projectile per configured shot. A shotgun choice does not automatically create the weapon's full pellet pattern. Use count and spread for that. |
| Flare, flame, bile | Stock burn/bile effects and lifetimes. Their range and appearance differ; these are not interchangeable rocket skins. |
| Rockets | The behavior's damage percentage scales both splash and separate contact damage. The guided Seeker Six variant receives the attack target. |
| Grenades and harpoons | Retain stock fuses and impact behavior. The hand grenade (33) also reads the behavior's fragment range. Shot count counts primary projectiles. |
| Healing darts and medic grenades | Retain stock healing behavior toward players. They do not become hostile damage projectiles merely because a zed fired them. |
| ZED MkII secondary | Applies the stock zap effect to nearby zeds; its damage is zero. It is a utility projectile, not an explosive player-damage option. |
| Pipe bombs | Stock arming and proximity behavior, with an NPC team identity. Each pipe bomb (35) uses the behavior's fragment range when it detonates. |
| Deck-gun shell | Uses the stock map cannon's gravity arc and flight-time calculation. The game's `FrightScript` package is made available automatically. |

The selected class supplies the starting damage, fuse, speed and effects. Each behavior has its own `DamagePercent`, from 0 to 1000, applied to the initialized server projectile and its fragments. Two behaviors can use the same projectile at different strengths. Headshots, range, armor, stock status effects and other damage rules can affect the final health loss. Healing darts still heal and the ZED Mk II secondary still zaps. The **Stock attack** choice delegates to the zed's original attack and bypasses behavior settings.

## Engine compatibility

Most choices use a server-local adapter for authoritative effects and an ordinary stock actor for client presentation. The adapter supplies a valid NPC context to stock weapon functions. Neither the adapter nor this mod's package is sent to clients. The deck-gun shell runs directly as its stock class.

Client effects still follow stock distance/relevance and network rules. Fast pellets need not produce an obvious visible trail. Stock grenade fragments are cosmetic on clients; authoritative fragments run on the server. This is not a new client prediction system.

The M99 presentation actor is held briefly on the server so it can replicate before a close-range impact removes it. Clients still simulate the stock bullet at its stock speed. Its server-local authority handles damage immediately.

Cosmetic actors retain stock collision flags. Their damage fields and server-only radius callback guard make them harmless; authoritative counterparts handle damage. Precision projectiles aim at the player's torso and retain stock locational damage checks. Cross-projectile explosion damage is deferred to the next timer turn (nominally 0.01 seconds, subject to server tick rate) to prevent overlapping volleys from exhausting the engine's script stack. Damage and chain reactions are retained.

`StunProj` is a legacy class with an inverted null check in its stock destruction code. Its adapter avoids that defect, but the unmodified presentation actor can still log the stock `Trail` warning. Prefer another grenade unless that legacy effect is intentional.

Custom projectile packages are outside this stock-client catalog. A new class must be available to clients if it is replicated to them; using an existing mesh alone does not remove that requirement.

## IDs

<!-- The catalog table below is generated from the compiled catalog's public metadata. -->

| ID | WebAdmin choice | Stock class |
| --- | --- | --- |
| 0 | AA12 pellet | `KFMod.AA12Bullet` |
| 1 | Benelli pellet | `KFMod.BenelliBullet` |
| 2 | Bile blower: alternate | `KFMod.BlowerBileAltProjectile` |
| 3 | Bile blower: primary | `KFMod.BlowerBileProjectile` |
| 4 | Boomstick pellet | `KFMod.BoomStickBullet` |
| 5 | Patriarch rocket | `KFChar.BossLAWProj` |
| 6 | Crossbow arrow | `KFMod.CrossbowArrow` |
| 7 | Buzzsaw blade | `KFMod.CrossbuzzsawBlade` |
| 8 | Fright Yard deck-gun shell | `FrightScript.DeckGunProjectile` |
| 9 | Incendiary grenade | `KFMod.FlameNade` |
| 10 | Flame spray | `KFMod.FlameSpray` |
| 11 | Flamethrower flame | `KFMod.FlameTendril` |
| 12 | Flare pistol round | `KFMod.FlareRevolverProjectile` |
| 13 | Healing dart | `KFMod.HealingProjectile` |
| 14 | Husk fireball | `KFChar.HuskFireProjectile` |
| 15 | Halloween Husk fireball | `KFChar.HuskFireProjectile_HALLOWEEN` |
| 16 | Husk gun: standard | `KFMod.HuskGunProjectile` |
| 17 | Husk gun: strong | `KFMod.HuskGunProjectile_Strong` |
| 18 | Husk gun: weak | `KFMod.HuskGunProjectile_Weak` |
| 19 | Bloat vomit | `KFMod.KFBloatVomit` |
| 20 | Grenade fragment | `KFMod.KFShrapnel` |
| 21 | Kriss healing dart | `KFMod.KrissMHealingProjectile` |
| 22 | KSG pellet | `KFMod.KSGBullet` |
| 23 | LAW rocket | `KFMod.LAWProj` |
| 24 | LAW rocket: deathmatch variant | `KFMod.LAWProjDM` |
| 25 | M203 grenade | `KFMod.M203GrenadeProjectile` |
| 26 | M32 grenade | `KFMod.M32GrenadeProjectile` |
| 27 | M79 grenade | `KFMod.M79GrenadeProjectile` |
| 28 | M7A3 healing dart | `KFMod.M7A3MHealinglProjectile` |
| 29 | M99 bullet | `KFMod.M99Bullet` |
| 30 | Medic grenade | `KFMod.MedicNade` |
| 31 | MP5 healing dart | `KFMod.MP5MHealinglProjectile` |
| 32 | MP7 healing dart | `KFMod.MP7MHealinglProjectile` |
| 33 | Hand grenade | `KFMod.Nade` |
| 34 | Nailgun nail | `KFMod.NailGunProjectile` |
| 35 | Pipe bomb | `KFMod.PipeBombProjectile` |
| 36 | Pipe-bomb fragment | `KFMod.PipeBombShrapnel` |
| 37 | Seal Squeal harpoon | `KFMod.SealSquealProjectile` |
| 38 | Seeker Six rocket | `KFMod.SeekerSixRocketProjectile` |
| 39 | Seeker Six guided rocket | `KFMod.SeekerSixSeekingRocketProjectile` |
| 40 | Shotgun pellet | `KFMod.ShotgunBullet` |
| 41 | Steam grenade | `KFMod.SPGrenadeProjectile` |
| 42 | Steam shotgun pellet | `KFMod.SPShotgunBullet` |
| 43 | Legacy stun grenade | `KFMod.StunProj` |
| 44 | Trenchgun pellet | `KFMod.TrenchgunBullet` |
| 45 | ZED gun round | `KFMod.ZEDGunProjectile` |
| 46 | ZED MkII: primary | `KFMod.ZEDMKIIPrimaryProjectile` |
| 47 | ZED MkII: secondary | `KFMod.ZEDMKIISecondaryProjectile` |
| 48 | Zombie shotgun pellet | `KFMod.ZombieShotgunBullet` |
