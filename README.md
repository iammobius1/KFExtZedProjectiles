# Zed Projectiles

Give a Husk a LAW rocket or let the Patriarch fire a burst of flares. Bloat vomit, Husk fireballs, Patriarch rockets and the Patriarch's machine gun each get their own choice of 49 stock projectiles. Stock clients need no download.

## Configure an attack

1. In stock WebAdmin or ModernAdmin, open a numbered **Projectile behavior**. Choose a projectile, shots per volley and time between shots. Each behavior also has settings for spread, cooldown, damage or healing, grenade fragments and player blast knockback.
2. Open **Zed projectiles** and assign behavior numbers to an attack. A pool of `2` always uses slot 2. With `1:3,2:1`, slot 1 gets three times the selection weight of slot 2.
3. Choose **Random per zed** to give each monster its own selection, or **Random per attack** to draw for each volley. Save. Shots already queued keep their settings.

### Try the example loadout

A fresh install keeps stock attacks. Copying the example INI assigns slot **1** to a three-flare burst (0.2 seconds between shots), slot **2** to a single LAW rocket and slot **3** to the stock attack.

| Attack | What players will see with the example INI |
| --- | --- |
| Bloat vomit | Each Bloat picks flares or stock bile once and keeps that choice. |
| Husk fireball | Each attack draws again, with three chances for flares to one for a LAW rocket. |
| Patriarch | His rocket attack fires one LAW rocket. His machine gun fires the three-flare burst. |

To give only Husks a low-damage LAW, increase the behavior slot count to **4**, save, and reload the configuration menu. In slot 4 select the LAW rocket, set the shot count to **1**, enable **Override stock health effect**, and set **Damage (+) or healing (-) in HP** to **5**. Set the Husk pool to `4`. The Patriarch keeps using slot 2 for rockets. [Example INI](KFExtZedProjectiles.ini.example) · [Behavior settings and projectile catalog](docs/PROJECTILES.md)

## Install

1. [Build with the KF1 SDK](DEVELOPMENT.md). Stop the server and copy `KFExtZedProjectiles.u` and `KFExtZedProjectiles.ucl` into `System/`.
2. Put **`KFExtZedProjectiles.Manager` first** in the startup URL's `?Mutator=` list and in map-vote mutator lists. An earlier mutator can intercept the attacks. The manager disables replacements if its order is unsafe.
3. To use the example loadout, copy the example to `System/KFExtZedProjectiles.ini` before starting. Leave the mod out of `ServerPackages`.

[Compatibility and validation](docs/VALIDATION.md) · [GPL-3.0-only](LICENSE)
