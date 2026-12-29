-- Street Fighter 6 | Startup Fix v30 | Offline testing only
-- Replace previous SF6 texture scripts in reframework/autorun. Set Texture Quality
-- to Highest in SF6. This script does not detect the game mode.
-- At most one quality change per Lua load. Reloading autorun starts a new run.
-- No input, UI, post-apply reads, retries, reset handler or automatic restoration.
-- To return to normal, close SF6, remove this file and relaunch.
if _G.sf6_startup_fix_v30 then return end
local C,G,R,S="via.render.RenderConfig","app.GraphicsSettingsManager","via.render.Renderer","via.render.StreamingManager"
local Q=C..".Quality"
local TARGET,MIB=4,1048576
local POLL,STABLE,LIMIT=30,6,7200 -- UpdateBehavior ticks, stable samples, timeout ticks
local api,previous
local ticks,stable=0,0
local function method(t,n,rt,arg,instance)
    local d=sdk.find_type_definition(t)
    local m=d and d:get_method(n)
    assert(m and m:is_static()==(not instance) and m:get_num_params()==(arg and 1 or 0)
        and m:get_return_type():get_full_name()==rt,"Incompatible method: "..n)
    if arg then assert(m:get_param_types()[1]:get_full_name()==arg,"Incompatible argument: "..n) end
    return m
end
local function bind()
    if api then return end
    local names={[0]="LOWEST","LOW","STANDARD","HIGH","HIGHEST"}
    local seen={}
    for _,f in ipairs(sdk.find_type_definition(Q):get_fields()) do
        if f:is_static() then
            local i=f:get_data(nil)
            if names[i]==f:get_name() then seen[i]=true end
        end
    end
    for k=0,4 do assert(seen[k],"Unknown SF6 quality table") end
    api={
        loaded=method(G,"get_IsLoadedGraphicsSettings","System.Boolean",nil,true),
        preference=method(G,"get_TextureQuality",Q,nil,true),
        cfg=method(R,"get_RenderConfig",C),
        quality=method(C,"get_TextureQuality",Q,nil,true),
        set=method(C,"set_TextureQuality","System.Void",Q,true),
        row=method(C,"getStreamingVRAMSizeU64","System.UInt64",Q,true),
        budget=method(S,"get_UsableVRAMSize","System.UInt64"),
        bias=method(R,"get_TextureLoadLevelBias","System.UInt32")
    }
end
-- Never retain a game object across updates. Only the numeric identity is kept.
local function read()
    bind()
    local g=sdk.get_managed_singleton(G)
    if not g or api.loaded:call(g)~=true then return nil end
    local c=api.cfg:call(nil)
    if not c then return nil end
    local id=c:get_address()
    if not id or id==0 then return nil end
    local x={id=id,pref=api.preference:call(g),q=api.quality:call(c),
        budget=api.budget:call(nil),target=api.row:call(c,TARGET),bias=api.bias:call(nil)}
    for _,k in ipairs({"pref","q","budget","target","bias"}) do
        if type(x[k])~="number" or x[k]<0 then return nil end
    end
    if x.q>4 or x.q%1~=0 or x.pref>4 or x.target==0 then return nil end
    return x,c
end
local function same(x,y)
    return x and y and x.id==y.id and x.pref==y.pref and x.q==y.q and
        x.budget==y.budget and x.bias==y.bias and x.target==y.target
end
-- REFramework keeps the registered callback. Swap its entire task for an
-- empty function on completion. After that even the timer and guards are gone.
local function idle() end
local task
local function report(message)
    if log and log.info then log.info("[SF6 Startup Fix v30] "..message) end
end
local function stop(message)
    task=idle
    report(message)
end
local function startup()
    ticks=ticks+1
    if ticks>=LIMIT then return stop("Startup timeout. No change.") end
    if ticks%POLL~=0 then return end
    local x=read()
    if not x then stable=0;previous=nil;return end
    stable=same(x,previous) and (stable+1) or 1
    previous=x
    if stable<STABLE or x.pref~=TARGET or x.bias~=0 then return end
    if x.target~=2048*MIB then return stop("Unexpected Highest budget. No change.") end
    if x.q==TARGET then return stop("Already at quality 4. No change.") end
    if x.budget>=x.target then return stop("Budget already at or above target. No change.") end
    if _G.sf6_startup_fix_v29 or _G.sf6_dokufix_v28 or _G.sf6_trial_v25 then
        return stop("Older texture script detected. Run v30 alone.")
    end
    local current,c=read()
    if not same(current,x) then stable=0;previous=nil;return end
    -- Disarm before the sole setter call, including if it throws or re-enters.
    task=idle
    api.set:call(c,TARGET)
    report("Requested texture quality 4 once. No readback.")
end
task=function()
    local success,err=pcall(startup)
    if not success then stop("Stopped without retry. "..tostring(err)) end
end
re.on_pre_application_entry("UpdateBehavior",function() return task() end)
_G.sf6_startup_fix_v30=true
