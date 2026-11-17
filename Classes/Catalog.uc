// SPDX-License-Identifier: GPL-3.0-only
class Catalog extends Object;
static function int Size() { return 49; }
static function class<Projectile> Stock(int I)
{
    switch(I)
    {
        case 0:return class'KFMod.AA12Bullet';
        case 1:return class'KFMod.BenelliBullet';
        case 2:return class'KFMod.BlowerBileAltProjectile';
        case 3:return class'KFMod.BlowerBileProjectile';
        case 4:return class'KFMod.BoomStickBullet';
        case 5:return class'KFChar.BossLAWProj';
        case 6:return class'KFMod.CrossbowArrow';
        case 7:return class'KFMod.CrossbuzzsawBlade';
        case 8:return class'FrightScript.DeckGunProjectile';
        case 9:return class'KFMod.FlameNade';
        case 10:return class'KFMod.FlameSpray';
        case 11:return class'KFMod.FlameTendril';
        case 12:return class'KFMod.FlareRevolverProjectile';
        case 13:return class'KFMod.HealingProjectile';
        case 14:return class'KFChar.HuskFireProjectile';
        case 15:return class'KFChar.HuskFireProjectile_HALLOWEEN';
        case 16:return class'KFMod.HuskGunProjectile';
        case 17:return class'KFMod.HuskGunProjectile_Strong';
        case 18:return class'KFMod.HuskGunProjectile_Weak';
        case 19:return class'KFMod.KFBloatVomit';
        case 20:return class'KFMod.KFShrapnel';
        case 21:return class'KFMod.KrissMHealingProjectile';
        case 22:return class'KFMod.KSGBullet';
        case 23:return class'KFMod.LAWProj';
        case 24:return class'KFMod.LAWProjDM';
        case 25:return class'KFMod.M203GrenadeProjectile';
        case 26:return class'KFMod.M32GrenadeProjectile';
        case 27:return class'KFMod.M79GrenadeProjectile';
        case 28:return class'KFMod.M7A3MHealinglProjectile';
        case 29:return class'KFMod.M99Bullet';
        case 30:return class'KFMod.MedicNade';
        case 31:return class'KFMod.MP5MHealinglProjectile';
        case 32:return class'KFMod.MP7MHealinglProjectile';
        case 33:return class'KFMod.Nade';
        case 34:return class'KFMod.NailGunProjectile';
        case 35:return class'KFMod.PipeBombProjectile';
        case 36:return class'KFMod.PipeBombShrapnel';
        case 37:return class'KFMod.SealSquealProjectile';
        case 38:return class'KFMod.SeekerSixRocketProjectile';
        case 39:return class'KFMod.SeekerSixSeekingRocketProjectile';
        case 40:return class'KFMod.ShotgunBullet';
        case 41:return class'KFMod.SPGrenadeProjectile';
        case 42:return class'KFMod.SPShotgunBullet';
        case 43:return class'KFMod.StunProj';
        case 44:return class'KFMod.TrenchgunBullet';
        case 45:return class'KFMod.ZEDGunProjectile';
        case 46:return class'KFMod.ZEDMKIIPrimaryProjectile';
        case 47:return class'KFMod.ZEDMKIISecondaryProjectile';
        case 48:return class'KFMod.ZombieShotgunBullet';
    }
    return None;
}
static function class<Projectile> Adapter(int I)
{
    switch(I)
    {
        case 0:return class'P_AA12Bullet';
        case 1:return class'P_BenelliBullet';
        case 2:return class'P_BlowerBileAltProjectile';
        case 3:return class'P_BlowerBileProjectile';
        case 4:return class'P_BoomStickBullet';
        case 5:return class'P_BossLAWProj';
        case 6:return class'P_CrossbowArrow';
        case 7:return class'P_CrossbuzzsawBlade';
        case 8:return class'P_DeckGunProjectile';
        case 9:return class'P_FlameNade';
        case 10:return class'P_FlameSpray';
        case 11:return class'P_FlameTendril';
        case 12:return class'P_FlareRevolverProjectile';
        case 13:return class'P_HealingProjectile';
        case 14:return class'P_HuskFireProjectile';
        case 15:return class'P_HuskFireProjectile_HALLOWEEN';
        case 16:return class'P_HuskGunProjectile';
        case 17:return class'P_HuskGunProjectile_Strong';
        case 18:return class'P_HuskGunProjectile_Weak';
        case 19:return class'P_KFBloatVomit';
        case 20:return class'P_KFShrapnel';
        case 21:return class'P_KrissMHealingProjectile';
        case 22:return class'P_KSGBullet';
        case 23:return class'P_LAWProj';
        case 24:return class'P_LAWProjDM';
        case 25:return class'P_M203GrenadeProjectile';
        case 26:return class'P_M32GrenadeProjectile';
        case 27:return class'P_M79GrenadeProjectile';
        case 28:return class'P_M7A3MHealinglProjectile';
        case 29:return class'P_M99Bullet';
        case 30:return class'P_MedicNade';
        case 31:return class'P_MP5MHealinglProjectile';
        case 32:return class'P_MP7MHealinglProjectile';
        case 33:return class'P_Nade';
        case 34:return class'P_NailGunProjectile';
        case 35:return class'P_PipeBombProjectile';
        case 36:return class'P_PipeBombShrapnel';
        case 37:return class'P_SealSquealProjectile';
        case 38:return class'P_SeekerSixRocketProjectile';
        case 39:return class'P_SeekerSixSeekingRocketProjectile';
        case 40:return class'P_ShotgunBullet';
        case 41:return class'P_SPGrenadeProjectile';
        case 42:return class'P_SPShotgunBullet';
        case 43:return class'P_StunProj';
        case 44:return class'P_TrenchgunBullet';
        case 45:return class'P_ZEDGunProjectile';
        case 46:return class'P_ZEDMKIIPrimaryProjectile';
        case 47:return class'P_ZEDMKIISecondaryProjectile';
        case 48:return class'P_ZombieShotgunBullet';
    }
    return None;
}
static function int Index(class<Projectile> C)
{
    local int I;
    for(I=0;I<Size();I++) if(C==Adapter(I) || C==Stock(I)) return I;
    return -1;
}
static function string Options()
{
    return "-1;Stock attack"
        $ ";0;AA12 pellet"
        $ ";1;Benelli pellet"
        $ ";2;Bile blower: alternate"
        $ ";3;Bile blower: primary"
        $ ";4;Boomstick pellet"
        $ ";5;Patriarch rocket"
        $ ";6;Crossbow arrow"
        $ ";7;Buzzsaw blade"
        $ ";8;Fright Yard deck-gun shell"
        $ ";9;Incendiary grenade"
        $ ";10;Flame spray"
        $ ";11;Flamethrower flame"
        $ ";12;Flare pistol round"
        $ ";13;Healing dart"
        $ ";14;Husk fireball"
        $ ";15;Halloween Husk fireball"
        $ ";16;Husk gun: standard"
        $ ";17;Husk gun: strong"
        $ ";18;Husk gun: weak"
        $ ";19;Bloat vomit"
        $ ";20;Grenade fragment"
        $ ";21;Kriss healing dart"
        $ ";22;KSG pellet"
        $ ";23;LAW rocket"
        $ ";24;LAW rocket: deathmatch variant"
        $ ";25;M203 grenade"
        $ ";26;M32 grenade"
        $ ";27;M79 grenade"
        $ ";28;M7A3 healing dart"
        $ ";29;M99 bullet"
        $ ";30;Medic grenade"
        $ ";31;MP5 healing dart"
        $ ";32;MP7 healing dart"
        $ ";33;Hand grenade"
        $ ";34;Nailgun nail"
        $ ";35;Pipe bomb"
        $ ";36;Pipe-bomb fragment"
        $ ";37;Seal Squeal harpoon"
        $ ";38;Seeker Six rocket"
        $ ";39;Seeker Six guided rocket"
        $ ";40;Shotgun pellet"
        $ ";41;Steam grenade"
        $ ";42;Steam shotgun pellet"
        $ ";43;Legacy stun grenade"
        $ ";44;Trenchgun pellet"
        $ ";45;ZED gun round"
        $ ";46;ZED MkII: primary"
        $ ";47;ZED MkII: secondary"
        $ ";48;Zombie shotgun pellet"
        ;
}
static function Preload()
{
    class'KFChar.BossLAWProj'.static.PreloadAssets();
    class'P_BossLAWProj'.static.PreloadAssets();
    class'KFMod.CrossbowArrow'.static.PreloadAssets();
    class'P_CrossbowArrow'.static.PreloadAssets();
    class'KFMod.CrossbuzzsawBlade'.static.PreloadAssets();
    class'P_CrossbuzzsawBlade'.static.PreloadAssets();
    class'KFMod.FlareRevolverProjectile'.static.PreloadAssets();
    class'P_FlareRevolverProjectile'.static.PreloadAssets();
    class'KFMod.HealingProjectile'.static.PreloadAssets();
    class'P_HealingProjectile'.static.PreloadAssets();
    class'KFChar.HuskFireProjectile'.static.PreloadAssets();
    class'P_HuskFireProjectile'.static.PreloadAssets();
    class'KFChar.HuskFireProjectile_HALLOWEEN'.static.PreloadAssets();
    class'P_HuskFireProjectile_HALLOWEEN'.static.PreloadAssets();
    class'KFMod.HuskGunProjectile'.static.PreloadAssets();
    class'P_HuskGunProjectile'.static.PreloadAssets();
    class'KFMod.HuskGunProjectile_Strong'.static.PreloadAssets();
    class'P_HuskGunProjectile_Strong'.static.PreloadAssets();
    class'KFMod.HuskGunProjectile_Weak'.static.PreloadAssets();
    class'P_HuskGunProjectile_Weak'.static.PreloadAssets();
    class'KFMod.KrissMHealingProjectile'.static.PreloadAssets();
    class'P_KrissMHealingProjectile'.static.PreloadAssets();
    class'KFMod.LAWProj'.static.PreloadAssets();
    class'P_LAWProj'.static.PreloadAssets();
    class'KFMod.LAWProjDM'.static.PreloadAssets();
    class'P_LAWProjDM'.static.PreloadAssets();
    class'KFMod.M203GrenadeProjectile'.static.PreloadAssets();
    class'P_M203GrenadeProjectile'.static.PreloadAssets();
    class'KFMod.M32GrenadeProjectile'.static.PreloadAssets();
    class'P_M32GrenadeProjectile'.static.PreloadAssets();
    class'KFMod.M79GrenadeProjectile'.static.PreloadAssets();
    class'P_M79GrenadeProjectile'.static.PreloadAssets();
    class'KFMod.M7A3MHealinglProjectile'.static.PreloadAssets();
    class'P_M7A3MHealinglProjectile'.static.PreloadAssets();
    class'KFMod.M99Bullet'.static.PreloadAssets();
    class'P_M99Bullet'.static.PreloadAssets();
    class'KFMod.MP5MHealinglProjectile'.static.PreloadAssets();
    class'P_MP5MHealinglProjectile'.static.PreloadAssets();
    class'KFMod.MP7MHealinglProjectile'.static.PreloadAssets();
    class'P_MP7MHealinglProjectile'.static.PreloadAssets();
    class'KFMod.NailGunProjectile'.static.PreloadAssets();
    class'P_NailGunProjectile'.static.PreloadAssets();
    class'KFMod.PipeBombProjectile'.static.PreloadAssets();
    class'P_PipeBombProjectile'.static.PreloadAssets();
    class'KFMod.SealSquealProjectile'.static.PreloadAssets();
    class'P_SealSquealProjectile'.static.PreloadAssets();
    class'KFMod.SeekerSixRocketProjectile'.static.PreloadAssets();
    class'P_SeekerSixRocketProjectile'.static.PreloadAssets();
    class'KFMod.SeekerSixSeekingRocketProjectile'.static.PreloadAssets();
    class'P_SeekerSixSeekingRocketProjectile'.static.PreloadAssets();
    class'KFMod.SPGrenadeProjectile'.static.PreloadAssets();
    class'P_SPGrenadeProjectile'.static.PreloadAssets();
    class'KFMod.TrenchgunBullet'.static.PreloadAssets();
    class'P_TrenchgunBullet'.static.PreloadAssets();
    class'KFMod.ZEDGunProjectile'.static.PreloadAssets();
    class'P_ZEDGunProjectile'.static.PreloadAssets();
    class'KFMod.ZEDMKIIPrimaryProjectile'.static.PreloadAssets();
    class'P_ZEDMKIIPrimaryProjectile'.static.PreloadAssets();
    class'KFMod.ZEDMKIISecondaryProjectile'.static.PreloadAssets();
    class'P_ZEDMKIISecondaryProjectile'.static.PreloadAssets();
}
static function MakeHarmless(Projectile P)
{
    local string Names[10];
    local int I;
    P.Damage=0; P.DamageRadius=0; P.MomentumTransfer=0; P.MyDamageType=class'DamageType';
    // Server-only radius guard; unlike collision flags this is not replicated.
    P.bHurtEntry=true;
    if(Nade(P)!=None) Nade(P).ShrapnelClass=class'NoFragment';
    if(PipeBombProjectile(P)!=None) PipeBombProjectile(P).ShrapnelClass=class'NoFragment';
    Names[0]="ImpactDamage"; Names[1]="BaseDamage"; Names[2]="HealBoostAmount";
    Names[3]="BurnDamage"; Names[4]="HealAmount"; Names[5]="HealPotency";
    for(I=0;I<6;I++)
        if(P.GetPropertyText(Names[I])!="") P.SetPropertyText(Names[I],"0");
}
