// SPDX-License-Identifier: GPL-3.0-only
class Volley extends Info;
var Manager Host;
var Binding Link;
var Behavior.Settings Spec;
var int Slot,Sent;
var Actor Target;
var vector Origin;
var rotator Aim;
var float NextShot;

function bool CanContinue()
{
    local ZombieBoss B;
    if(Link==None || Link.Zed==None || Link.Zed.Health<=0 || Link.Zed.bDeleteMe) return false;
    B=ZombieBoss(Link.Zed);
    if(B!=None && (B.IsInState('Healing') || B.IsInState('Escaping') || B.IsInState('Charging') || B.IsInState('KnockDown'))) return false;
    if(Target!=None && Pawn(Target)!=None && Pawn(Target).Health<=0) return false;
    return true;
}
function Fire()
{
    local vector Start,Direction,Center,Horizontal,TargetPoint;
    local rotator R;
    local Flight F;
    local Projectile Direct;
    local class<Projectile> C;
    if(!CanContinue()) { Destroy(); return; }
    C=class'Catalog'.static.Adapter(Spec.Projectile);
    if(C==None) { Host.FailedShots++; Destroy(); return; }
    Start=Origin;
    // The map cannon's large gore mesh needs a body-height launch point;
    // the small stock rocket's animated muzzle can intersect nearby geometry.
    if(C==class'P_DeckGunProjectile') Start=Link.Zed.Location+vect(0,0,1)*Link.Zed.CollisionHeight*0.65;
    else if(Sent>0 || Slot==3)
    {
        if(Slot==3) Start=Link.Zed.GetBoneCoords('tip').Origin;
        else Start=Link.Zed.Location+vect(0,0,1)*Link.Zed.CollisionHeight*0.65;
    }
    R=Aim;
    if(Target!=None)
    {
        TargetPoint=Target.Location;
        // A player's actor origin can lie between the detailed leg/torso
        // hitboxes. Aim into the body so precision bullets can hit it too.
        if(KFPawn(Target)!=None) TargetPoint=Target.GetBoneCoords('CHR_Spine3').Origin;
        R=rotator(TargetPoint-Start);
    }
    Direction=vector(R);
    Horizontal=Normal(Direction*vect(1,1,0));
    if(VSize(Horizontal)<0.5) Horizontal=Normal(vector(Link.Zed.Rotation)*vect(1,1,0));
    Center=Link.Zed.Location; Center.Z=Start.Z;
    if(VSize(Start-Center)<Link.Zed.CollisionRadius+C.default.CollisionRadius+8)
        Start=Center+Horizontal*(Link.Zed.CollisionRadius+C.default.CollisionRadius+8);
    // Clearance can move an offset hand/barrel muzzle sideways. Re-aim from
    // the final origin rather than retaining a parallel, displaced trajectory.
    if(Target!=None) R=rotator(TargetPoint-Start);
    R.Yaw+=int((FRand()*2-1)*Spec.Spread*182.0444);
    R.Pitch+=int((FRand()*2-1)*Spec.Spread*182.0444);
    Direction=vector(R);
    if(!FastTrace(Start,Center) || (Target!=None && !FastTrace(TargetPoint,Start)))
    { Host.BlockedShots++; Sent++; return; }
    // The map cannon is already NPC-safe. Its stock launch code supplies an
    // arc instead of Speed; use a single stock actor, including its damage.
    if(C==class'P_DeckGunProjectile' && !Spec.bOverrideDamage && Spec.PlayerKnockback==0)
    {
        Instigator=Link.Zed;
        Direct=Spawn(class'FrightScript.DeckGunProjectile',Self,,Start,R);
        if(Direct==None) Host.FailedShots++;
        else
        {
            Direct.Velocity=DeckVelocity(Direct,Start,TargetPoint,Direction);
            Host.Shots++;
        }
        Sent++; return;
    }
    F=Spawn(class'Flight'); F.Host=Host; F.Source=Link.Zed; F.Spec=Spec; F.AimTarget=Target;
    F.Instigator=Link.Zed;
    Host.Pending=F;
    F.Authority=F.Spawn(C,F,,Start,R);
    Host.Pending=None;
    if(F.Authority==None) { Host.FailedShots++; F.Destroy(); }
    else if(C==class'P_DeckGunProjectile')
    {
        F.Authority.Velocity=DeckVelocity(F.Authority,Start,TargetPoint,Direction);
        if(F.Visual!=None) F.Visual.Velocity=F.Authority.Velocity;
    }
    Sent++;
}
function vector DeckVelocity(Projectile P,vector Start,vector End,vector Direction)
{
    local float Hang;
    local vector Speed;
    if(Target==None) return P.Velocity;
    Hang=FMax(0.1,class'FrightScript.DeckGun'.default.ProjectileHangTime*(1.1/Level.TimeDilation));
    Speed=Direction*VSize(End-Start)/Hang;
    Speed.Z-=0.5*PhysicsVolume.Gravity.Z*Hang;
    return Speed;
}
function Tick(float Delta)
{
    if(!CanContinue()) { Destroy(); return; }
    if(Level.TimeSeconds<NextShot) return;
    if(Spec.Interval==0)
    {
        while(Sent<Spec.Count && !bDeleteMe) Fire();
    }
    else
    {
        // Keep fractional tick time between shots. After a stall start a fresh interval.
        if(Sent==0 || Level.TimeSeconds-NextShot>=Spec.Interval) NextShot=Level.TimeSeconds;
        NextShot+=Spec.Interval;
        Fire();
    }
    if(Sent>=Spec.Count) Destroy();
}
function Destroyed()
{
    if(Link!=None && Link.Running[Slot]==Self) Link.Running[Slot]=None;
    Super.Destroyed();
}
defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
}
