// SPDX-License-Identifier: GPL-3.0-only
class Binding extends Info;
var Manager Host;
var KFMonster Zed;
var int Selected[4];
var byte LastDecision[4];
var float NextAllowed[4],LastCallback[4];
var Volley Running[4];
function Timer()
{
    local int I;
    if(Zed!=None && !Zed.bDeleteMe) return;
    for(I=0;I<4;I++) if(Running[I]!=None) Running[I].Destroy();
    Destroy();
}
defaultproperties
{
    Selected(0)=-1
    Selected(1)=-1
    Selected(2)=-1
    Selected(3)=-1
    LastCallback(0)=-100
    LastCallback(1)=-100
    LastCallback(2)=-100
    LastCallback(3)=-100
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
}
