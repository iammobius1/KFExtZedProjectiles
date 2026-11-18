# Projectile choices

The four attack assignments share the same catalog. Values are stable INI IDs; WebAdmin shows names. `-1` means **Stock attack**: the behavior's count, interval and spread are ignored.

## Behavior settings

Use **Zed projectiles** to expose 1–16 behavior slots. Save and reload the configuration menu to see the added slots. Assign them by number so you can rename a slot without editing its pools. An empty pool, or one with no enabled slots, falls back to the stock attack.

| Setting | Range and effect |
| --- | --- |
| Projectiles per attack | 1–64. A Bloat's three original shots count as one attack. |
| Time between shots / minimum attack interval | 0–10 seconds between shots (0 fires the whole volley together). Cooldown is 0–300 seconds. Stock AI may wait longer. |
| Spread half-angle | 0–45 degrees from the aim direction. |
| Fragment count | 0–128 per bound for zed hand grenades and pipe bombs. Default 5–10. Use 0/0 for blast only or 3/3 for exactly three damaging fragments. Stock clients still draw their usual cosmetic fragments. |
| Override stock health effect | Off by default. With the override on, positive HP deals base damage, negative HP heals and 0 is neutral. Allowed range is −10,000 to +10,000. |
| Player blast knockback | **Default**, **None** or **Custom**. Custom adds 0–2,000 Unreal units/s outward and upward at the blast center. As a reference, stock ground speed is 200 and jump speed is 325. Try 300 outward and 160 upward. Cover and distance reduce the shove. |

A direct hit without a blast, including unarmed LAW contact, gets no custom blast push. High launches can cause falling damage. Settings are captured when a volley starts. Death or boss interruption cancels pending shots, while switching the mutator off allows an in-flight volley to finish.

Standard and seasonal zeds share family assignments. A Patriarch using a custom controller keeps that controller and its machine-gun behavior.

## What the choice changes

| Family | Behavior to expect |
| --- | --- |
| Pellets, bullets, arrows, blades | One physical projectile per configured shot. A shotgun choice does not automatically create the weapon's full pellet pattern. Use count and spread for that. |
| Flare, flame, bile | Stock burn/bile effects and lifetimes. Stock health effects apply when the override is off. |
| Rockets | The signed override covers both blast and unarmed contact. The guided Seeker Six variant receives the attack target. |
| Grenades and harpoons | Retain stock fuses and impact behavior. The hand grenade (33) also reads the behavior's fragment range. Shot count counts primary projectiles. |
| Healing darts and medic grenades | Heal by default. Enable the override to give hits or gas a signed health effect. |
| ZED MkII secondary | Zaps nearby zeds in stock mode. With the override enabled, the burst uses the configured HP value. |
| Pipe bombs | Stock arming and proximity behavior, with an NPC team identity. Each pipe bomb (35) uses the behavior's fragment range when it detonates. |
| Deck-gun shell | Uses the stock map cannon's gravity arc and flight-time calculation. The game's `FrightScript` package is made available automatically. |

The override applies once per living target per projectile. A direct hit followed by a blast cannot charge the same target twice. A grenade fragment counts as its own projectile and inherits the volley setting. In signed mode, visible pawns in the effect radius receive the full configured value. Armor and other damage rules can affect positive damage. Negative values heal immediately up to the target's maximum. They cannot revive a dead pawn. The shooter is excluded.

Leave **Override stock health effect** off to use a projectile's original damage, healing or utility effect. The **Stock attack** entry delegates the entire attack to the zed and ignores behavior settings.

## Engine compatibility

Most choices use a server-local adapter for authoritative effects and an ordinary stock actor for client presentation. The adapter supplies a valid NPC context to stock weapon functions. Neither the adapter nor this mod's package is sent to clients. The deck-gun shell runs directly as its stock class in stock-health mode.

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
