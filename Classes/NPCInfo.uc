// SPDX-License-Identifier: GPL-3.0-only
// Temporary, server-only team metadata used within synchronous projectile calls.
class NPCInfo extends PlayerReplicationInfo;
simulated function PostBeginPlay() {}
simulated function PostNetBeginPlay() {}
function Timer() {}
function Destroyed() {}
defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
    bIsSpectator=True
}
