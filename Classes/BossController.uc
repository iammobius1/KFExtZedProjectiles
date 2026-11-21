// SPDX-License-Identifier: GPL-3.0-only
class BossController extends BossZombieController;
var Manager Host;
var Binding Link;
var bool Replacing, FiringAnimation, CheckedWindup;
function PostBeginPlay()
{
    Super.PostBeginPlay();
    foreach DynamicActors(class'Manager',Host) break;
}
function SetWaitForAnimTimout(float Duration, name Sequence)
{
    Super.SetWaitForAnimTimout(Duration,Sequence);
    if(Sequence=='PreFireMG') CheckedWindup=false;
}
function bool TakeGunAttack(Actor A)
{
    local ZombieBoss B;
    B=ZombieBoss(Pawn);
    if(!CheckedWindup && AnimWaitingFor=='PreFireMG' && B!=None && Host!=None && B.IsInState('FireChaingun'))
    {
        CheckedWindup=true;
        if(A==None) A=Enemy;
        if(Host.StartAttack(B,3,B.GetBoneCoords('tip').Origin,B.Rotation,A,FMax(0,WaitAnimTimeout)))
        {
            // Keep stock damage/charge/heal handling in FireChaingun, but
            // prevent its AnimEnd event from enabling the hitscan loop.
            B.Disable('AnimEnd'); B.bFireAtWill=false;
            Link=Host.LinkFor(B);
            Replacing=true;
            FiringAnimation=false;
            B.bShotAnim=true; B.bMinigunning=true; B.TraceHitPos=vect(0,0,0);
            GotoState('ProjectileBurst');
            return true;
        }
    }
    return false;
}
function bool FireWeaponAt(Actor A)
{
    local bool Result;
    Result=Super.FireWeaponAt(A);
    TakeGunAttack(A);
    return Result;
}
// The stock AI also calls Pawn.RangedAttack directly. Both entry paths wait
// for PreFireMG before enabling hitscan. A stock selection gets one roll.
state WaitForAnim
{
    function Tick(float Delta)
    {
        if(!TakeGunAttack(Target)) Super.Tick(Delta);
    }
    event AnimEnd(int Channel)
    {
        if(!TakeGunAttack(Target)) Super.AnimEnd(Channel);
    }
}
state ProjectileBurst
{
    ignores Timer,EnemyNotVisible;
    event AnimEnd(int Channel) {}
    function bool FireWeaponAt(Actor A) { return true; }
    function Tick(float Delta)
    {
        local ZombieBoss B;
        B=ZombieBoss(Pawn);
        if(B==None || B.Health<=0 || !B.IsInState('FireChaingun'))
        { GotoState('ZombieHunt'); return; }
        B.bFireAtWill=false;
        if(Link==None || Link.Running[3]==None)
        {
            B.Enable('AnimEnd'); B.GotoState('');
            B.bShotAnim=true; B.SetAnimAction('FireEndMG');
            B.HandleWaitForAnim('FireEndMG'); return;
        }
        if(Enemy!=None) { Target=Enemy; Focus=Enemy; Link.Running[3].Target=Enemy; }
        B.Acceleration=vect(0,0,0);
        if(Link.Running[3].Sent>0 && !FiringAnimation)
        { B.SetAnimAction('FireMG'); B.AmbientSound=B.MiniGunFireSound; FiringAnimation=true; }
    }
    function EndState()
    {
        local ZombieBoss B;
        B=ZombieBoss(Pawn);
        if(Link!=None && Link.Running[3]!=None) Link.Running[3].Destroy();
        if(B!=None)
        {
            B.Enable('AnimEnd'); B.bFireAtWill=false;
            if(B.IsInState('FireChaingun'))
            {
                B.GotoState(''); B.bShotAnim=false; B.bWaitForAnim=false;
            }
            // If damage already moved the boss into another state, preserve
            // that state's animation, sound and movement flags.
            if(Link!=None) B.LastChainGunTime=FMax(B.LastChainGunTime,Link.NextAllowed[3]);
        }
        Replacing=false;
    }
}
defaultproperties
{
    RemoteRole=ROLE_None
}
