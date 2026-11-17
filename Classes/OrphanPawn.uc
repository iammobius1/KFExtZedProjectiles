// SPDX-License-Identifier: GPL-3.0-only
// Retains a valid NPC damage source after the original pawn is destroyed.
class OrphanPawn extends Pawn;
defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
    bHidden=True
    bCollideActors=False
    bBlockActors=False
    bBlockPlayers=False
    bCollideWorld=False
    bProjTarget=False
    Physics=PHYS_None
}
