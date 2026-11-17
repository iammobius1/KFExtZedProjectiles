// SPDX-License-Identifier: GPL-3.0-only
class Behavior extends Info abstract config(KFExtZedProjectiles);

struct Settings
{
    var string Label;
    var int Projectile, Count;
    var int ShrapnelMin, ShrapnelMax;
    var bool bOverrideDamage;
    var int DamagePoints;
    var float Interval, Cooldown, Spread;
};
var config string Label;
var config int Projectile, Count;
var config int ShrapnelMin, ShrapnelMax;
var config bool bOverrideDamage;
var config int DamagePoints;
var config float Interval, Cooldown, Spread;
var config bool bEnabled;

static function Settings Snapshot(class<Behavior> B)
{
    local Settings S;
    S.Label=B.default.Label; S.Projectile=B.default.Projectile;
    S.Count=Clamp(B.default.Count,1,64);
    S.Interval=FClamp(B.default.Interval,0,10);
    S.Cooldown=FClamp(B.default.Cooldown,0,300);
    S.Spread=FClamp(B.default.Spread,0,45);
    S.ShrapnelMin=Clamp(Min(B.default.ShrapnelMin,B.default.ShrapnelMax),0,128);
    S.ShrapnelMax=Clamp(Max(B.default.ShrapnelMin,B.default.ShrapnelMax),0,128);
    S.bOverrideDamage=B.default.bOverrideDamage;
    S.DamagePoints=Clamp(B.default.DamagePoints,-10000,10000);
    return S;
}

static function Describe(PlayInfo PI,class<Behavior> B,int Slot)
{
    local string G;
    PI.AddClass(B);
    // Stable filter keys survive renames and the stock UI's space escaping.
    G="Projectile behavior " $ Slot;
    PI.AddSetting(G,"bEnabled","Available for selection",0,0,"Check");
    PI.AddSetting(G,"Label","Behavior name",0,1,"Text","48");
    PI.AddSetting(G,"Projectile","Projectile",0,2,"Select",class'Catalog'.static.Options());
    PI.AddSetting(G,"Count","Projectiles per attack",0,3,"Text","3;1:64");
    PI.AddSetting(G,"Interval","Seconds between shots",0,4,"Text","8;0:10");
    PI.AddSetting(G,"Cooldown","Minimum attack interval (seconds)",0,5,"Text","8;0:300");
    PI.AddSetting(G,"Spread","Spread half-angle (degrees)",0,6,"Text","8;0:45");
    PI.AddSetting(G,"ShrapnelMin","Fragments per explosion (minimum)",0,7,"Text","3;0:128");
    PI.AddSetting(G,"ShrapnelMax","Fragments per explosion (maximum)",0,8,"Text","3;0:128");
    PI.AddSetting(G,"bOverrideDamage","Override stock health effect",0,9,"Check");
    PI.AddSetting(G,"DamagePoints","Damage (+) or healing (-) in HP",0,10,"Text","6;-10000:10000");
    PI.PopClass();
}
static event string GetDescriptionText(string P)
{
    switch(P)
    {
        case "Label": return "Reusable behavior name. Assign its numbered slot to one or more attack pools. Renaming does not change assignments or section addresses.";
        case "bEnabled": return "Disabled behaviors are omitted from future selections. Existing volleys and projectiles keep their snapshots.";
        case "Projectile": return "Stock projectile appearance and behavior, with server-side compatibility handling. Stock attack preserves the original attack. Applied to the next volley; clients need no package.";
        case "Count": return "Total projectiles in one attack, not a multiplier on the original volley. 1-64. Existing volleys keep their snapshot.";
        case "Interval": return "Zero fires a simultaneous volley; positive values space shots in seconds. Death or interruption cancels pending shots.";
        case "Cooldown": return "Minimum time from one selected attack to the next. Stock AI can wait longer; this does not force attacks through walls or override healing.";
        case "Spread": return "Random angular dispersion around the target direction. Zero aims straight. Does not modify the projectile's stock speed, bounce or guidance.";
        case "bOverrideDamage": return "Use the signed HP value for this projectile and its fragments. Clear this to restore the original damage, healing or zap behavior. Takes effect on the next volley.";
        case "DamagePoints": return "With the override enabled, 5 deals five base damage, -5 restores five HP up to maximum health, and 0 has no health effect. Each projectile can affect each living target once.";
        case "ShrapnelMin":
        case "ShrapnelMax": return "Hand grenades and pipe bombs only. Each explosion rolls an inclusive count. Stock 5-10, equal values for a fixed count, both zero for blast only. New volleys use the saved values. Clients draw stock shrapnel.";
    }
    return Super.GetDescriptionText(P);
}
defaultproperties
{
    bEnabled=True
    Label="Stock"
    Projectile=-1
    Count=1
    Interval=0.15
    Cooldown=2
    ShrapnelMin=5
    ShrapnelMax=10
    bOverrideDamage=False
    DamagePoints=0
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
}
