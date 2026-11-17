// SPDX-License-Identifier: GPL-3.0-only
class DamageRules extends GameRules;
var Manager Host;
function int NetDamage(int OriginalDamage,int Damage,Pawn Injured,Pawn InstigatedBy,vector HitLocation,out vector Momentum,class<DamageType> DamageType)
{
    if(VisualSource(InstigatedBy)!=None || (Host!=None && Host.Active!=None &&
       Host.Active.Spec.bOverrideDamage && !Host.Active.ApplyingPoints && Host.Active.Source==InstigatedBy)) { Momentum=vect(0,0,0); return 0; }
    // Keep stock damage and zed momentum while replacing only a human blast impulse.
    if(Host!=None && Host.Active!=None && Host.Active.BlastDepth>0 &&
       KFHumanPawn(Injured)!=None && Host.Active.Source==InstigatedBy)
        Momentum=vect(0,0,0);
    return Super.NetDamage(OriginalDamage,Damage,Injured,InstigatedBy,HitLocation,Momentum,DamageType);
}
defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
}
