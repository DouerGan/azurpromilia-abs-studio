-- ABS Studio 1.0.2 / local independent adaptation of Beauty 1.3.5
local mod = { manages_status = true }
local bridge = require('bridge')
local hotkey = require('hotkey')
local input = require('input')

local env,poll
local C=require('controls')
local L=require('locale');local T=L.t
local hud=require('hud')
local heroes,currentHeroId,lastSaveOk,lastReport,bodySource={},nil,nil,nil,nil
local mask
local values,shown=C.copy(),C.copy()
local dirty,delay,elapsed,locked=false,0,0,false
local cachedRoot,cachedRootId=nil,nil
local rootProbeElapsed=999
local lastNumsText,sentRevision=nil,nil
local sampleRevision=0
local uiTimer=0
local uiDirty=true
local hudOpen=false
local function parseHeroes(text)
 if type(text)~='string' then return false end
 if text=='' then return true end
 local parsed={};local native=text:match('^ABS([23678])|')
 if native then text=text:sub(6) end
 for row in text:gmatch('[^|\r\n]+') do
  local id,nums=row:match('^(%d+)=(.+)$');if not id or parsed[id] then return false end
  if nums:find(',,',1,true) or nums:sub(1,1)==',' or nums:sub(-1)==',' then return false end
  local a={};for v in nums:gmatch('[^,]+') do local n=tonumber(v);if not n or math.abs(n)>10000 then return false end;a[#a+1]=n end
  if native=='8' and #a~=#C.defs or native=='7' and #a~=120 or native=='6' and #a~=120 or native=='3' and #a~=65 or native=='2' and #a~=20 or not native and (#a<2 or #a>6) then return false end
  parsed[id]=(native=='3' or native=='6' or native=='7' or native=='8') and C.copy(a) or C.legacy(native and a or {[1]=a[1],[11]=a[2]})
 end
 if not next(parsed) then return false end;heroes=parsed;return true
end
local function serializeHeroes()
 local rows={};for id,v in pairs(heroes) do
  local a={};for i=1,#C.defs do a[i]=string.format('%.1f',v[i]) end
  rows[#rows+1]=id..'='..table.concat(a,',')
 end
 table.sort(rows);return 'ABS8|'..table.concat(rows,'|')
end
-- Send normalized numeric profiles once, then only the outgoing editor's
-- final target (never its still interpolating sample). Retry on bridge error.
local sync={}
local function queueProfile(id)
 local a={};for i,n in ipairs(heroes[id]) do a[i]=string.format('%.4f',n) end
 sync[id]='['..string.format('%q',id)..']={'..table.concat(a,',')..'}'
end
local function jsonEscape(s)
 return tostring(s):gsub('\\','\\\\'):gsub('"','\\"'):gsub('\r','\\r'):gsub('\n','\\n')
end
local function presetJson(values,includeZero)
 local a={'{"format":"abson","version":1,"parameters":{'};local first=true
 for i,key in ipairs(C.keys) do
  local v=C.limit(i,values[i] or 0)
  if includeZero or math.abs(v)>0.0001 then
   if not first then a[#a+1]=',' end;first=false
   a[#a+1]='"'..jsonEscape(key)..'":'..string.format('%.1f',v)
  end
 end
 a[#a+1]='}}';return table.concat(a)
end
local function presetApply(text,base)
 if type(text)~='string' then return nil,'not_text' end
 -- Deliberately tolerant: this is a small JSON reader for the stable parameter
 -- object, not a schema gate. BOM, whitespace, trailing commas, nulls, and
 -- numeric strings are harmless; unknown keys are ignored.
 text=text:gsub('^\239\187\191','')
 local out=C.copy(base);local found=0
 for key,raw in text:gmatch('"(abs%.body%.[0-9]+)"%s*:%s*([^,%}%]]+)') do
  raw=raw:gsub('^%s+',''):gsub('%s+$','')
  local v
  if raw~='null' then
   v=tonumber(raw)
   if not v then
    local quoted=raw:match('^"([%+%-]?[%d%.]+[eE]?[%+%-]?[%d]*)"$')
    if quoted then v=tonumber(quoted) end
   end
  end
  local i=C.byKey[key]
  if i and v and v==v and v~=math.huge and v~=-math.huge then
   out[i]=C.limit(i,v);found=found+1
  end
 end
 -- Unknown/retired keys are ignored. Keep the base values when a preset has
 -- no keys understood by this version; mixed-generation presets remain usable.
 if found==0 then return out,0 end
 return out,found
end
local function execute(ctx, source, bindings)
    local ok, rows = pcall(bridge.execute, ctx.game, env, source, '@AzurLua/abs.studio', bindings)
    if not ok then return nil, rows end
    return rows or {}, nil
end

local function saveHeroes(ctx)
    if not env then return nil end
    -- Safety: never persist an empty table. A transient read failure during a
    -- skin/character switch must not erase previously saved characters.
    local hasAny = false
    for _ in pairs(heroes) do hasAny = true; break end
    if not hasAny then return nil end
    local rows = execute(ctx, 'return __ABS_STUDIO08.writeHeroes(' .. string.format('%q', serializeHeroes()) .. ')')
    local ok = rows ~= nil and rows[1] == true
    lastSaveOk = ok
    -- Diagnostics: where the config went, or why it could not be written.
    pcall(function()
        local NL = string.char(10)
        ctx.write_state('save.txt', 'ok=' .. tostring(ok) .. NL
            .. 'path=' .. tostring(rows and rows[2]) .. NL
            .. 'err=' .. tostring(rows and rows[3]) .. NL
            .. 'candidates:' .. NL .. '')
    end)
    return ok
end

local function flush(ctx)
 if dirty and not locked then dirty=not saveHeroes(ctx);delay=2 end
end
local function report(ctx, state, message)
    local value=state..'|'..message
    if value~=lastReport then lastReport=value; ctx.report(state,message); ctx.log(message) end
end

local function resolve_root(ctx,dt)
    -- Formation/root discovery is a bridge call. Cache it between low-frequency
    -- probes; the body tick will still notice a destroyed root immediately.
    rootProbeElapsed=rootProbeElapsed+(dt or 0)
    if rootProbeElapsed<0.032 then
        return cachedRoot,cachedRootId
    end
    rootProbeElapsed=0
    local g=ctx.game
    local ok,root,heroId=pcall(function()
        local rows=execute(ctx,'return CS.Lens.Gameplay.Modules.Azur.AzurWorld.playerMgr.myPlayerData:GetFormationHero()')
        local hero=rows and rows[1]
        if not hero then return nil end
        local cd=g.get(hero,'createData')
        local cid=cd and g.get(cd,'heroConfigId')
        if type(cid)~='number' or cid<=0 then return nil end;local heroId=tostring(math.floor(cid))
        -- The ID is already known even when the menu has detached the entity.
        local found,modelRoot=pcall(function()
            local h=g.invoke(hero,'GetHeroEntity',{})
            if not h or g.invoke(h,'IsValid',{})~=true then return end
            local entity=g.invoke(h,'get_entity',{})
            local model=entity and g.get(entity,'m_model')
            return model and g.invoke(model,'get_gameObject',{})
        end)
        return found and modelRoot or nil,heroId
    end)
    if ok and heroId then cachedRoot,cachedRootId=root,heroId;return root,heroId end
    cachedRoot,cachedRootId=nil,nil
    return nil,nil
end

local function ensure_ready(ctx)
    if env then return true end
    if ctx.world_ready and not ctx.world_ready() then return false end
    local ok,v=pcall(bridge.environment,ctx.game)
    if not ok or not v then return false end
    env=v;sentRevision=nil
    local rows,err=execute(ctx,bodySource)
    if not rows then report(ctx,'error',T('身材脚本载入失败:')..tostring(err)); env=nil; return false end
    local pref=execute(ctx,'return __ABS_STUDIO08.readLanguage()')
    L.set(pref and pref[1])
    local cfg=execute(ctx,'return __ABS_STUDIO08.readHeroes()')
    locked=not parseHeroes(cfg and cfg[1]);if locked then report(ctx,'error',T('存档读取异常，已禁止写入')) end
    sync={};if not locked then for id in pairs(heroes) do queueProfile(id) end end
    return true
end
function mod.on_start(ctx)
    bodySource=require('body')
    hud.start(ctx)
    poll=hotkey.new()
    report(ctx,'waiting_world',T('ABS 已加载 · 等待角色'))
end
local function adjust(i,v)
 if locked then return end
 local x=C.limit(i,v);if math.abs(x-values[i])<.00001 then return end
 values[i]=x;uiDirty=true;heroes[currentHeroId]=values;dirty=true;delay=.32;lastSaveOk=nil
end
local function presetApi(ctx)
 return {
  language=function(code) local r=execute(ctx,'return __ABS_STUDIO08.writeLanguage('..string.format('%q',code)..')');return r and r[1]==true end,
  list=function() local r=execute(ctx,'return __ABS_STUDIO08.presetList()');return r and r[1] or '' end,
  directory=function() local r=execute(ctx,'return __ABS_STUDIO08.presetDirectory()');return r and r[1] or '' end,
  read=function(name) local r=execute(ctx,'return __ABS_STUDIO08.presetRead('..string.format('%q',name)..')');return r and r[1] end,
  write=function(name,text) local r=execute(ctx,'return __ABS_STUDIO08.presetWrite('..string.format('%q',name)..','..string.format('%q',text)..')');return r and r[1]==true end,
  delete=function(name) local r=execute(ctx,'return __ABS_STUDIO08.presetDelete('..string.format('%q',name)..')');return r and r[1]==true end,
  open=function() local r=execute(ctx,'return __ABS_STUDIO08.presetOpen()');return r and r[1]==true end,
 }
end
function mod.on_tick(ctx,dt)
 dt=math.max(0,math.min(.5,dt or 0));elapsed=elapsed+dt
 if dirty then delay=delay-dt;if delay<=0 then flush(ctx) end end
 if not ensure_ready(ctx) then hud.close(ctx.game);return end
 local root,id=resolve_root(ctx,dt)
 -- A menu can remove the formation entity but keep a separate preview alive.
 -- Keep the last confirmed ID only for finding matching copies, not as a
 -- default for unidentified previews or a reason to edit a different hero.
 id=id or currentHeroId
 if not id then hud.close(ctx.game);return end
 local changed=id~=currentHeroId
 if changed then
  if currentHeroId and heroes[currentHeroId] then queueProfile(currentHeroId) end
  mask=nil;flush(ctx);currentHeroId=id;values=C.copy(heroes[id]);shown=C.copy(values);lastSaveOk=nil;uiDirty=true
 end
 local focused=input.focused(ctx)
 local function typing() return input.typing(ctx) end
 local toggle,action,presetToggle,confirm,fast,reset,mouse,bindings=poll(ctx,dt,focused,typing)
 -- The revision belongs to the interpolated sample, not the key press.
 -- Include the final snapped sample, character changes and a reset to zero.
 local k=1-math.exp(-12*dt);local different=changed or not lastNumsText
 for i=1,#C.defs do
  local prev=shown[i];local v=prev+(values[i]-prev)*k
  if math.abs(values[i]-v)<.001 then v=values[i] end
  if v~=prev then different=true;shown[i]=v end
 end
 if different then
  local formatted={};for i=1,#shown do formatted[i]=string.format('%.4f',shown[i]) end
  lastNumsText=table.concat(formatted,',');sampleRevision=sampleRevision+1
 end
 local payload=sentRevision==sampleRevision and 'nil' or '{'..lastNumsText..'}'
 local batch,ids={},{}
 for key,row in pairs(sync) do
  ids[#ids+1]=key;batch[#batch+1]=row;if #batch==6 then break end
 end
 local profiles=#batch>0 and '{'..table.concat(batch,',')..'}' or 'nil'
 local expr=string.format('return __ABS_STUDIO08.tick(%s, %.4f, %.4f, %.4f, %s, %d, %s, %s)',root and '__args[0]' or 'nil',shown[1]/14,shown[26]/12,dt,payload,sampleRevision,id,profiles)
 -- Give the opening frame to the HUD. Do not run a potentially expensive
 -- renderer commit or inventory on the same tick as canvas/font creation.
 local rows,err
 if (toggle or presetToggle) and root then rows={true,'opening',mask}
 else rows,err=execute(ctx,expr,root and {root} or nil) end
 if rows and rows[1] then
  if rows[2]~='opening' then
   sentRevision=sampleRevision
   for _,key in ipairs(ids) do sync[key]=nil end
  end
 else
  sentRevision=nil
  if not rows or rows[2]=='waiting_entity' then cachedRoot=nil;cachedRootId=nil;rootProbeElapsed=999 end
 end
 -- Never edit using the previous rig's availability, even for one HUD frame.
 mask=nil
 if rows and rows[1] and type(rows[3])=='string' and #rows[3]==#C.defs then mask=rows[3] end
 uiTimer=uiTimer-dt
 -- Do not allow a blind edit into the last save while a menu loads.
 local noModel=not root and not (rows and rows[4]==true)
 local inputActive=toggle or action or presetToggle or confirm or fast or reset or (mouse and hudOpen) or hud.loading()
 local shouldDraw=uiDirty or inputActive or uiTimer<=0
 local good,open=true,false
 if noModel then
  if hudOpen or hud.loading() then hud.close(ctx.game) end
  hudOpen=false;uiDirty=true
 elseif shouldDraw then
  good,open=pcall(hud.tick,ctx,dt,id,values,adjust,focused,typing,locked and T('只读 · 存档异常') or dirty and (lastSaveOk==false and T('写入失败 · 重试中') or T('保存中…')) or lastSaveOk and T('已保存') or T('按角色自动保存'),mask,toggle,action,fast,confirm,reset,mouse,bindings,presetToggle,presetApi(ctx),presetJson,presetApply)
  uiTimer=.08;uiDirty=false;hudOpen=open
 end
 if not good then hud.close(ctx.game);ctx.log('ABS UI: '..tostring(open));open=false;hudOpen=false end

 if not rows or not rows[1] then report(ctx,'waiting_entity',tostring(err or (rows and rows[2]) or T('等待绑定')));return end
 if elapsed>3 and not toggle and not hud.loading() and not action and not presetToggle then
  elapsed=0;local r=execute(ctx,'return __ABS_STUDIO08.report()');if r and r[1] then ctx.write_state('bones.txt',r[1]) end
  ctx.write_state('state.txt',id..'='..lastNumsText)
 end
 local sceneState=not root and ' · '..T('独立预览') or rows[4] and ' · '..T('同步预览') or ''
 local status=noModel and ' · '..T('查找预览') or sceneState..(hudOpen and ' · '..T('编辑中') or ' · '..T('已就绪'))
 report(ctx,locked and 'error' or 'active',locked and T('存档异常 · 只读') or 'ABS 1.0.2 '..T('角色')..' '..id..status)
end
function mod.on_stop(ctx)
 hud.close(ctx.game);if env then flush(ctx);pcall(execute,ctx,'return __ABS_STUDIO08.stop()') end
 env=nil;currentHeroId=nil;cachedRoot=nil;cachedRootId=nil;return true
end
return mod


