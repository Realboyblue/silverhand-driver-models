-- Visual presentation only. The player remains the sole mounted driver.
local visuals={}
do
    local ride,blocked
    local tag='SilverhandDriverModelsStandIn'
    local driver,passenger='seat_front_left','seat_front_right'
    local function mesh(x)
        return x:GetClassName().value:find('Mesh',1,true) and x.TemporaryHide
    end

    local function near(a,b)
        return math.abs(a.x-b.x)+math.abs(a.y-b.y)+math.abs(a.z-b.z)<.001
    end

    local function restoreCamera(s)
        local cam=s.camera
        if not cam then return end
        if IsDefined(cam) and cam:GetEntity() and s.applied and near(cam:GetLocalPosition(),s.applied) then
            cam:SetLocalPosition(s.original)
        end
        s.camera,s.original,s.applied=nil,nil,nil
    end

    local function undo(x)
        if IsDefined(x) and x:GetEntity() then x:TemporaryHide(false) end
    end

    local function restorePlayer(s)
        local ok=pcall(restoreCamera,s)
        for key,x in pairs(s.edits) do
            if pcall(undo,x) then s.edits[key]=nil end
        end
        s.view=nil
        return ok and next(s.edits)==nil
    end

    local function remove(actor)
        local sys=Game.GetDynamicEntitySystem()
        -- Entity numbers can be reused on load. Never delete by number alone.
        if sys:IsManaged(actor.id) and sys:IsTagged(actor.id,tag) then
            assert(sys:DeleteEntity(actor.id),'remove stand-in')
        end
    end

    function visuals.clear()
        if not ride then return end
        local s=ride
        s.closing=true
        local clean=restorePlayer(s)
        for i=#s.actors,1,-1 do
            if pcall(remove,s.actors[i]) then table.remove(s.actors,i) end
        end
        if clean and #s.actors==0 then ride=nil end
    end

    -- The original quest record has a quest nameplate even with its HUD
    -- collider disabled. Only the non-persistent copy gets a disabled plate.
    local function driverRecord(model)
        local key='Character.SilverhandDriverModels_'..model.id
        if not TweakDB:GetRecord(key) then
            assert(TweakDB:CloneRecord(key,model.record),'driver record')
        end
        if TweakDB:GetRecord(key):UiNameplate():Enabled() then
            assert(TweakDB:SetFlat(key..'.uiNameplate',TweakDBID.new('UINameplate.Disabled')),'nameplate')
        end
        return key
    end

    local function slot(x,name)
        if not x then return end
        local ok,t=x:GetSlotTransform(name)
        if ok then return WorldPosition.ToVector4(t.Position),t.Orientation end
    end

    local function request(s,car,record,seat)
        local pos,orientation=slot(car:FindComponentByName('OccupantSlots'),seat)
        local spec=DynamicEntitySpec.new()
        spec.recordID=TweakDBID.new(record)
        spec.spawnInView=true
        spec.persistSpawn=false
        spec.persistState=false
        spec.tags={CName.new(tag)}
        -- Keep the unposed spawn outside the follow-camera sweep until
        -- we can suppress its meshes and colliders on attachment.
        assert(pos,'missing seat')
        spec.position=Vector4.new(pos.x,pos.y,pos.z-5,1)
        spec.orientation=orientation
        local id=Game.GetDynamicEntitySystem():CreateEntity(spec)
        assert(id and id.hash~=0,'create stand-in')
        table.insert(s.actors,{id=id,seat=seat,model=seat==driver and s.model or nil})
    end

    local function inverse(q) return Quaternion.new(-q.i,-q.j,-q.k,q.r) end
    local function mul(a,b)
        return Quaternion.new(
            a.r*b.i+a.i*b.r+a.j*b.k-a.k*b.j,
            a.r*b.j-a.i*b.k+a.j*b.r+a.k*b.i,
            a.r*b.k+a.i*b.j-a.j*b.i+a.k*b.r,
            a.r*b.r-a.i*b.i-a.j*b.j-a.k*b.k)
    end
    local function rotate(q,v)
        local r=mul(mul(q,Quaternion.new(v.x,v.y,v.z,0)),inverse(q))
        return Vector3.new(r.i,r.j,r.k)
    end
    local function relative(a,b,q)
        return rotate(inverse(q),Vector3.new(a.x-b.x,a.y-b.y,a.z-b.z))
    end
    local function distance2(a,b)
        local x,y,z=a.x-b.x,a.y-b.y,a.z-b.z
        return x*x+y*y+z*z
    end

    -- The item slots can report equipped several frames before the outfit
    -- reaches the puppet. Compare visible layers, allowing FPP/TPP variants
    -- and the generated numbers at the end of component names to differ.
    local function layer(n)
        if not n:find('shadow',1,true) and not n:find('fpp',1,true) then
            return n:match('^([tls][1-9])_') or n:match('^(hh)_') or n:match('^(h1)_')
        end
    end
    local function wardrobe(p)
        local layers={}
        for _,x in ipairs(p:GetComponents()) do
            if mesh(x) and x:IsEnabled() then
                local key=layer(x:GetName().value)
                if key then layers[key]=true end
            end
        end
        return layers
    end

    -- Workspot attachment precedes the standing-to-seated blend. Keep V
    -- visible until BOTH visual roots, hips and streamed outfits settle.
    local function stage(actor,o)
        local count,head,body=0,false,false
        -- Quest puppets can use a named head and a clothed torso in
        -- place of the basehead and t0 meshes on Johnny and both Vs.
        local npc=actor.model and not actor.model.gender and actor.model.id~='johnny'
        local layers={}
        for _,x in ipairs(o:GetComponents()) do
            if mesh(x) and x:IsEnabled() then
                x:TemporaryHide(true)
                count=count+1
                local n=x:GetName().value
                local key=layer(n)
                if key then layers[key]=true end
                head=head or n:find('basehead',1,true)
                body=body or n:match('^t0_')
                if npc and not n:find('shadow',1,true) then
                    head=head or n:match('^h0_')
                    body=body or n:match('^t[12]_')
                end
            end
        end
        if count~=actor.count then actor.still,actor.ready=0,false end
        actor.count=count
        actor.waiting=not head and 'head mesh' or not body and 'torso mesh' or nil
        actor.loaded=head and body
        if actor.expected then
            for key in pairs(actor.expected) do
                if not layers[key] then actor.loaded=false; actor.waiting='V outfit' end
            end
        end
        if not actor.loaded then actor.ready=false end
    end

    -- Use the rig's wrist-to-effector transforms. Cache values only, never
    -- keep a graph, entity or animation node alive across a save load.
    local function armChains(root)
        local nodes=ResourceHelper.GetReferenceResource(root,'graph').nodesToInit
        for i=#nodes,1,-1 do
            local node=nodes[i]
            if node:GetClassName().value=='animAnimNode_GenerateIkAnimFeatureData' then
                local pair={}
                for _,chain in ipairs(node.ikChainSettings) do
                    local side=chain.chainName.value:match('^ik(%a+)Arm$')
                    if side then
                        pair[side]={pos=chain.ikEndPointOffset,rot=chain.ikEndRotationOffset}
                    end
                end
                if pair.Left and pair.Right then return pair end
            end
        end
        error('missing hand IK chains')
    end

    -- The car and bike workspots provide a neutral grip, but neither
    -- consumes the player's steering input. Bind the native IK solver to
    -- the same animated slot as the wheel or handlebars, once per ride.
    local function bindHands(actor,o,car)
        local slots=car:FindComponentByName('vehicle_slots')
        local hub,orientation=slot(slots,'steering_wheel')
        assert(hub,'missing steering slot')
        local base=car:GetWorldOrientation()
        -- Keep the column's fixed pitch about local X. Removing the swing
        -- about the steering axis also handles activation during a turn.
        local q=mul(inverse(base),orientation)
        local d=math.sqrt(q.r*q.r+q.i*q.i)
        assert(d>.5,'steering axis')
        local neutral=mul(base,Quaternion.new(q.i/d,0,0,q.r/d))
        for side,chain in pairs(armChains(actor.root)) do
            local hand,wrist=slot(actor.bones,side..'Hand')
            local grip=relative(hand,hub,neutral)
            local rotation=mul(mul(inverse(neutral),wrist),chain.rot)
            local offset=rotate(rotation,chain.pos)
            local point=Vector3.new(grip.x+offset.x,grip.y+offset.y,grip.z+offset.z)
            local e=NewObject('entIKTargetAddEvent')
            local req=e.request
            req.weightPosition,req.weightOrientation=1,1
            req.transitionIn,req.transitionOut=0,0
            req.priority=1
            e.request=req
            e.bodyPart=CName.new('ik'..side..'Arm')
            e.targetPositionProvider=assert(entIPositionProvider.CreateSlotPositionProvider(
                car,'steering_wheel',point),'grip position')
            e.orientationProvider=assert(entIOrientationProvider.CreateEntityOrientationProvider(
                slots,'steering_wheel',car,rotation),'grip orientation')
            -- These requests are owned by the temporary puppet, never V.
            o:QueueEvent(e)
        end
    end

    local function disableCollision(o)
        o:DisableCollision()
        for _,x in ipairs(o:GetComponents()) do
            if x:GetClassName().value:find('ColliderComponent',1,true) then x:Toggle(false) end
        end
    end

    local function seated(actor,car)
        local sys=Game.GetDynamicEntitySystem()
        local o=sys:GetEntity(actor.id)
        if not o or not o:IsAttached() then
            assert(not actor.ready,'stand-in detached')
            return
        end
        assert(sys:IsTagged(actor.id,tag),'foreign actor')
        if actor.model and cfg.look~='default' then
            if not actor.changing then
                o:ScheduleAppearanceChange(CName.new(cfg.look))
                actor.changing=true
            end
            actor.changed=o:GetCurrentAppearanceName().value==cfg.look
        end
        if not actor.revealed then stage(actor,o) end
        local w=Game.GetWorkspotSystem()
        if not actor.started then
            disableCollision(o)
            o:SetDisableRagdoll(true,true)
            for _,name in ipairs({'Trigger Activator','Interaction','NameplateCollider','scanning'}) do
                local x=o:FindComponentByName(name)
                if x then x:Toggle(false) end
            end
            -- Play the seat animation only. The mounting facility still has
            -- exactly the original occupants and the original driver.
            local slot=CName.new(actor.seat)
            local vars=Game['VehicleComponent::SetAnimsetOverrideForPassenger;GameObjectEntityIDCNameFloat'](
                o,car:GetEntityID(),slot,1)
            assert(w:MountToVehicle(car,o,0,0,'OccupantSlots',slot,{},CName.new('None'),vars),'seat pose')
            actor.started=true
            return
        end
        if not w:IsInVehicleWorkspot(car,o,actor.seat) then
            assert(not actor.ready,'seat lost')
            return
        end
        if not actor.root then
            actor.root=assert(o:FindComponentByName('root'),'missing rig')
            -- Some workspots re-enable query colliders during attachment.
            -- Keep the stand-ins out of follow-camera and targeting traces.
            disableCollision(o)
        end
        local pos,orientation=slot(car:FindComponentByName('OccupantSlots'),actor.seat)
        assert(pos,'seat lost')
        actor.root:SetLocalOrientation(mul(inverse(o:GetWorldOrientation()),orientation))
        if actor.model then
            local delta=actor.model.offset
            if delta.x~=0 or delta.y~=0 or delta.z~=0 then
                if not actor.localPos then
                    local v=actor.root:GetLocalPosition()
                    actor.localPos=Vector4.new(v.x+delta.x,v.y+delta.y,v.z+delta.z,v.w)
                end
                actor.root:SetLocalPosition(actor.localPos)
            end
        end
        if not actor.ready then
            actor.bones=o:FindComponentByName('Item_Attachment_Slot')
            local hips=slot(actor.bones,'Hips')
            local localHips=hips and relative(hips,pos,orientation)
            if actor.loaded and actor.changed~=false and localHips and math.abs(localHips.z)<.35 and actor.hips
                and distance2(actor.hips,localHips)<.0001
                and distance2(actor.root:GetLocalToWorld().W,pos)<(actor.localPos and .025 or .01) then
                actor.still=actor.still+1
            else actor.still=0 end
            actor.hips=localHips
            actor.ready=actor.still>=3
        end
        return o
    end

    -- Sample the actual seat separation, including staggered seats. The FPP
    -- transform is relative to the rotating head, so reproject every frame.
    local function seatOffset(car)
        local slots=car:FindComponentByName('OccupantSlots')
        if not slots then return end
        local l,a=slots:GetSlotTransform(driver)
        local r,b=slots:GetSlotTransform(passenger)
        if not l or not r then return end
        local x,y=WorldPosition.ToVector4(a.Position),WorldPosition.ToVector4(b.Position)
        local u,v,w=y.x-x.x,y.y-x.y,y.z-x.z
        local d=u*u+v*v+w*w
        if d<.25 or d>2.25 then return end
        return {x=u,y=v,z=w}
    end

    local function passengerView(s,p,car)
        local cam=p:GetFPPCameraComponent()
        local offset=seatOffset(car)
        if not cam or not offset then return false end
        local pos=cam:GetLocalPosition()
        if not s.camera then
            s.camera,s.original=cam,pos
        elseif not near(pos,s.applied) then
            -- Another camera provider took control. Leave its position intact.
            return false
        end
        local axes=cam:GetLocalToWorld()
        local function dot(axis)
            return axis.x*offset.x+axis.y*offset.y+axis.z*offset.z
        end
        local a=s.original
        local target=Vector4.new(a.x+dot(axes.X),a.y+dot(axes.Y),a.z+dot(axes.Z),a.w)
        s.applied=target
        cam:SetLocalPosition(target)
        return true
    end

    -- Select the installed opaque materials on the temporary driver. The
    -- original scene materials fade as the camera approaches the hands.
    local function prepare(s,j,kind)
        if s.model.id=='johnny' then
            local arm,body
            for _,x in ipairs(j:GetComponents()) do
                local n=x:GetName().value
                if n:find('ma_arms__silverhand',1,true) then arm=x end
                if n:match('^t0_%d+_ma_body__silverhand%d*$') then body=x end
            end
            if not arm or not body then return end
            assert(arm:ChangeAppearance('default',true) and body:ChangeAppearance('default',true),'driver material')
        end
        if kind==gamedataVehicleType.Bike then
            -- A workspot-only rider doesn't receive the mounted character's
            -- speed feature. The native graph uses it to lift/lower the feet.
            local setup=NewObject('animAnimFeature_VehiclePassengerAnimSetup')
            setup.enableAdditiveAnim=true
            setup.additiveScale=1
            j:GetAnimationControllerComponent():ApplyFeature('VehiclePassengerSetup',setup)
            s.motion=NewObject('animAnimFeature_VehiclePassenger')
            s.motion.isCar=false
        end
        return true
    end

    -- The mesh update lags the start of the outward camera blend. Observe
    -- the game's request without intercepting the action or changing views.
    function visuals.observeCamera()
        if not ObserveBefore then return end
        ObserveBefore('VehicleTransition','RequestToggleVehicleCamera',function()
            local s=ride
            if s and s.motion and s.view=='driver' and not s.closing then
                s.outward,s.refresh=.3,0
            end
        end)
    end

    local function showActors(s,j,v,view)
        for _,x in ipairs(j:GetComponents()) do
            if mesh(x) and x:IsEnabled() then
                local n=x:GetName().value
                local head=n:match('^h') or n:find('neck__',1,true)
                if not s.motion and n:find('vest__',1,true) then head=true end
                x:TemporaryHide(view=='driver' and not s.outward and head~=nil)
            end
        end
        if v then
            for _,x in ipairs(v:GetComponents()) do
                if mesh(x) and x:IsEnabled() then x:TemporaryHide(view=='passenger') end
            end
        end
    end

    local function present(s,p,j,v,view)
        showActors(s,j,v,view)
        -- Reacquire components when the player switches between FPP and TPP.
        -- V's own mesh resources, outfits and rig are never replaced.
        for _,x in ipairs(p:GetComponents()) do
            if mesh(x) and x:IsEnabled() and x:GetName().value~='q_blood_mesh_decal' then
                s.edits[tostring(x.id)..x:GetName().value]=x
                x:TemporaryHide(true)
            end
        end
        s.view=view
    end

    local function step(dt)
        if ride and ride.closing then visuals.clear();return end
        local mode=cfg.mode
        if not active or mode=='Classic' then
            blocked=nil
            visuals.clear()
            return
        end
        if blocked==true or blocked==mode then return end
        if ride and (ride.mode~=mode or ride.vehicle~=vehicle) then visuals.clear();return end
        local p=Game.GetPlayer()
        local car=p and GetMountedVehicle(p)
        local kind=car and car:GetVehicleType()
        if not car or car:GetEntityID().hash~=vehicle or not car:IsPlayerDriver()
            or not (car:IsAutoDriveModeEnabled() or independent(car))
            or (kind~=gamedataVehicleType.Car and kind~=gamedataVehicleType.Bike)
            or p:IsInCombat() or p:PSIsInDriverCombat() or p:IsReplacer() or not eligible(p,car)
            or car:GetSlotIdForMountedObject(p).value~=driver
            or not Game.GetWorkspotSystem():IsInVehicleWorkspot(car,p,driver) then
            visuals.clear()
            return
        end
        local mounts=Game.GetMountingFacility():GetMountingInfoMultipleWithObjects(nil,car)
        if #mounts~=1 or mounts[1].childId.hash~=p:GetEntityID().hash then
            visuals.clear()
            return
        end
        if not ride then
            local model=entries[cfg.id]
            assert(available(model,cfg.look),'driver pack or appearance unavailable')
            assert(kind==gamedataVehicleType.Bike and model.bike or kind==gamedataVehicleType.Car and model.car,'unsupported vehicle')
            assert(not model.gender or model.gender==p:GetResolvedGenderName().value,'choose your matching V body')
            local s={actors={},edits={},mode=mode,vehicle=vehicle,wait=0,model=model}
            ride=s
            request(s,car,driverRecord(model),driver)
            if model.gender then s.actors[1].expected=wardrobe(p) end
            if kind==gamedataVehicleType.Car and mode=='Duo' and not model.gender
                and Game['VehicleComponent::HasSlot;GameInstanceVehicleObjectCName'](
                car,CName.new(passenger)) then
                local gender=p:GetResolvedGenderName().value
                if gender=='Male' or gender=='Female' then
                    request(s,car,'Character.TPP_Player_Cutscene_'..gender,passenger)
                    s.actors[2].expected=wardrobe(p)
                end
            end
            return
        end
        local s=ride
        local j=seated(s.actors[1],car)
        local v=s.actors[2] and seated(s.actors[2],car)
        if j and not s.prepared then s.prepared=prepare(s,j,kind) end
        if s.motion and j then
            s.motion.speed=car:GetCurrentSpeed()
            j:GetAnimationControllerComponent():ApplyFeature('VehiclePassenger',s.motion)
        end
        if not s.prepared or not s.actors[1].ready or (s.actors[2] and not s.actors[2].ready) then
            s.wait=s.wait+dt
            if s.wait>=3 then
                local pending=not s.actors[1].ready and s.actors[1] or s.actors[2] or s.actors[1]
                local reason=pending.waiting or (pending.changed==false and 'appearance')
                    or (not pending.started and 'attachment') or (not pending.root and 'seat')
                    or (not pending.hips and 'hip joint') or (not pending.ready and 'seated pose') or 'material'
                error(pending.seat..' missing '..reason)
            end
            return
        end
        if not s.bound then
            bindHands(s.actors[1],j,car)
            s.bound=true
            return
        end
        local view=car:GetCameraManager():IsTPPActive() and 'external' or 'driver'
        if s.outward then
            s.outward=s.outward-dt
            if view=='external' or s.outward<=0 then s.outward,s.refresh=nil,0 end
        end
        -- The bike reports FPP while the camera is still behind the rider.
        -- Keep the full rider visible through the approach. Read only.
        if s.motion and view=='driver' and s.view=='external' then
            local tr=Transform.new()
            s.inward=(s.inward or 0)+dt
            if s.inward<.75 and Game.GetCameraSystem():GetActiveCameraWorldTransform(tr)
                and distance2(tr.position,p:GetFPPCameraComponent():GetLocalToWorld().W)>.25^2 then
                return
            end
        end
        s.inward=nil
        if view=='driver' and v and cfg.camera and not s.skipCamera then view='passenger' end
        if not s.actors[1].revealed then
            for _,actor in ipairs(s.actors) do actor.revealed=true end
            -- A hidden TPP puppet needs a render update before its first
            -- visible frame. Avoid an empty saddle while it becomes visible.
            if view=='external' then showActors(s,j,v,view);return end
        end
        if s.view and s.view~=view then assert(restorePlayer(s),'view restore') end
        if view=='passenger' and not passengerView(s,p,car) then
            s.skipCamera=true
            assert(restorePlayer(s),'camera restore')
            view='driver'
        end
        -- Clothing and arm components can stream in several frames after a
        -- camera change. Cover that transition, then check at low frequency.
        if not s.view then s.refresh,s.interval=0,.05 end
        s.refresh=s.refresh-dt
        if s.refresh<=0 then
            present(s,p,j,v,view)
            s.refresh=s.interval
            s.interval=math.min(1,s.interval*2)
        end
    end

    function visuals.status()
        local s=ride
        return {active=active,selected=cfg.id,mode=cfg.mode,vehicle=vehicle and tostring(vehicle),
                appearance=cfg.look,camera=cfg.camera,presented=s and s.view~=nil and not s.closing or false,
                view=s and s.view or 'classic',actors=s and #s.actors or 0,
                ik=s and s.bound==true or false,problem=note}
    end
    function visuals.finish()
        blocked=nil
        visuals.clear()
    end

    function visuals.tick(dt)
        local ok,reason=pcall(step,dt)
        if not ok then
            blocked=ride and ride.mode or true
            visuals.clear()
            note=tostring(reason)
            print('[SilverhandDriverModels] Classic fallback '..note)
        end
    end
end
