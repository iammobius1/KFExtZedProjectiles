// SPDX-License-Identifier: GPL-3.0-only
// Stock clients generate their normal cosmetic fragments locally.
class NoFragment extends Projectile;
simulated function PostBeginPlay() { Destroy(); }
defaultproperties
{
    RemoteRole=ROLE_None
    bHidden=True
    bGameRelevant=True
    bCollideActors=False
    bCollideWorld=False
    Damage=0
}
