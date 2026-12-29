-- Exercise the actual private overlay, including the registered lifecycle.
local src=assert(io.open(os.getenv('FULL'))):read('*a'):gsub('(0x%x+)ULL','%1')
local reds=assert(io.open(os.getenv('REDS'))):read('*a')
assert(reds:find('visualMode: RoadPilotVisualMode = RoadPilotVisualMode.Classic;',1,true))
assert(reds:find('startFullSend: Bool = false;',1,true))
local events,toggle={},nil
function registerForEvent(name,fn) events[name]=fn end
function registerHotkey(key,_,fn) if key=='RoadPilotAggression' then toggle=fn end end
local prefs={passengerCamera=true,startFullSend=false,johnny=true,visualMode={value='Classic'}}
function NewObject(name)
    if name=='RoadPilotPreferences' then return prefs end
    if name=='entIKTargetAddEvent' then return {request={}} end
    assert(name=='animAnimFeature_VehiclePassenger' or name=='animAnimFeature_VehiclePassengerAnimSetup')
    return {}
end
ModSettings={RegisterListenerToClass=function(obj) obj.startFullSend=true end,
    UnregisterListenerToClass=function() end}
SimpleMessageType={Autodrive=1}
local function yes() return true end
local function no() return false end
local function id(a) return a end
local function name(a) return {value=a} end
CName={new=id}
TweakDBID={new=id}
Vector4={new=function(x,y,z,w) return {x=x,y=y,z=z,w=w} end}
WorldPosition={ToVector4=id}
Quaternion={new=function(i,j,k,r) return {i=i,j=j,k=k,r=r} end}
ResRef={GetHash=id}
DynamicEntitySpec={new=function() return {} end}
gamedataVehicleType={Car='car',Bike='bike'}
IsDefined=yes
local forceFail,rejectOnce,angle,speed,record
local function part(n)
    local x={meshResource={path=n},meshAppearance='original',chunkMask=123,
        GetEntity=yes,GetName=function() return name(n) end,IsEnabled=yes,
        GetClassName=function() return name('entSkinnedMeshComponent') end}
    function x:ChangeAppearance(material)
        assert(n:find('silverhand') and material=='default')
        if n==forceFail then forceFail=nil;error('failed material change') end
        return true
    end
    function x:TemporaryHide(hidden)
        if not hidden and n==rejectOnce then rejectOnce=nil;error('retry restore') end
        self.hidden=hidden
    end
    return x
end
local left,right,head=part('left_arm'),part('right_arm'),part('hair')
local t1,t2=part('a0_001_pwa_base_hq__full'),part('a0_001_pwa_base_hq__full22')
local p={IsInCombat=no,IsReplacer=no,PSIsInDriverCombat=no,SetWarningMessage=function() end,
    GetEntityID=function() return {hash=1} end,GetResolvedGenderName=function() return name('Female') end,
    GetComponents=function() return {left,right,head,t1,t2} end}
local car={IsPlayerDriver=yes,IsAutoDriveModeEnabled=yes,GetVehicleType=function() return 'car' end,
    GetSlotIdForMountedObject=function() return name('seat_front_left') end,
    GetCameraManager=id,IsTPPActive=no,GetEntityID=function() return {hash=2} end,
    GetWorldPosition=function() return {x=5,y=6,z=10} end,GetWorldOrientation=function() return {} end}
local clone,hiddenPlate=false,false
local driverName='Character.RoadPilotVisualDriver093'
TweakDB={
    GetRecord=function(_,id)
        assert(id==driverName)
        if clone then return {UiNameplate=function() return {Enabled=function() return not hiddenPlate end} end} end
    end,
    CloneRecord=function(_,to,from)
        assert(to==driverName and from=='Character.q115_suicide_johnny')
        clone=true;return true
    end,
    SetFlat=function(_,path,v)
        assert(path==driverName..'.uiNameplate' and v=='UINameplate.Disabled')
        hiddenPlate=true;return true
    end}
Vector3={new=Vector4.new}
local identity=Quaternion.new(0,0,0,1)
car.GetWorldOrientation=function() return identity end
local function point(x,y) return Vector4.new(x,y,0,1) end
local orig=point(.1,.05)
local cam={pos=orig,GetEntity=yes,GetLocalPosition=function(self) return self.pos end,
    SetLocalPosition=function(self,x) self.pos=x end,
    GetLocalToWorld=function() return {X=point(1,0),Y=point(0,1),Z=point(0,0)} end}
p.GetFPPCameraComponent=function() return cam end
local slots={GetSlotTransform=function(_,slot)
    return true,{Position=point(slot=='seat_front_left' and 0 or .9,0),Orientation=Quaternion.new(0,0,.6,.8)}
end}
local steering,standing=true,true
local wheel={GetSlotTransform=function(_,name)
    assert(name=='steering_wheel')
    return steering,{Position=point(0,.4),Orientation=Quaternion.new(0,.6,0,.8)}
end}
car.FindComponentByName=function(_,n)
    if n=='OccupantSlots' then return slots end
    if n=='vehicle_slots' then return wheel end
end
local chains={}
for _,side in ipairs({'Right','Left'}) do
    table.insert(chains,{chainName=name('ik'..side..'Arm'),ikEndRotationOffset=identity,ikEndPointOffset=point(0,.05)})
end
ResourceHelper={GetReferenceResource=function()
    return {nodesToInit={{GetClassName=function() return name('animAnimNode_GenerateIkAnimFeatureData') end,
            ikChainSettings=chains}}}
end}
entIPositionProvider={CreateSlotPositionProvider=function(c,n,v)
    assert(c==car and n=='steering_wheel' and math.abs(math.abs(v.x)-.2)<1e-6 and math.abs(v.y-.05)<1e-6)
    return v
end}
entIOrientationProvider={CreateEntityOrientationProvider=function(s,n,c,q)
    assert(s==wheel and n=='steering_wheel' and c==car and q.r==1)
    return q
end}
local requests=0
car.GetCurrentSpeed=function() return 18 end
local root={SetLocalOrientation=function(_,q) angle=q end}
local anim={ApplyFeature=function(_,k,f) if k=='VehiclePassenger' then speed=f.speed end end}
local seat,occupied,mounted=true,false,car
local sys,w,actors={}, {}, {}
local count,removed,ready=0,0,true
local arm='a0_001_ma_arms__silverhand_damaged0360'
local body='t0_001_ma_body__silverhand3462'
function sys:CreateEntity(spec)
    assert(spec.persistSpawn==false and spec.persistState==false)
    record=spec.recordID
    count=count+1
    local parts={part(arm),part(body),part('h0_000_ma_c__basehead')}
    local driver=record==driverName
    local pos=point(driver and 0 or .9,0)
    local bones={GetSlotTransform=function(_,n)
        local hip=Vector4.new(pos.x,0,standing and .95 or .05,1)
        return true,{Position=n=='Hips' and hip or point(n=='LeftHand' and -.2 or .2,.4),Orientation=identity}
    end}
    local rig=setmetatable({GetLocalToWorld=function() return {W=pos} end},{__index=root})
    local key={hash=count+10}
    actors[key]={tag=spec.tags[1],IsAttached=yes,DisableCollision=yes,SetDisableRagdoll=yes,
        FindComponentByName=function(_,n) if n=='root' then return rig elseif n=='Item_Attachment_Slot' then return bones end end,
        QueueEvent=function(_,e)
            assert(driver and hiddenPlate and parts[1].hidden and not standing)
            assert(e.request.priority==1 and e.request.weightOrientation==1 and e.request.weightPosition==1)
            assert(e.bodyPart=='ikLeftArm' or e.bodyPart=='ikRightArm')
            requests=requests+1
        end,
        GetAnimationControllerComponent=function() return anim end,
        GetWorldOrientation=function() return Quaternion.new(0,0,-.6,.8) end,
        GetComponents=function() return parts end}
    return key
end
function sys:GetEntity(key) if ready then return actors[key] end end
function sys:IsManaged(key) return actors[key]~=nil end
function sys:IsTagged(key,tag) return actors[key].tag==tag end
function sys:DeleteEntity(key) assert(actors[key]);actors[key]=nil;removed=removed+1;return true end
function sys:GetMountingInfoMultipleWithObjects()
    return {{childId={hash=1}},occupied and {childId={hash=4}} or nil}
end
function w:MountToVehicle(c,o,_,_,_,slot)
    assert(c==car and o~=p)
    o.seat=slot
    return true
end
function w:IsInVehicleWorkspot(c,o,s) return c==car and (o==p or o.seat==s) end
function GetMountedVehicle() return mounted end
Game={GetPlayer=function() return p end,GetWorkspotSystem=function() return w end,
    GetDynamicEntitySystem=function() return sys end,GetMountingFacility=function() return sys end,
    ['VehicleComponent::HasSlot;GameInstanceVehicleObjectCName']=function() return seat end,
    ['VehicleComponent::SetAnimsetOverrideForPassenger;GameObjectEntityIDCNameFloat']=function(o,_,slot,weight)
        assert(o~=p and weight==1)
        return {}
    end}
local initialize=assert(load(src..[[
settings()
visuals.observeCamera()
local safe=true
canSpeak=function() return safe end
hush=function() end
restore=function() end
endTrip=function() end
roads.reset=function() end
active,vehicle,handback,reached=true,2,0,0
return visuals.tick,journey,function(n) handback=n end,detach,function(v) safe=v end
]]))
local cameraRequest
function ObserveBefore(cls,fn,cb)
    assert(cls=='VehicleTransition' and fn=='RequestToggleVehicleCamera')
    cameraRequest=cb
end
local tick,j,handback,detachFn,scene=initialize()
assert(j.extreme);toggle();assert(not j.extreme and prefs.startFullSend)
prefs.startFullSend=false
toggle();assert(j.extreme and not prefs.startFullSend)
prefs.startFullSend=true
toggle();assert(not j.extreme and prefs.startFullSend)
local function run(n) for i=1,n or 10 do tick(.05) end end
local function clean()
    assert(not next(actors) and removed==count and cam.pos==orig)
    for _,x in ipairs({left,right,head,t1,t2}) do
        assert(not x.hidden and x.meshResource.path==x:GetName().value and x.meshAppearance=='original' and x.chunkMask==123)
    end
end
run();assert(count==0 and not j.extreme)
prefs.visualMode.value='JohnnyAndV';run()
assert(requests==0 and not head.hidden and cam.pos==orig)
for _,o in pairs(actors) do for _,x in ipairs(o:GetComponents()) do assert(x.hidden) end end
standing=false;run()
assert(requests==2)
assert(not j.extreme and count==2 and head.hidden and left.hidden and right.hidden)
assert(left.meshResource.path=='left_arm' and right.meshResource.path=='right_arm')
assert(record=='Character.TPP_Player_Cutscene_Female' and cam.pos.x==1)
assert(math.abs(angle.k-.96)<1e-5 and math.abs(angle.r-.28)<1e-5)
prefs.passengerCamera=false;run()
assert(cam.pos==orig and count==2 and removed==0)
prefs.passengerCamera=true;run()
assert(cam.pos.x==1 and count==2 and removed==0)
cam.GetLocalToWorld=function() return {X=point(0,1),Y=point(-1,0),Z=point(0,0)} end
run();assert(cam.pos.x==orig.x and math.abs(cam.pos.y+.85)<1e-6)
car.IsTPPActive=yes;run()
assert(t1.hidden and t2.hidden and left.hidden and cam.pos==orig)
rejectOnce='left_arm'
handback(.5);run();clean();handback(0)
car.IsTPPActive=no
car.GetVehicleType=function() return 'bike' end
local cameraAxes=cam.GetLocalToWorld
for _,mode in ipairs({'JohnnyAndV','JohnnySolo'}) do
    prefs.visualMode.value=mode
    run()
    assert(count-removed==1 and head.hidden and left.hidden and speed==18 and cam.pos==orig)
    assert(record==driverName)
    local _,rider=next(actors)
    local face=rider:GetComponents()[3]
    assert(face.hidden)
    cameraRequest();run(1);assert(not face.hidden)
    run();assert(face.hidden) -- cancelled switch
    car.IsTPPActive=yes;run();assert(not face.hidden)
    local gap=4
    Transform={new=function() return {} end}
    Game.GetCameraSystem=function() return {GetActiveCameraWorldTransform=function(_,t)
        t.position=point(gap,0);return true end} end
    cam.GetLocalToWorld=function() return {W=point(0,0)} end
    car.IsTPPActive=no;run();assert(not face.hidden)
    gap=0;run();assert(face.hidden)
    speed=nil
    prefs.visualMode.value='Classic'
    run();clean()
end
cam.GetLocalToWorld=cameraAxes
car.GetVehicleType=function() return 'car' end
prefs.visualMode.value='JohnnyAndV'
seat=false;run();assert(count-removed==1)
occupied=true;run();clean();occupied=false
p.GetResolvedGenderName=function() return name('Male') end
seat=true;run();assert(count-removed==2 and record=='Character.TPP_Player_Cutscene_Male')
local external=point(.42,.02)
cam.pos=external;run()
assert(cam.pos==external)
cam.pos=orig
scene(false);run();clean();scene(true)
prefs.visualMode.value='JohnnySolo';run();assert(count-removed==1)
p.IsInCombat=yes;run();clean();p.IsInCombat=no
run();p.PSIsInDriverCombat=yes;run();clean();p.PSIsInDriverCombat=no
-- Controller retains the trip during some collision retries. The visual
-- layer must release when the native AutoDrive flag goes low.
run();car.IsAutoDriveModeEnabled=no;run();clean()
car.IsAutoDriveModeEnabled=yes
run();mounted=nil;run();clean();mounted=car
-- A replacement vehicle or another mod taking ownership must win.
run();left.meshResource.path='external';mounted=nil;run()
assert(left.meshResource.path=='external')
left.meshResource.path='left_arm';left.meshAppearance='original';left.chunkMask=123
mounted=car;clean()
run();local key,actor=next(actors);actor.tag='unrelated'
prefs.visualMode.value='Classic';run()
assert(actors[key]==actor)
actors[key]=nil;removed=removed+1
prefs.visualMode.value='JohnnySolo'
ready=false;run(68);clean();ready=true
prefs.visualMode.value='Classic';run()
forceFail=body;prefs.visualMode.value='JohnnySolo';run();clean()
local before=count;run();assert(count==before)
prefs.visualMode.value='Classic';run()
-- The wheel must exist and both arms must bind before we hide the player.
local sent=requests
steering=false;prefs.visualMode.value='JohnnySolo';run()
clean();assert(sent==requests)
steering=true;prefs.visualMode.value='Classic';run()
standing=true;prefs.visualMode.value='JohnnyAndV';run()
handback(.5);run();clean();assert(sent==requests)
handback(0);standing=false
-- A stable face and torso can precede the actual jacket and hair.
local jacket=part('t2_001_jacket2980')
local old=p.GetComponents
p.GetComponents=function() return {left,right,head,t1,t2,jacket,part('hh_012_wa__hair')} end
run()
local passenger
for _,o in pairs(actors) do
    if o.seat=='seat_front_right' then passenger=o:GetComponents() end
end
assert(passenger and not head.hidden and not jacket.hidden and cam.pos==orig and requests==sent)
table.insert(passenger,part('t2_001_jacket1320'))
run();assert(not head.hidden and requests==sent)
for _,x in ipairs(passenger) do assert(x.hidden) end
table.insert(passenger,part('hh_012_wa__hair'))
run();assert(head.hidden and jacket.hidden and requests==sent+2)
prefs.visualMode.value='Classic';run();clean();assert(not jacket.hidden)
p.GetComponents=old
prefs.visualMode.value='JohnnyAndV';run()
assert(count-removed==2)
detachFn();clean();events.onShutdown();clean()
assert(not j.extreme and prefs.startFullSend)
print('Visual modes, both body types, delayed outfits, arm IK, bike motion, seat rotation, cameras, takeover, exclusions, faults and detach passed')
