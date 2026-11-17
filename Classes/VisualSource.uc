// SPDX-License-Identifier: GPL-3.0-only
class VisualSource extends Pawn;
function PostBeginPlay() { Super.PostBeginPlay(); }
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
