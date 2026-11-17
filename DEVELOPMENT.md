# Build KFExtZedProjectiles

Use a Windows KF1 development install with the Killing Floor SDK and `System/UCC.exe`. The resulting package runs on Windows and Linux dedicated servers.

1. Copy this repository’s `Classes` directory to `<SDK>/KFExtZedProjectiles/Classes`, alongside the SDK’s `System` directory. Use a clean package source directory for each build.
2. In `<SDK>/System`, copy `Default.ini` to `KFExtZedProjectilesBuild.ini`. Under `[Editor.EditorEngine]`, add `EditPackages=KFExtZedProjectiles` immediately after the last stock `EditPackages=` line. Keep the stock entries in their original order.
3. If rebuilding, move the previous `System/KFExtZedProjectiles.u` outside the SDK first. UCC skips packages that already exist. From `<SDK>/System`, run this in PowerShell:

   ```powershell
   .\UCC.exe make ini=KFExtZedProjectilesBuild.ini -nohomedir
   ```

4. Check for a successful exit and a new `System/KFExtZedProjectiles.u`. Install that file alongside the repository’s `KFExtZedProjectiles.ucl` using the [server instructions](README.md). The example INI is optional.

To distribute a build, put the compiled `.u`, the `.ucl` and the example INI under `System/`. Include the matching source, build instructions and [license](LICENSE) with the archive. SDK and game files stay in the development install.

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
