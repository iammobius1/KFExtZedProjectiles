// SPDX-License-Identifier: GPL-3.0-only
class Manager extends Mutator config(KFExtZedProjectiles);
var config bool bEnabled;
var config int BehaviorCount;
var config string BloatPool,HuskPool,RocketPool,GunPool;
var config byte BloatSelection,HuskSelection,RocketSelection,GunSelection;
var DamageRules Policy;
var NPCInfo TeamMetadata;
var NPCTeam Team;
var VisualSource VisualPawn;
var OrphanPawn OrphanSource;
var Flight Active,Pending;
var int Shots,BlockedShots,FailedShots,Suppressed,Volleys,Conflicts;
var byte OriginalRelevant[4];
var bool OrderSafe;

static function FillPlayInfo(PlayInfo PI)
{
    local int I;
    Super.FillPlayInfo(PI);
    PI.AddSetting("Zed projectiles","bEnabled","Enable replacements",0,0,"Check");
    PI.AddSetting("Zed projectiles","BehaviorCount","Editable behavior slots",0,1,"Text","2;1:16");
    PI.AddSetting("Zed projectiles","BloatPool","Bloat vomit: behavior pool",0,2,"Text","128");
    PI.AddSetting("Zed projectiles","BloatSelection","Bloat vomit: selection",0,3,"Select","0;Random per zed;1;Random per attack");
    PI.AddSetting("Zed projectiles","HuskPool","Husk fireball: behavior pool",0,4,"Text","128");
    PI.AddSetting("Zed projectiles","HuskSelection","Husk fireball: selection",0,5,"Select","0;Random per zed;1;Random per attack");
    PI.AddSetting("Zed projectiles","RocketPool","Patriarch rockets: behavior pool",0,6,"Text","128");
    PI.AddSetting("Zed projectiles","RocketSelection","Patriarch rockets: selection",0,7,"Select","0;Random per zed;1;Random per attack");
    PI.AddSetting("Zed projectiles","GunPool","Patriarch machine gun: behavior pool",0,8,"Text","128");
    PI.AddSetting("Zed projectiles","GunSelection","Patriarch machine gun: selection",0,9,"Select","0;Random per zed;1;Random per attack");
    for(I=1;I<=Clamp(default.BehaviorCount,1,16);I++)
        class'Behavior'.static.Describe(PI,Profile(I),I);
}
static event string GetDescriptionText(string P)
{
    if(InStr(P,"Pool")>=0) return "Comma-separated behavior slot numbers, for example 1,2,4. Optional weights: 1:3,2:1 gives slot 1 three times the chance. Empty or invalid pool keeps the stock attack. Slots must be enabled and visible within Editable behavior slots. Changes apply to subsequent attacks.";
    if(InStr(P,"Selection")>=0) return "Per zed retains its selected slot while that slot remains enabled in this attack's pool. Per attack draws once for the whole volley. Behavior settings are captured at volley start; live shots are unaffected.";
    if(P=="BehaviorCount") return "1-16 reusable slots. Increase and save, then reload this page to configure additional behaviors. Slot numbers are stable; names are editable. Hidden slots are not selected.";
    if(P=="bEnabled") return "Disable to retain stock attacks on subsequent selections. Existing volleys and projectiles finish using their captured settings.";
    return Super.GetDescriptionText(P);
}
static function class<Behavior> Profile(int I)
{
    if(I<1 || I>16) return None;
    return class<Behavior>(DynamicLoadObject("KFExtZedProjectiles.Behavior" $ I $ "Slot",class'Class'));
}
function string Pool(int Slot)
{
    switch(Slot) { case 0:return default.BloatPool; case 1:return default.HuskPool; case 2:return default.RocketPool; case 3:return default.GunPool; }
}
function byte Mode(int Slot)
{
    switch(Slot) { case 0:return default.BloatSelection; case 1:return default.HuskSelection; case 2:return default.RocketSelection; case 3:return default.GunSelection; }
}
function Binding LinkFor(KFMonster Z)
{
    local Binding B;
    foreach DynamicActors(class'Binding',B) if(B.Zed==Z && B.Host==Self) return B;
    B=Spawn(class'Binding'); B.Host=Self; B.Zed=Z; B.SetTimer(1,true);
    return B;
}
static function int PositiveInteger(string Text)
{
    local int I,N,C;
    while(Left(Text,1)==" " || Left(Text,1)==Chr(9) || Left(Text,1)==Chr(160)) Text=Mid(Text,1);
    while(Right(Text,1)==" " || Right(Text,1)==Chr(9) || Right(Text,1)==Chr(160)) Text=Left(Text,Len(Text)-1);
    if(Len(Text)==0 || Len(Text)>5) return 0;
    for(I=0;I<Len(Text);I++)
    {
        C=Asc(Mid(Text,I,1))-48;
        if(C<0 || C>9) return 0;
        N=N*10+C;
    }
    return N;
}
function int Choose(Binding B,int Slot)
{
    local string Rest,Token,WeightText;
    local int I,W,Total,Chosen;
    local class<Behavior> C;
    local bool Retained;
    if(!default.bEnabled || !OrderSafe) return -1;
    Rest=Pool(Slot); Chosen=-1;
    while(Rest!="")
    {
        if(!Divide(Rest,",",Token,Rest)) { Token=Rest; Rest=""; }
        W=1;
        if(Divide(Token,":",Token,WeightText)) W=Min(PositiveInteger(WeightText),10000);
        I=PositiveInteger(Token);
        if(I<1 || I>Clamp(default.BehaviorCount,1,16) || W==0) continue;
        C=Profile(I);
        if(C==None || !C.default.bEnabled || C.default.Projectile < -1 || C.default.Projectile>=class'Catalog'.static.Size()) continue;
        if(B.Selected[Slot]==I) Retained=true;
        Total+=W; if(Rand(Total)<W) Chosen=I;
    }
    if(Mode(Slot)==0 && Retained) return B.Selected[Slot];
    B.Selected[Slot]=Chosen;
    return Chosen;
}
function bool StartAttack(KFMonster Z,int Slot,vector Where,rotator Aim,optional Actor Target,optional float Delay)
{
    local Binding B;
    local int I;
    local class<Behavior> C;
    local Volley V;
    if(Z==None || Z.Health<=0) return false;
    B=LinkFor(Z);
    // Three stock bloat callbacks form one simultaneous attack.
    if(B.LastCallback[Slot]==Level.TimeSeconds) return bool(B.LastDecision[Slot]);
    if(B.Running[Slot]!=None) return true;
    if(default.bEnabled && OrderSafe && Level.TimeSeconds<B.NextAllowed[Slot]) return true;
    B.LastCallback[Slot]=Level.TimeSeconds;
    B.LastDecision[Slot]=0;
    I=Choose(B,Slot); if(I<0) return false;
    C=Profile(I); if(C.default.Projectile==-1) return false;
    B.LastDecision[Slot]=1;
    V=Spawn(class'Volley'); V.Host=Self; V.Link=B; V.Slot=Slot;
    V.Spec=class'Behavior'.static.Snapshot(C);
    V.Origin=Where; V.Aim=Aim; V.Target=Target; V.NextShot=Level.TimeSeconds+Delay;
    B.Running[Slot]=V; B.NextAllowed[Slot]=Level.TimeSeconds+V.Spec.Cooldown;
    Volleys++;
    return true;
}
function Disarm(Projectile P)
{
    P.RemoteRole=ROLE_None; P.SetCollision(false,false,false); P.Damage=0;
    if(LAWProj(P)!=None) { LAWProj(P).bHasExploded=true; LAWProj(P).bDisintegrated=true; }
    if(Nade(P)!=None) { Nade(P).bHasExploded=true; Nade(P).bDisintegrated=true; }
    if(PipeBombProjectile(P)!=None) { PipeBombProjectile(P).bHasExploded=true; PipeBombProjectile(P).bDisintegrated=true; }
}
function bool Intercept(Actor A)
{
    local Projectile P;
    local KFMonster Z;
    local int Slot;
    local Actor Target;
    P=Projectile(A); if(P==None || Flight(P.Owner)!=None) return false;
    Z=KFMonster(P.Instigator); if(Z==None) return false;
    Slot=-1;
    if(P.Class==class'KFBloatVomit' && ZombieBloat(Z)!=None) Slot=0;
    else if((P.Class==class'HuskFireProjectile' || P.Class==class'HuskFireProjectile_HALLOWEEN') && ZombieHusk(Z)!=None) Slot=1;
    else if(P.Class==class'BossLAWProj' && ZombieBoss(Z)!=None) Slot=2;
    if(Slot<0) return false;
    if(Z.Controller!=None) Target=Z.Controller.Target;
    if(!StartAttack(Z,Slot,P.Location,P.Rotation,Target)) return false;
    Suppressed++; Disarm(P); P.Destroy(); return true;
}
function bool AlwaysKeep(Actor Other)
{
    if(Intercept(Other)) return true;
    return Super.AlwaysKeep(Other);
}
function bool CheckReplacement(Actor Other,out byte bSuperRelevant)
{
    if(VisualSource(Other.Instigator)!=None && Projectile(Other)!=None)
        class'Catalog'.static.MakeHarmless(Projectile(Other));
    if(ZombieBoss(Other)!=None)
    {
        if(Pawn(Other).ControllerClass==class'BossZombieController') Pawn(Other).ControllerClass=class'BossController';
        else if(Pawn(Other).ControllerClass!=class'BossController')
        { Conflicts++; Log("Zed projectiles: custom boss controller retained; machine gun replacement unavailable for " $ Other.Class); }
    }
    return !Intercept(Other);
}
function PostBeginPlay()
{
    local int I;
    local class<Projectile> C;
    Super.PostBeginPlay();
    // The stock FrightYard cannon class is shipped with clients, but its package
    // is not normally mapped when another map is running. Never map this mod.
    AddToPackageMap("FrightScript");
    Team=Spawn(class'NPCTeam'); TeamMetadata=Spawn(class'NPCInfo'); TeamMetadata.Team=Team;
    VisualPawn=Spawn(class'VisualSource'); VisualPawn.PlayerReplicationInfo=TeamMetadata;
    OrphanSource=Spawn(class'OrphanPawn'); OrphanSource.PlayerReplicationInfo=TeamMetadata;
    OrphanSource.Controller=Spawn(class'OrphanController');
    Policy=Spawn(class'DamageRules'); Policy.Host=Self;
    if(Level.Game.GameRulesModifiers==None) Level.Game.GameRulesModifiers=Policy;
    else Level.Game.GameRulesModifiers.AddGameRules(Policy);
    for(I=0;I<4;I++)
    {
        C=Original(I); OriginalRelevant[I]=byte(C.default.bGameRelevant); C.default.bGameRelevant=false;
    }
    class'Catalog'.static.Preload();
    SetTimer(0.01,false);
}
function Timer()
{
    local Mutator M;
    for(M=Level.Game.BaseMutator;M!=None && M!=Self;M=M.NextMutator)
        if(M.bUserAdded)
        {
            OrderSafe=false; Conflicts++;
            Log("Zed projectiles disabled: place KFExtZedProjectiles.Manager first in the user mutator list. Earlier mutator: " $ M.Class);
            return;
        }
}
static function class<Projectile> Original(int I)
{
    switch(I) { case 0:return class'KFBloatVomit'; case 1:return class'HuskFireProjectile'; case 2:return class'HuskFireProjectile_HALLOWEEN'; case 3:return class'BossLAWProj'; }
}
function Destroyed()
{
    local int I;
    local class<Projectile> C;
    for(I=0;I<4;I++) { C=Original(I); C.default.bGameRelevant=bool(OriginalRelevant[I]); }
    Super.Destroyed();
}
defaultproperties
{
    bEnabled=True
    OrderSafe=True
    GroupName="KFExtZedProjectiles"
    BehaviorCount=4
    BloatPool="1"
    HuskPool="1"
    RocketPool="1"
    GunPool="1"
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
    FriendlyName="Zed projectiles"
    Description="Reusable projectile behaviors for Bloat, Husk and Patriarch attacks. Random selection per zed or per attack. Server-only; stock clients need no download."
}
