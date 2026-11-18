# Zed Projectiles

Give a Husk a LAW rocket or let the Patriarch fire a burst of flares. Bloat vomit, Husk fireballs, Patriarch rockets and the Patriarch's machine gun each get their own choice of 49 stock projectiles. Stock clients need no download.

## Configure an attack

1. In stock WebAdmin or ModernAdmin, open a numbered **Projectile behavior**. Choose a projectile, shots per volley and time between shots. Each behavior also has settings for spread, cooldown, damage or healing, grenade fragments and player blast knockback.
2. Open **Zed projectiles** and assign behavior numbers to an attack. A pool of `2` always uses slot 2. With `1:3,2:1`, slot 1 gets three times the selection weight of slot 2.
3. Choose **Random per zed** to give each monster its own selection, or **Random per attack** to draw for each volley. Save. Shots already queued keep their settings.

Fresh installs keep stock attacks until configured. The example INI gives you a three-flare burst, a LAW rocket and the original attack to try. [Example INI](KFExtZedProjectiles.ini.example) · [Behavior settings and projectile catalog](docs/PROJECTILES.md)

## Install

1. [Build with the KF1 SDK](DEVELOPMENT.md). Stop the server and copy `KFExtZedProjectiles.u` and `KFExtZedProjectiles.ucl` into `System/`.
2. Put **`KFExtZedProjectiles.Manager` first** in the startup URL's `?Mutator=` list and in map-vote mutator lists. An earlier mutator can intercept the attacks. The manager disables replacements if its order is unsafe.
3. To use the example loadout, copy the example to `System/KFExtZedProjectiles.ini` before starting. Leave the mod out of `ServerPackages`.

[Compatibility and validation](docs/VALIDATION.md) · [GPL-3.0-only](LICENSE)
