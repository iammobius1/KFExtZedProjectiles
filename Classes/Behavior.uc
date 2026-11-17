// SPDX-License-Identifier: GPL-3.0-only
class Behavior extends Info abstract config(KFExtZedProjectiles);

struct Settings
{
    var string Label;
    var int Projectile, Count;
    var float Interval, Cooldown, Spread;
};
var config string Label;
var config int Projectile, Count;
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
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
}
