# Zed projectiles

Give Bloat vomit, Husk fireballs, Patriarch rockets and Patriarch machine-gun attacks reusable firing behaviors. Each attack can use one behavior or a weighted pool, selected once per zed or once per attack.

**Dedicated-server mutator. Stock clients need no download. No native extension required.**

49 stock projectile choices, 16 reusable behavior slots, and standard WebAdmin/ModernAdmin configuration. The release includes the mod's source under `Source/`.

## Install

1. [Compile the package](DEVELOPMENT.md), then stop the server and copy `KFExtZedProjectiles.u` and `KFExtZedProjectiles.ucl` to its `System/` directory. For a packaged build, both files are under `System/` in the archive.
2. Copy `KFExtZedProjectiles.ini.example` to `KFExtZedProjectiles.ini` for the example loadout, or configure it through WebAdmin. The built-in defaults preserve stock attacks.
3. Add `KFExtZedProjectiles.Manager` **first** in the user mutator list. Keep it in the active game and map-vote configurations too.
4. Start the server. Open WebAdmin's configuration sections to edit **Zed projectiles** and the numbered **Projectile behavior** sections. ModernAdmin uses those same standard controls.

Example startup URL:

```text
KF-WestLondon?game=KFMod.KFGameType?Mutator=KFExtZedProjectiles.Manager
```

Do **not** add this package to `ServerPackages`. The mod registers the game's own `FrightScript` package for its optional deck-gun projectile; it never registers its own classes for clients. Remove the mutator from startup and map-vote lists to uninstall.

## Build a behavior

| Setting | Meaning |
| --- | --- |
| Editable behavior slots | Expose 1–16 reusable slots. Increase, save, then reload the page. |
| Behavior name | Your label; assignments use the stable slot number. |
| Projectile | A stock projectile, or **Stock attack** to retain the original attack. |
| Projectiles per attack | Total shots in the replacement volley, 1–64. Bloat's original three shots count as one attack. |
| Seconds between shots | `0` for a simultaneous volley; otherwise 0–10 seconds. |
| Minimum attack interval | Minimum time between replacement attacks, 0–300 seconds. Stock AI can wait longer. |
| Spread half-angle | Random dispersion around the aim, 0–45 degrees. |
| Fragments per explosion (minimum / maximum) | Damaging fragments per zed hand grenade or pipe bomb. Both bounds are inclusive, from 0 to 128. |
| Override stock health effect | Off by default. Enable it to give any projectile a signed HP value, including healing darts and zap rounds. |
| Damage (+) or healing (-) in HP | Positive deals base damage, negative heals up to maximum health, zero is neutral. Range -10,000 to +10,000. For example, enter `5` for a low-damage LAW or `-25` for a healing flare. |
| Player blast knockback | **Default** keeps the current behavior. **None** removes blast push on players. **Custom** applies the speeds below once per blast, independently of HP. |
| Outward blast speed | Horizontal speed added at the blast center, in Unreal units/s. A stock human pawn's base ground speed is 200. |
| Upward blast speed | Vertical speed added at the blast center. A stock jump starts at 325 units/s. Try 300 outward and 160 upward for a shove with a short hop. |
| Available for selection | Exclude a behavior without removing its settings. |

Both speeds accept 0-2000. Distance and cover reduce the impulse. A direct-only projectile or an unarmed LAW hit gets no custom blast push. High launches can cause falling damage. Saved settings apply to new volleys.

Existing behaviors keep the stock **5–10** fragments. Set **0 and 0** for blast damage only, or **3 and 3** for exactly three fragments per explosion. Saved changes apply to the next volley. Stock clients still draw their usual cosmetic fragments. Player-thrown grenades use their own settings. See the [projectile catalog](docs/PROJECTILES.md) for other weapon effects.

## Assign behaviors

Each of the four attack slots has a **behavior pool** and **selection mode**.

| Pool | Result |
| --- | --- |
| `1` | Always use behavior 1. |
| `1,2,4` | Equal chance of those three behaviors. |
| `1:3,2:1` | Behavior 1 has three times behavior 2's selection weight. |
| Empty / no valid enabled entries | Keep the stock attack. |

**Random per zed** retains that zed's selected slot while it remains available in the pool. **Random per attack** draws once for the entire volley. The two Patriarch attacks have independent assignments.

Changes apply to future volleys. Shots already queued keep their captured settings; death or boss interruption cancels pending shots. Disabling the mod lets an already-running volley finish. Changing a projectile's count does not change existing volleys.

The [example INI](KFExtZedProjectiles.ini.example) defines a three-flare burst, a single LAW rocket and the stock attack. It mixes them differently for each zed attack.

## Compatibility

- Standard, Christmas, Circus and Halloween zeds use their family assignments.
- Put this mutator first: an earlier `AlwaysKeep` hook can bypass replacement. Incorrect user-mutator order disables replacements and logs the reason.
- A custom Patriarch controller is retained; its machine-gun attack is not replaced. Other mods that replace these attacks or projectile classes require separate compatibility testing.
- Stock clients control local effects and projectile simulation. Network delay and stock effect-relevance rules still apply.
- Server-only operation does not make a mutator whitelisted. Stock progression restrictions remain on an unmodified server.

[Build](DEVELOPMENT.md) · [Validation](docs/VALIDATION.md) · [GPL-3.0-only](LICENSE)
