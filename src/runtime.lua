local overlay=false
local function release()
    owner=nil
    active,vehicle=false,nil
    visuals.finish()
end
function api.status() return visuals.status() end
function api.getDriver()
    if cfg.mode=='Classic' then return 'v' end
    local m=entries[cfg.id]
    if m and m.gender then return 'v' end
    return cfg.id
end
function api.list()
    local names={}
    for i,id in ipairs(order) do names[i]=id end
    return names
end
function api.onDriveEvent(e)
    if type(e)~='table' or e.v~=1 or e.controller~='independent' or
            type(e.trip)~='string' or type(e.vehicle)~='string' then return false end
    if e.kind=='start' then
        local p=Game.GetPlayer()
        local c=p and GetMountedVehicle(p)
        if not c or not c:IsPlayerDriver() or c:IsAutoDriveModeEnabled()
                or e.vehicle~=tostring(c:GetEntityID().hash) then return false end
        owner={vehicle=e.vehicle,trip=e.trip}
        return true
    end
    if owner and e.trip==owner.trip and e.vehicle==owner.vehicle and
            (e.kind=='stop' or e.kind=='arrival') then release();return true end
    return false
end
function api.configure(o)
    if type(o)~='table' or not available(entries[o.id],o.look or 'default')
            or not modes[o.mode] or type(o.camera)~='boolean' then return false end
    local p=Game.GetPlayer()
    local c=p and GetMountedVehicle(p)
    if c and (c:IsAutoDriveModeEnabled() or independent(c) or math.abs(c:GetCurrentSpeed())>.25) then
        return false
    end
    visuals.finish()
    local prior=cfg
    cfg={id=o.id,mode=o.mode,look=o.look or 'default',camera=o.camera}
    local ok,saved=pcall(savePrefs)
    if not ok or not saved then cfg=prior;note='Unable to save driver.json';return false end
    note=nil
    return true
end
local function update(dt)
    local g=Game.GetSystemRequestsHandler()
    if g:IsPreGame() then release();return end
    if g:IsGamePaused() then return end
    local p=Game.GetPlayer()
    local c=p and GetMountedVehicle(p)
    if not c or not c:IsPlayerDriver() then release();return end
    if owner and not independent(c) then release() end
    local driving=c:IsAutoDriveModeEnabled() or owner~=nil
    if not driving then release();return end
    if GetMod and GetMod('RoadPilot') then release();note='Remove legacy RoadPilot before use';return end
    local id=c:GetEntityID().hash
    if vehicle and vehicle~=id then release();return end
    active,vehicle=true,id
    visuals.tick(dt)
end
registerForEvent('onInit',function()
    pcall(restorePrefs)
    pcall(visuals.observeCamera)
    Observe('AutoDriveSystem','OnPlayerDetachedCallback',release)
end)
registerForEvent('onShutdown',release)
registerForEvent('onUpdate',function(dt)
    local ok,why=pcall(update,dt)
    if not ok then release();note=tostring(why) end
end)
registerForEvent('onOverlayOpen',function() overlay=true end)
registerForEvent('onOverlayClose',function() overlay=false end)
local function choice(options,value,dir)
    for i,v in ipairs(options) do if v==value then return options[(i-1+dir)%#options+1] end end
    return options[1]
end
local function apply(id,look,mode,cam)
    if not api.configure({id=id,look=look,mode=mode,camera=cam}) then
        note='Park and turn off driving before changing seats.'
    end
end
registerForEvent('onDraw',function()
    if not overlay then return end
    if ImGui.Begin("Who's Driving?") then
        local model=entries[cfg.id]
        ImGui.Text('Driver   '..(model and model.label or 'Missing pack'))
        if ImGui.Button('Previous') then apply(choice(order,cfg.id,-1),'default',cfg.mode,cfg.camera) end
        ImGui.SameLine()
        if ImGui.Button('Next driver') then apply(choice(order,cfg.id,1),'default',cfg.mode,cfg.camera) end
        if model and #model.looks>1 and ImGui.Button('Appearance   '..cfg.look) then
            apply(cfg.id,choice(model.looks,cfg.look,1),cfg.mode,cfg.camera)
        end
        ImGui.Separator()
        ImGui.Text('Seats   '..({Duo='Driver & V',Solo='Driver only',Classic='Classic'})[cfg.mode])
        for i,mode in ipairs({'Duo','Solo','Classic'}) do
            if i>1 then ImGui.SameLine() end
            if ImGui.Button(mode=='Duo' and 'Driver & V' or mode) then apply(cfg.id,cfg.look,mode,cfg.camera) end
        end
        if ImGui.Button('Passenger camera   '..(cfg.camera and 'On' or 'Off')) then
            apply(cfg.id,cfg.look,cfg.mode,not cfg.camera)
        end
        ImGui.Text('Park to change settings. Use the normal AutoDrive control.')
        if model and model.gender then ImGui.Text('Choose the matching V body. V rides solo.') end
        if note then ImGui.TextWrapped(note) end
    end
    ImGui.End()
end)
return api
