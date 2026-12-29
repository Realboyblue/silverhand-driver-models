-- Who's Driving?  Actor references only. No character data is stored here.
local api={version=1}
local entries,order={},{}
local modes={Classic=true,Duo=true,Solo=true}
local cfg={id='johnny',mode='Duo',camera=true,look='default'}
local function ref(x) return type(x)=='string' and #x<=128 and x:match('^[%w_%.%-]+$') end
local function define(r,internal)
    if type(r)~='table' or r.v~=1 or not ref(r.id) or not r.id:match('^[a-z][a-z0-9_]*$')
        or #r.id>36 or entries[r.id] or r.id=='v' or type(r.label)~='string' or #r.label>60
        or not ref(r.record) or not r.record:match('^Character%.[%w_]+$')
        or not ({man_base=1,woman_base=1,man_big=1})[r.rig]
        or not (r.car==true or r.bike==true) then return false end
    local def={id=r.id,label=r.label,record=r.record,rig=r.rig,car=r.car==true,bike=r.bike==true,
        gender=internal and r.gender or nil,looks={'default'},offset={}}
    for _,axis in ipairs({'x','y','z'}) do
        local n=r.offset and r.offset[axis] or 0
        if type(n)~='number' or not (math.abs(n)<=.08) then return false end
        def.offset[axis]=n
    end
    for _,a in ipairs(r.appearances or {}) do
        if not ref(a) or a=='default' or #def.looks>=24 then return false end
        table.insert(def.looks,a)
    end
    entries[r.id]=def
    table.insert(order,r.id)
    return true
end
function api.registerDriver(record)
    local ok,result=pcall(define,record,false)
    return ok and result==true
end
for _,d in ipairs({
    {'johnny','Johnny Silverhand','q115_suicide_johnny','man_base',true},
    {'v_m','V (masculine body)','TPP_Player_Cutscene_Male','man_base',true,'Male'},
    {'v_f','V (feminine body)','TPP_Player_Cutscene_Female','woman_base',true,'Female'},
    {'judy','Judy Alvarez','Judy','woman_base',true},
    {'panam','Panam Palmer','Panam','woman_base',true},
    {'viktor','Viktor Vektor','Victor_Vector','man_base',true},
    {'jackie','Jackie Welles (large rig)','Jackie','man_big',false}
}) do
    assert(define({v=1,id=d[1],label=d[2],record='Character.'..d[3],rig=d[4],car=true,bike=d[5],gender=d[6]},true))
end
local function available(m,look)
    if m then for _,v in ipairs(m.looks) do if v==look then return true end end end
end
local function restorePrefs()
    local f=io.open('driver.json','r')
    if not f then return end
    local text=f:read(4096)
    f:close()
    if not text then return end
    local ok,c=pcall(json.decode,text)
    if ok and type(c)=='table' and ref(c.id) and modes[c.mode] and type(c.camera)=='boolean' and ref(c.look) then
        cfg={id=c.id,mode=c.mode,camera=c.camera,look=c.look}
    end
end
local function savePrefs()
    local f=assert(io.open('driver.json','w'))
    local ok=f:write(json.encode(cfg))
    return f:close() and ok~=nil
end
local owner
local function independent(car)
    if not owner or owner.vehicle~=tostring(car:GetEntityID().hash) then return false end
    local controller=GetMod and GetMod('SilverhandAutopilot')
    return controller and controller.isDriving and controller.isDriving(owner.vehicle)==true
end
local function eligible(p,car)
    if p:IsPhoneCallActive() or PlayerPuppet.GetSceneTier(p)~=1 or car:IsPerformingSceneAnimation()
        or car:IsInQuestOrScenePhysicsState() then return false end
    local def=GetAllBlackboardDefs().UIInteractions
    local hubs=FromVariant(Game.GetBlackboardSystem():Get(def):GetVariant(def.DialogChoiceHubs))
    return hubs and #hubs.choiceHubs==0
end
local active,vehicle=false,nil
local note
