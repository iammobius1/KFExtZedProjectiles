// SPDX-License-Identifier: GPL-3.0-only
class P_KFBloatVomit extends KFMod.KFBloatVomit;
var Flight ZPFlight;
simulated function PreBeginPlay()
{
    local Flight Saved;
    ZPFlight=class'Flight'.static.AttachFlight(Self);
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.PreBeginPlay();
    if(Saved!=None) Saved.Leave();
}
simulated function PostBeginPlay()
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.PostBeginPlay();
    if(Saved!=None && !bDeleteMe) Saved.Bind();
    if(Saved!=None) Saved.Leave();
}
simulated function PostNetBeginPlay()
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.PostNetBeginPlay();
    if(Saved!=None) Saved.Leave();
}
simulated function ProcessTouch(Actor Other,vector HitLocation)
{
    local Flight Saved;
    local KFPawn ContactPawn;
    local float PendingHeal;
    Saved=ZPFlight;
    if(Saved!=None && !Saved.TouchAllowed(Other)) return;
    if(Saved!=None) Saved.Enter();
    if(Saved!=None && Saved.Spec.bOverrideDamage)
    {
        ContactPawn=Saved.SignedContact(Other,HitLocation);
        if(ContactPawn!=None) PendingHeal=ContactPawn.healthToGive;
    }
    Super.ProcessTouch(Other,HitLocation);
    if(ContactPawn!=None && !ContactPawn.bDeleteMe) ContactPawn.healthToGive=PendingHeal;
    if(Saved!=None) Saved.Leave();
}
simulated function Touch(Actor Other)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None && !Saved.TouchAllowed(Other)) return;
    if(Saved!=None) Saved.Enter();
    Super.Touch(Other);
    if(Saved!=None) Saved.Leave();
}
simulated function HitWall(vector HitNormal,Actor Wall)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.HitWall(HitNormal,Wall);
    if(Saved!=None) Saved.Leave();
}
simulated function Timer()
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.Timer();
    if(Saved!=None) Saved.Leave();
}
simulated function Landed(vector HitNormal)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.Landed(HitNormal);
    if(Saved!=None) Saved.Leave();
}
simulated function Explode(vector HitLocation,vector HitNormal)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    if(Saved!=None) Saved.Impact(HitLocation,HitNormal);
    Super.Explode(HitLocation,HitNormal);
    if(Saved!=None) Saved.Leave();
}
simulated function BlowUp(vector HitLocation)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.BlowUp(HitLocation);
    if(Saved!=None) Saved.Leave();
}
simulated function Destroyed()
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.Destroyed();
    if(Saved!=None) Saved.Leave();
}
simulated function TakeDamage(int Damage,Pawn InstigatedBy,vector HitLocation,vector Momentum,class<DamageType> DamageType,optional int HitIndex)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None && Saved.DeferDamage(Damage,InstigatedBy,HitLocation,Momentum,DamageType,HitIndex)) return;
    if(Saved!=None) Saved.Enter();
    Super.TakeDamage(Damage,InstigatedBy,HitLocation,Momentum,DamageType,HitIndex);
    if(Saved!=None) Saved.Leave();
}
simulated function HurtRadius(float DamageAmount,float DamageRadius,class<DamageType> DamageType,float Momentum,vector HitLocation)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    if(Saved!=None && Saved.Spec.PlayerKnockback!=0) Saved.BlastDepth++;
    if(Saved!=None && Saved.Spec.bOverrideDamage) Saved.SignedRadius(DamageRadius,HitLocation);
    else Super.HurtRadius(DamageAmount,DamageRadius,DamageType,Momentum,HitLocation);
    if(Saved!=None && Saved.Spec.PlayerKnockback!=0) Saved.FinishBlast(DamageRadius,HitLocation);
    if(Saved!=None) Saved.Leave();
}
simulated function DelayedHurtRadius(float DamageAmount,float DamageRadius,class<DamageType> DamageType,float Momentum,vector HitLocation)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    if(Saved!=None && Saved.Spec.PlayerKnockback!=0) Saved.BlastDepth++;
    if(Saved!=None && Saved.Spec.bOverrideDamage) Saved.SignedRadius(DamageRadius,HitLocation);
    else Super.DelayedHurtRadius(DamageAmount,DamageRadius,DamageType,Momentum,HitLocation);
    if(Saved!=None && Saved.Spec.PlayerKnockback!=0) Saved.FinishBlast(DamageRadius,HitLocation);
    if(Saved!=None) Saved.Leave();
}
state OnGround
{
simulated function ProcessTouch(Actor Other,vector HitLocation)
{
    local Flight Saved;
    local KFPawn ContactPawn;
    local float PendingHeal;
    Saved=ZPFlight;
    if(Saved!=None && !Saved.TouchAllowed(Other)) return;
    if(Saved!=None) Saved.Enter();
    if(Saved!=None && Saved.Spec.bOverrideDamage)
    {
        ContactPawn=Saved.SignedContact(Other,HitLocation);
        if(ContactPawn!=None) PendingHeal=ContactPawn.healthToGive;
    }
    Super.ProcessTouch(Other,HitLocation);
    if(ContactPawn!=None && !ContactPawn.bDeleteMe) ContactPawn.healthToGive=PendingHeal;
    if(Saved!=None) Saved.Leave();
}
simulated function Timer()
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.Timer();
    if(Saved!=None) Saved.Leave();
}
simulated function TakeDamage(int Damage,Pawn InstigatedBy,vector HitLocation,vector Momentum,class<DamageType> DamageType,optional int HitIndex)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None && Saved.DeferDamage(Damage,InstigatedBy,HitLocation,Momentum,DamageType,HitIndex)) return;
    if(Saved!=None) Saved.Enter();
    Super.TakeDamage(Damage,InstigatedBy,HitLocation,Momentum,DamageType,HitIndex);
    if(Saved!=None) Saved.Leave();
}
}
state Flying
{
simulated function ProcessTouch(Actor Other,vector HitLocation)
{
    local Flight Saved;
    local KFPawn ContactPawn;
    local float PendingHeal;
    Saved=ZPFlight;
    if(Saved!=None && !Saved.TouchAllowed(Other)) return;
    if(Saved!=None) Saved.Enter();
    if(Saved!=None && Saved.Spec.bOverrideDamage)
    {
        ContactPawn=Saved.SignedContact(Other,HitLocation);
        if(ContactPawn!=None) PendingHeal=ContactPawn.healthToGive;
    }
    Super.ProcessTouch(Other,HitLocation);
    if(ContactPawn!=None && !ContactPawn.bDeleteMe) ContactPawn.healthToGive=PendingHeal;
    if(Saved!=None) Saved.Leave();
}
simulated function HitWall(vector HitNormal,Actor Wall)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.HitWall(HitNormal,Wall);
    if(Saved!=None) Saved.Leave();
}
simulated function Landed(vector HitNormal)
{
    local Flight Saved;
    Saved=ZPFlight;
    if(Saved!=None) Saved.Enter();
    Super.Landed(HitNormal);
    if(Saved!=None) Saved.Leave();
}
}
state Shriveling
{
simulated function ProcessTouch(Actor Other,vector HitLocation)
{
    local Flight Saved;
    local KFPawn ContactPawn;
    local float PendingHeal;
    Saved=ZPFlight;
    if(Saved!=None && !Saved.TouchAllowed(Other)) return;
    if(Saved!=None) Saved.Enter();
    if(Saved!=None && Saved.Spec.bOverrideDamage)
    {
        ContactPawn=Saved.SignedContact(Other,HitLocation);
        if(ContactPawn!=None) PendingHeal=ContactPawn.healthToGive;
    }
    Super.ProcessTouch(Other,HitLocation);
    if(ContactPawn!=None && !ContactPawn.bDeleteMe) ContactPawn.healthToGive=PendingHeal;
    if(Saved!=None) Saved.Leave();
}
}
defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
    bGameRelevant=True
}
