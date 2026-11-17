// SPDX-License-Identifier: GPL-3.0-only
class Flight extends Info;
var Manager Host;
var Pawn Source;
var Actor AimTarget;
var Behavior.Settings Spec;
var Projectile Authority, Visual;
var int Depth;
var PlayerReplicationInfo SavedInfo;
var Flight Previous;
var bool Bound;
var bool DamageQueued;
var int QueuedDamage,QueuedIndex;
var Pawn QueuedInstigator;
var vector QueuedLocation,QueuedMomentum;
var class<DamageType> QueuedType;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    // Also collect a secondary projectile rejected before PostBeginPlay/Bind.
    SetTimer(0.2,true);
}

static function Flight AttachFlight(Projectile P)
{
    local Flight F,Parent;
    local Manager M;
    local Actor A;
    for(A=P.Owner;A!=None;A=A.Owner)
        if(Flight(A)!=None) { Parent=Flight(A); break; }
    if(Parent==None)
        foreach P.DynamicActors(class'Manager',M)
        { Parent=M.Active; if(Parent==None) Parent=M.Pending; break; }
    if(Parent==None) return None;
    F=Parent;
    if(F.Authority!=None)
    {
        F=P.Spawn(class'Flight'); F.Host=Parent.Host; F.Source=Parent.Source;
        F.Spec=Parent.Spec; F.AimTarget=Parent.AimTarget;
    }
    F.Authority=P; P.SetOwner(F); P.Instigator=F.Source;
    return F;
}

static function ScaleDamage(Projectile P,int Percent)
{
    local float Scale;
    local string Impact;
    if(Percent==100) return;
    Scale=float(Percent)/100.0;
    P.Damage*=Scale;
    // Several unrelated stock families use a second integer for contact damage.
    Impact=P.GetPropertyText("ImpactDamage");
    if(Impact!="") P.SetPropertyText("ImpactDamage",string(Round(float(Impact)*Scale)));
    if(KFBloatVomit(P)!=None)
        KFBloatVomit(P).BaseDamage=Round(KFBloatVomit(P).BaseDamage*Scale);
}
function Enter()
{
    if(Depth++!=0) return;
    Previous=Host.Active; Host.Active=Self;
    if(Source==None)
    {
        Source=Host.OrphanSource;
        if(Authority!=None) Authority.Instigator=Source;
    }
    if(Source!=None)
    {
        SavedInfo=Source.PlayerReplicationInfo;
        if(SavedInfo==None) Source.PlayerReplicationInfo=Host.TeamMetadata;
    }
}
function Leave()
{
    Depth--;
    if(Depth!=0) return;
    if(Source!=None) Source.PlayerReplicationInfo=SavedInfo;
    Host.Active=Previous; Previous=None;
}
function bool TouchAllowed(Actor A)
{
    return A!=None && A!=Source && A.Base!=Source && A.Owner!=Source && A.Owner!=Self;
}
function bool DeferDamage(int Amount,Pawn By,vector Where,vector Momentum,class<DamageType> Kind,int Index)
{
    // Stock rockets can recursively detonate one another inside HurtRadius.
    // Move cross-projectile callbacks to the next timer turn, bounding the
    // script stack without removing their explosion/chain behavior.
    if(Host.Active==None || Host.Active==Self) return false;
    if(!DamageQueued)
    {
        DamageQueued=true; QueuedDamage=Amount; QueuedInstigator=By;
        QueuedLocation=Where; QueuedMomentum=Momentum; QueuedType=Kind; QueuedIndex=Index;
        SetTimer(0.01,false);
    }
    return true;
}
function Bind()
{
    local class<Projectile> C;
    local int I;
    if(Bound || Authority==None) return;
    Bound=true;
    // The stock Husk and Patriarch initialize difficulty damage in PostBeginPlay.
    ScaleDamage(Authority,Spec.DamagePercent);
    I=class'Catalog'.static.Index(Authority.Class);
    if(I<0) return;
    C=class'Catalog'.static.Stock(I);
    // M99 attaches to actors touched at spawn. Its presentation must not
    // attach to a private authority actor that clients cannot resolve.
    if(M99Bullet(Authority)!=None) Authority.bBlockHitPointTraces=false;
    if(Nade(Authority)!=None) Nade(Authority).ShrapnelClass=class'P_KFShrapnel';
    if(PipeBombProjectile(Authority)!=None)
    {
        PipeBombProjectile(Authority).ShrapnelClass=class'P_PipeBombShrapnel';
        PipeBombProjectile(Authority).PlacedTeam=254;
    }
    if(SeekerSixSeekingRocketProjectile(Authority)!=None)
        SeekerSixSeekingRocketProjectile(Authority).Seeking=AimTarget;
    if(KFShrapnel(Authority)!=None && I!=Spec.Projectile)
    { SetTimer(0.2,true); return; }
    Instigator=Host.VisualPawn;
    // Bullet/flame client code reads its instigator even for cosmetic work.
    // These families have no unguarded player-team requirement.
    if(ClassIsChildOf(C,class'ShotgunBullet') || ClassIsChildOf(C,class'CrossbowArrow') ||
       ClassIsChildOf(C,class'CrossbuzzsawBlade') || ClassIsChildOf(C,class'M99Bullet'))
        Instigator=Source;
    Visual=Spawn(C,Self,,Authority.Location,Authority.Rotation);
    if(Visual!=None)
    {
        class'Catalog'.static.MakeHarmless(Visual);
        // The presentation must not intercept the authority's precision
        // traces or a player's shot at the real projectile behind it.
        Visual.bBlockHitPointTraces=false; Visual.bProjTarget=false;
        Visual.Velocity=Authority.Velocity;
        if(M99Bullet(Visual)!=None)
        {
            // A 28,000-unit/s bullet can hit a nearby wall in its spawn tick,
            // before its first replication. Let stock clients simulate their
            // stock projectile defaults; retain this harmless server sender
            // until the authority's cleanup timer has allowed delivery.
            Visual.bReplicateMovement=false;
            Visual.SetPhysics(PHYS_None); Visual.Velocity=vect(0,0,0);
        }
        if(SeekerSixSeekingRocketProjectile(Visual)!=None)
            SeekerSixSeekingRocketProjectile(Visual).Seeking=AimTarget;
    }
    Host.Shots++;
    SetTimer(0.2,true);
}
function bool HasCustomFragments()
{
    return Spec.ShrapnelMin!=5 || Spec.ShrapnelMax!=10;
}

function EmitFragments(Projectile Parent,class<Projectile> FragmentClass)
{
    local int Count,I;
    Count=Spec.ShrapnelMin+Rand(Spec.ShrapnelMax-Spec.ShrapnelMin+1);
    for(I=0;I<Count;I++)
        Parent.Spawn(FragmentClass,Self,,Parent.Location,RotRand(true));
}

function Impact(vector Where,vector NormalHit)
{
    if(Visual==None || Visual.bDeleteMe) return;
    Visual.SetLocation(Where);
    // Relocation can touch a pawn and destroy the stock actor immediately.
    if(Visual!=None && !Visual.bDeleteMe) Visual.Explode(Where,NormalHit);
}
function Timer()
{
    if(DamageQueued)
    {
        DamageQueued=false;
        if(Authority!=None && !Authority.bDeleteMe)
            Authority.TakeDamage(QueuedDamage,QueuedInstigator,QueuedLocation,QueuedMomentum,QueuedType,QueuedIndex);
        SetTimer(0.2,true);
    }
    if(Authority!=None && !Authority.bDeleteMe) return;
    if(Visual!=None && !Visual.bDeleteMe)
    {
        Host.Disarm(Visual); Visual.Destroy();
    }
    Destroy();
}
defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
}
