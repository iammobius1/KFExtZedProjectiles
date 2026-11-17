# SPDX-License-Identifier: GPL-3.0-only
"""Generate original adapter wrappers from SDK type signatures, not code bodies."""
from pathlib import Path
import argparse,json,re
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--sdk',type=Path,required=True)
parser.add_argument('--output',type=Path,required=True)
args=parser.parse_args()
SDK=args.sdk.resolve(strict=True)
OUT=args.output.resolve()
(OUT/'Classes').mkdir(parents=True,exist_ok=True)
types={}
for pkg in SDK.iterdir():
 if not pkg.is_dir():continue
 for p in (pkg/'Classes').glob('*.uc'):
  s=p.read_text(errors='replace');s=re.sub(r'/\*.*?\*/','',s,flags=re.S);s=re.sub(r'//[^\n]*','',s)
  m=re.search(r'\bclass\s+(\w+)\s+extends\s+(\w+)',s,re.I)
  if m:types[m[1].lower()]={'name':m[1],'parent':m[2].lower(),'pkg':pkg.name,'text':s}
def chain(n):
 seen=set()
 while n in types and n not in seen:
  seen.add(n);yield types[n];n=types[n]['parent']
def derives(n,base):return any(x['name'].lower()==base for x in chain(n))
items=[v for n,v in sorted(types.items()) if v['pkg'] in ('KFMod','KFChar','FrightScript') and derives(n,'projectile')]
expected=json.loads((Path(__file__).resolve().parents[1]/'docs/projectiles.json').read_text())
actual=[v['pkg']+'.'+v['name'] for v in items]
if actual!=[r['class'] for r in expected]:
 raise SystemExit('SDK catalog differs: preserve existing numeric IDs before regenerating.')
signatures={
'PreBeginPlay':('', ''),'PostBeginPlay':('',''),'PostNetBeginPlay':('',''),
'ProcessTouch':('Actor Other,vector HitLocation','Other,HitLocation'),
'Touch':('Actor Other','Other'),'HitWall':('vector HitNormal,Actor Wall','HitNormal,Wall'),
'Timer':('',''),'Tick':('float DeltaTime','DeltaTime'),'Landed':('vector HitNormal','HitNormal'),
'Explode':('vector HitLocation,vector HitNormal','HitLocation,HitNormal'),
'BlowUp':('vector HitLocation','HitLocation'),'Destroyed':('',''),
'TakeDamage':('int Damage,Pawn InstigatedBy,vector HitLocation,vector Momentum,class<DamageType> DamageType,optional int HitIndex','Damage,InstigatedBy,HitLocation,Momentum,DamageType,HitIndex'),
'HealOrHurt':('float DamageAmount,float DamageRadius,class<DamageType> DamageType,float Momentum,vector HitLocation','DamageAmount,DamageRadius,DamageType,Momentum,HitLocation'),
'HurtRadius':('float DamageAmount,float DamageRadius,class<DamageType> DamageType,float Momentum,vector HitLocation','DamageAmount,DamageRadius,DamageType,Momentum,HitLocation'),
'PhysicsVolumeChange':('PhysicsVolume NewVolume','NewVolume'),
'DelayedHurtRadius':('float DamageAmount,float DamageRadius,class<DamageType> DamageType,float Momentum,vector HitLocation','DamageAmount,DamageRadius,DamageType,Momentum,HitLocation')}
def wrapper(name,state=False):
 args,call=signatures[name]
 lines=[f'simulated function {name}({args})','{','    local Flight Saved;']
 direct = name=='ProcessTouch' and not any(derives(current_type.lower(),base) for base in ('grenade','pipebombprojectile'))
 if direct:lines+=['    local KFPawn ContactPawn;', '    local float PendingHeal;']
 if name=='PreBeginPlay' and not state:lines+=['    ZPFlight=class\'Flight\'.static.AttachFlight(Self);']
 lines+=['    Saved=ZPFlight;']
 if name=='TakeDamage':lines+=['    if(Saved!=None && Saved.DeferDamage(Damage,InstigatedBy,HitLocation,Momentum,DamageType,HitIndex)) return;']
 if name=='Explode' and derives(current_type.lower(),'lawproj'):lines+=['    if(bHasExploded) return;']
 custom_fragments = name=='Explode' and current_type in ('Nade','PipeBombProjectile')
 if custom_fragments:
  lines+=['    if(bHasExploded && Saved!=None && Saved.HasCustomFragments()) return;']
 if name in ('Touch','ProcessTouch'):lines+=['    if(Saved!=None && !Saved.TouchAllowed(Other)) return;']
 if name=='ProcessTouch' and current_type=='M99Bullet':lines+=['    if(KFPawn(Other)!=None) { Other=KFPawn(Other).AuxCollisionCylinder; HitLocation-=vector(Rotation)*64; }']
 lines+=['    if(Saved!=None) Saved.Enter();']
 if direct:
  lines+=['    if(Saved!=None && Saved.Spec.bOverrideDamage)', '    {',
          '        ContactPawn=Saved.SignedContact(Other,HitLocation);',
          '        if(ContactPawn!=None) PendingHeal=ContactPawn.healthToGive;', '    }']
 radius = name in ('HurtRadius','DelayedHurtRadius','HealOrHurt')
 if radius:
  lines+=['    if(Saved!=None && Saved.Spec.PlayerKnockback!=0) Saved.BlastDepth++;',
          '    if(Saved!=None && Saved.Spec.bOverrideDamage) Saved.SignedRadius(DamageRadius,HitLocation);',
          f'    else Super.{name}({call});',
          '    if(Saved!=None && Saved.Spec.PlayerKnockback!=0) Saved.FinishBlast(DamageRadius,HitLocation);']
 if name=='Explode':lines+=['    if(Saved!=None) Saved.Impact(HitLocation,HitNormal);']
 if custom_fragments:
  # This actor is server-local. Flight.Impact handles the stock presentation.
  lines+=['    if(Saved!=None && Saved.HasCustomFragments())','    {',
          '        bHasExploded=true;', '        BlowUp(HitLocation);']
  if current_type=='PipeBombProjectile':
   lines+=['        bTriggered=true;', '        SetTimer(0.1,false);']
  lines+=['        if(ExplodeSounds.Length>0) PlaySound(ExplodeSounds[Rand(ExplodeSounds.Length)],,2.0);',
          '        Saved.EmitFragments(Self,ShrapnelClass);']
  if current_type=='Nade':lines+=['        Destroy();']
  lines+=['    }','    else Super.Explode(HitLocation,HitNormal);']
 elif not radius:
  lines+=[f'    {"Super(Grenade)" if name=="Destroyed" and current_type=="StunProj" else "Super"}.{name}({call});']
 if direct:
  # KFPawn.TakeDamage(0) still cancels five queued healing points.
  lines+=['    if(ContactPawn!=None && !ContactPawn.bDeleteMe) ContactPawn.healthToGive=PendingHeal;']
 if name=='PostBeginPlay' and not state:lines+=['    if(Saved!=None && !bDeleteMe) Saved.Bind();']
 lines+=['    if(Saved!=None) Saved.Leave();','}']
 return '\n'.join(lines)
for v in items:
 current_type=v['name']
 ancestors=list(chain(v['name'].lower()));text='\n'.join(a['text'] for a in ancestors[:-1])
 methods=[]
 for name in signatures:
  if name in ('PreBeginPlay','PostBeginPlay') or re.search(r'(?:function|event)\s+'+name+r'\s*\([^)]*\)\s*\{',text,re.I):methods.append(wrapper(name))
 # Wrap state-specific callbacks as well: inheritance does not route them
 # through the overriding global function.
 states={}
 for a in ancestors:
  for m in re.finditer(r'\bstate\s+(\w+)(?:\s+extends\s+\w+)?\s*\{',a['text'],re.I):
   start=m.end();i=start;depth=1
   while depth and i<len(a['text']):
    depth+=(a['text'][i]=='{')-(a['text'][i]=='}');i+=1
   body=a['text'][start:i-1]
   states.setdefault(m[1],set()).update(n for n in signatures if re.search(r'(?:function|event)\s+'+n+r'\s*\(',body,re.I))
 for st,names in states.items():
  if names:methods.append('state '+st+'\n{\n'+'\n'.join(wrapper(n,True) for n in signatures if n in names)+'\n}')
 code='// SPDX-License-Identifier: GPL-3.0-only\nclass P_'+v['name']+' extends '+v['pkg']+'.'+v['name']+';\nvar Flight ZPFlight;\n'+'\n'.join(methods)+'\ndefaultproperties\n{\n    RemoteRole=ROLE_None\n    bAlwaysRelevant=False\n    bGameRelevant=True\n}\n'
 (OUT/'Classes'/('P_'+v['name']+'.uc')).write_text(code)
for i in range(1,17):
 (OUT/'Classes'/f'Behavior{i}Slot.uc').write_text(f'// SPDX-License-Identifier: GPL-3.0-only\nclass Behavior{i}Slot extends Behavior;\ndefaultproperties\n{{\n    Label="Behavior {i}"\n}}\n')
def switchfun(name,adapter=False):
 return 'static function class<Projectile> '+name+'(int I)\n{\n    switch(I)\n    {\n'+''.join(f'        case {i}:return class\'{"P_" if adapter else v["pkg"]+"."}{v["name"]}\';\n' for i,v in enumerate(items))+'    }\n    return None;\n}\n'
catalog='// SPDX-License-Identifier: GPL-3.0-only\nclass Catalog extends Object;\n'
catalog+=f'static function int Size() {{ return {len(items)}; }}\n'
catalog+=switchfun('Stock')+switchfun('Adapter',True)
catalog+='static function int Index(class<Projectile> C)\n{\n    local int I;\n    for(I=0;I<Size();I++) if(C==Adapter(I) || C==Stock(I)) return I;\n    return -1;\n}\n'
labels={'KFBloatVomit':'Bloat vomit','BossLAWProj':'Patriarch rocket','Nade':'Hand grenade','FlareRevolverProjectile':'Flare pistol round','FlameTendril':'Flamethrower flame','MedicNade':'Medic grenade','PipeBombProjectile':'Pipe bomb','CrossbuzzsawBlade':'Buzzsaw blade','CrossbowArrow':'Crossbow arrow','HealingProjectile':'Healing dart','SealSquealProjectile':'Seal Squeal harpoon','HuskFireProjectile':'Husk fireball'}
labels.update(dict(zip([v['name'] for v in items],[
 'AA12 pellet','Benelli pellet','Bile blower: alternate','Bile blower: primary','Boomstick pellet',
 'Patriarch rocket','Crossbow arrow','Buzzsaw blade','Fright Yard deck-gun shell','Incendiary grenade',
 'Flame spray','Flamethrower flame','Flare pistol round','Healing dart','Husk fireball','Halloween Husk fireball',
 'Husk gun: standard','Husk gun: strong','Husk gun: weak','Bloat vomit','Grenade fragment','Kriss healing dart',
 'KSG pellet','LAW rocket','LAW rocket: deathmatch variant','M203 grenade','M32 grenade','M79 grenade',
 'M7A3 healing dart','M99 bullet','Medic grenade','MP5 healing dart','MP7 healing dart','Hand grenade',
 'Nailgun nail','Pipe bomb','Pipe-bomb fragment','Seal Squeal harpoon','Seeker Six rocket','Seeker Six guided rocket',
 'Shotgun pellet','Steam grenade','Steam shotgun pellet','Legacy stun grenade','Trenchgun pellet','ZED gun round',
 'ZED MkII: primary','ZED MkII: secondary','Zombie shotgun pellet'])))
catalog+='static function string Options()\n{\n    return "-1;Stock attack"\n'+''.join(f'        $ ";{i};{labels.get(v["name"],re.sub(r"(?<=[a-z])(?=[A-Z])"," ",v["name"]))}"\n' for i,v in enumerate(items))+'        ;\n}\n'
catalog+='static function Preload()\n{\n'
for v in items:
 if any(re.search(r'static\s+function\s+PreloadAssets\s*\(',a['text'],re.I) for a in chain(v['name'].lower())):
  catalog+=f'    class\'{v["pkg"]}.{v["name"]}\'.static.PreloadAssets();\n    class\'P_{v["name"]}\'.static.PreloadAssets();\n'
catalog+='}\n'
catalog+='''static function MakeHarmless(Projectile P)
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
'''
(OUT/'Classes/Catalog.uc').write_text(catalog)
(OUT/'docs').mkdir(exist_ok=True)
(OUT/'docs/projectiles.json').write_text(json.dumps([{'id':i,'class':v['pkg']+'.'+v['name'],'parent':v['parent']} for i,v in enumerate(items)],indent=2)+'\n')
print('Generated',len(items),'projectile adapters and 16 behavior slots.')
