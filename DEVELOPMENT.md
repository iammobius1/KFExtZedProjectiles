# Build

Requires an owned KF1 SDK with `System/UCC.exe`. The compiled UnrealScript package runs on Windows and Linux dedicated servers. The shared compiler helper currently runs on Windows.

Place this checkout at `mods/KFExtZedProjectiles` inside a checkout of [kf1-server-extension](https://github.com/iammobius1/kf1-server-extension):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/compile-script.ps1 -SdkDirectory "PATH_TO_KF1_SDK" -Package KFExtZedProjectiles -SourceDirectory mods/KFExtZedProjectiles
powershell -NoProfile -ExecutionPolicy Bypass -File tools/package-mods.ps1 -Package KFExtZedProjectiles
```

The helper builds in a scratch directory and verifies its SDK inputs. It does not modify the installed game. The ZIP is written to `build/mods/KFExtZedProjectiles.zip` in the helper checkout.

The helper repository is a development dependency; the native extension is not a runtime dependency. Private game fixtures are maintained separately.

## Layout

| Code | Responsibility |
| --- | --- |
| `Manager`, `Binding`, `Volley` | Attack interception, per-zed selections and volley scheduling |
| `Behavior`, `Behavior1Slot`…`Behavior16Slot` | Configuration snapshots and stock PlayInfo metadata |
| `BossController` | Redirect the stock machine-gun choice before its hitscan loop starts |
| `Catalog`, `P_*`, `Flight` | Stock projectile lookup, compatibility calls, secondary projectiles and client-visible stock actors |
| `NPCInfo`, `NPCTeam` | Temporary NPC team metadata during synchronous stock weapon calls |
| `VisualSource`, `DamageRules`, `NoFragment` | Keep cosmetic server actors harmless |
| `OrphanPawn`, `OrphanController` | Valid NPC source for a projectile whose original pawn has been destroyed |

Adapters call installed game implementations; the repository contains no game assets or copied implementation bodies. Changing the catalog requires keeping numeric IDs stable for existing configuration files.

`tools/generate-adapters.py` regenerates the mechanical wrappers, numbered configuration slots and catalog from an owned SDK. Python 3 is needed only for this maintenance step, not compilation, installation or play. Generate into a scratch directory and review its diff before replacing source:

```text
python tools/generate-adapters.py --sdk PATH_TO_KF1_SDK --output build/generated
```

The generator rejects a different projectile list to protect saved numeric IDs. Handwritten scheduling, networking and controller classes are not generated.
