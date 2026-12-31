return [==[
-- Body shape via proxy bones. Runs inside the game's XLua VM.
-- The game's Animator overwrites original bone localScale every frame, so instead we
-- insert proxy transforms (children of the real bones) and swap them into each
-- SkinnedMeshRenderer's bones array. Proxies are not touched by the Animator, so
-- their scale persists -- the same trick camera.firstperson uses to hide the head.
local U = CS.UnityEngine
local function alive(o)
    if o == nil then return false end
    -- A destroyed Unity object THROWS when GetInstanceID is called, so a failed
    -- call means the object is dead. The old code inverted this (`not ok` treated
    -- a throwing/destroyed object as alive), so apply() later hit
    -- NullReferenceException on proxy.localScale and aborted the whole loop -> no
    -- effect at all. Now: call must succeed AND isValid must be true.
    local ok = pcall(function() return o:GetInstanceID() end)
    if not ok then return false end
    local ok2, v = pcall(function() return L_CommonUtil.isValid(o) end)
    if ok2 then return v == true end
    return true
end
local V={}
local profiles={}
-- Each row lists sliders for the three local axes. No unbounded products.
local groups={
 breast={{1,2},{1,3},{1,4}},inner={{1,2,6,7},{1,3,6},{1,4,6,8}},outer={{1,2,5,9},{1,3,5},{1,4,5,10}},
 waist={{11},{13},{12}},back={{14},{},{15}},rib={{16},{18},{17}},shoulder={{19},{65},{20}},hips={{21},{23},{22}},
 lower={{26,27},{29},{26,28}},calf={{31},{33},{32}},arm={{36,37},{},{36,38}},forearm={{41,42},{},{41,43}},
 hand={{46,47},{46,49},{46,48}},finger={{50},{},{50}},foot={{51,52},{51,53},{51,54}},toe={{55},{55},{55}},
 head={{56,57},{56,58},{56,59}},ear={{60},{60},{60}},neck={{61,62},{64},{61,63}}}
local extra={sideupper=24,backupper=25,frontupper=30,frontleg=34,backleg=35,frontarm=39,backarm=40,frontforearm=44,backforearm=45}
for k,id in pairs(extra) do
 local base=groups[k:find('upper') and 'lower' or k:find('leg') and 'calf' or k:find('forearm') and 'forearm' or 'arm']
 groups[k]={{},{},{}};for a=1,3 do for _,i in ipairs(base[a]) do table.insert(groups[k][a],i) end end
 table.insert(groups[k][id==24 and 1 or 3],id)
end
-- Weighted links are powers of positive ratios; never mutate stored fine adjustments.
local function add(k,id,x,y,z)
 for a,w in ipairs({x,y,z}) do
  if w~=0 then table.insert(groups[k][a],w==1 and id or {id,w}) end
 end
end
local function inherit(k,base)
 groups[k]={{},{},{}}
 for a,t in ipairs(groups[base]) do for _,v in ipairs(t) do table.insert(groups[k][a],v) end end
end
for _,k in ipairs({'breast','inner','outer'}) do
 add(k,66,-.14,.48,.42);add(k,67,.13,.22,k=='inner' and .79 or .60);add(k,68,.23,0,-.66)
end
add('inner',69,.6,.6,.6);add('outer',69,-.6,-.6,-.6)
add('inner',70,0,1,0);add('outer',71,0,1,0)
add('waist',72,1,1,1);add('back',73,1,1,1);add('back',74,0,1,0)
add('waist',75,-.56,0,-.40);add('back',75,-.36,0,-.23);add('rib',75,.09,0,0);add('hips',75,.12,0,0)
add('rib',76,1,1,1);add('shoulder',77,1,1,1);add('hips',78,1,1,1)
add('backupper',79,.72,.57,.87);add('sideupper',79,.46,.37,.31)
add('backupper',80,.14,.43,.63);add('sideupper',80,-.08,.21,.22)
add('hips',81,.67,0,0);add('sideupper',81,.83,0,0)
add('sideupper',82,0,1,0);add('sideupper',83,0,0,1);add('backupper',84,1,0,0);add('backupper',85,0,1,0)
add('frontupper',88,1,0,0);add('frontupper',89,0,1,0)
for _,k in ipairs({'calf','frontleg','backleg'}) do add(k,90,1,0,1) end
add('frontleg',93,1,0,0);add('frontleg',94,0,1,0);add('backleg',95,1,0,0);add('backleg',96,0,1,0)
for _,k in ipairs({'arm','frontarm','backarm'}) do add(k,97,0,1,0) end
add('frontarm',100,1,0,0);add('backarm',101,1,0,0)
for _,k in ipairs({'forearm','frontforearm','backforearm'}) do add(k,102,0,1,0) end
add('frontforearm',105,1,0,0);add('backforearm',106,1,0,0)
local split={}
for _,spec in ipairs({{'upleg','lower',86},{'leg','calf',91},{'arm','arm',98},{'forearm','forearm',103}}) do
 for i,suffix in ipairs({'adjust','twist'}) do
  local k=spec[1]..suffix;split[k]=true;inherit(k,spec[2]);add(k,spec[3]+i-1,1,0,1)
 end
end
add('finger',107,0,1,0)
for d=1,5 do for j=1,3 do
 local k='digit'..d..j;inherit(k,'finger');add(k,107+d,1,0,1)
 if j~=2 then add(k,j==1 and 113 or 114,1,0,1) end
end end
add('toe',115,1,0,0);add('toe',116,0,1,0);add('toe',117,0,0,1)
add('ear',118,1,0,0);add('ear',119,0,1,0);add('ear',120,0,0,1)

local direct={hips='hips',pelvis='hips',spine='waist',waist='waist',lowerback='back',spine1='rib',spine01='rib',head='head',neck='neck'}
local function cat(name)
 local n=tostring(name or ''):lower():gsub('[^a-z0-9]','')
 for _,v in ipairs({'collider','cloth','capsule','weapon','skirt','ribbon','tail','bowknot','hair','proxy','earring'}) do if n:find(v,1,true) then return end end
 if n:find('breast',1,true) or n:find('bust',1,true) then return n:find('inner',1,true) and 'inner' or n:find('outer',1,true) and 'outer' or 'breast' end
 if direct[n] then return direct[n] end
 n=n:gsub('^left',''):gsub('^right','')
 local digit,joint=n:match('^handfinger0([1-5])0([1-3])$')
 if digit then return 'digit'..digit..joint end
 if split[n] then return n end
 if n:match('^handfinger%d+$') then return 'finger' end
 if n:match('^headeara%d+$') then return 'ear' end
 if n=='hand' or n=='foot' then return n end
 if n=='toebase' then return 'toe' end
 n=n:gsub('assist$',''):gsub('adjust$',''):gsub('twist$',''):gsub('upleg','upper')
 if extra[n] then return n end
 n=n:gsub('^back',''):gsub('^front',''):gsub('^side','')
 if n=='upper' or n=='thigh' then return 'lower' end
 if n=='leg' or n=='calf' then return 'calf' end
 if n=='shoulder' or n=='arm' or n=='forearm' then return n end
end
local function axis(V,list,base)
 local m=base or 1;for _,i in ipairs(list) do if type(i)=='table' then m=m*math.max(.01,1+(V[i[1]] or 0)*.01)^i[2] else m=m*(1+(V[i] or 0)*.01) end end
 if m~=m or math.abs(m)==math.huge then return 1 end
 return math.max(.10,math.min(4,m))
end
local function scaleFor(k,V,cache)
 local c=cache[k];if c then return c[1],c[2],c[3] end
 local t=groups[k];local thigh=t[1][1]==26
 local x,y,z=axis(V,t[1]),axis(V,t[2],thigh and 1+(V[26] or 0)/1200 or 1),axis(V,t[3]);cache[k]={x,y,z};return x,y,z
end
-- 1.0.2 restores the arm and head/neck pages. Keep the same explicit
-- whitelist for matching so hidden hand/foot pages remain inert while the
-- restored controls are allowed to create proxy records again.
local ACTIVE_IDS={}
for _,idx in ipairs({
  1,2,3,4,66,67,68,69,6,7,70,8,5,9,71,10,72,11,12,13,73,14,15,74,
  75,76,16,17,18,77,19,20,65,78,21,22,23,79,80,81,24,82,83,25,84,85,
  26,27,28,29,86,87,30,88,89,90,31,32,33,91,92,34,93,94,35,95,96,
  36,37,38,97,98,99,39,100,40,101,
  41,42,43,102,103,104,44,105,45,106,
  56,57,58,59,60,118,119,120,61,62,63,64
}) do ACTIVE_IDS[idx]=true end
local function groupActive(k)
    local t=groups[k]
    if not t then return false end
    for _,axisList in ipairs(t) do
        for _,item in ipairs(axisList) do
            local idx=type(item)=='table' and item[1] or item
            if idx and ACTIVE_IDS[idx] then return true end
        end
    end
    return false
end
local S={records={},groups={},skirts={},healthTimer=0,bodyRevision=-1,inventory={},morphs={}}

-- Short rolling event log, dumped into bones.txt. When a player reports "it does
-- nothing", this shows exactly what happened (model swaps, rebinds, recoveries).
local EV, EV_MAX = {}, 16
local function ev(msg)
    EV[#EV+1] = tostring(msg)
    if #EV > EV_MAX then table.remove(EV, 1) end
end

-- Retired transforms can still be referenced by hidden renderers, clones or
-- ClothTug. Park at identity, never Destroy. Unity owns the parent lifetime.
local function neutral(p)
    p.localScale=U.Vector3.one
    p.localRotation=U.Quaternion.identity
    p.localPosition=U.Vector3.zero
end
local function isProxy(b)
    return b and tostring(b.name):sub(1,12)=='ABS03_Proxy_'
end
local function linked(rec,node)
    return node==rec.proxy or (rec.skirt and node and node.name=='AzurLua_ClothTug' and node.parent==rec.proxy)
end
-- Skirt IDs match controls.lua. Only renderer slots are proxied, never the
-- simulated bones themselves. A letter is a rig label, not a front/back guess.
local function skirtSlot(name)
 local n=tostring(name or ''):lower():gsub('[^a-z0-9]','')
 if n:find('proxy',1,true) or n:find('collider',1,true) or n:find('capsule',1,true) then return end
 local side,letter=n:match('^(%a-)clothskirt([a-h])%d*$')
 if not letter then side,letter=n:match('^(%a-)clothdress([a-h])%d*$') end
 if not letter then side,letter=n:match('^(%a-)clothminiskirt([a-h])%d*$') end
 if not letter then side,letter=n:match('^(%a-)skirt([a-h])%d*$') end
 if not letter then side,letter=n:match('^(%a-)dress([a-h])%d*$') end
 if not letter then side,letter=n:match('^(%a-)clothqunzi([a-h])%d*$') end
 if not letter then side,letter=n:match('^(%a-)clothskrit([a-h])%d*$') end
 if not letter then return end
 local bank=({left=1,mid=2,middle=2,center=2,right=3})[side]
 if not bank and side~='' then return end
 local slot=letter:byte()-96
 return {all=120+slot,part=bank and 120+bank*16+slot,chain=n:gsub('%d+$','')}
end
-- Freeze a horizontal direction per chain in character space at bind time.
-- Use the first non-central link, even if the renderer lists tips first.
local function prepareFrame(frame,records)
 local dirs,new={},{}
 for _,r in ipairs(records) do
  local t=r.skirt
  if t and not r.failed then
   if t.frame==frame then
    if t.dir and not dirs[t.chain] then dirs[t.chain]=t.dir end
   else new[#new+1]=r end
  end
 end
 if #new==0 then return end
 local center=U.Vector3.zero
 for _,r in ipairs(records) do
  if r.kind=='hips' and not r.failed then center=frame:InverseTransformPoint(r.bone.position);break end
 end
 local measured={}
 for _,r in ipairs(new) do
  local t=r.skirt
  if not dirs[t.chain] then
   local p=frame:InverseTransformPoint(r.bone.position)
   local x,z=p.x-center.x,p.z-center.z
   local len=math.sqrt(x*x+z*z)
   local rank=tonumber(tostring(r.bone.name):match('(%d+)$')) or 1
   if len>.005 and (not measured[t.chain] or rank<measured[t.chain].rank) then
    measured[t.chain]={x=x/len,z=z/len,rank=rank}
   end
  end
 end
 for _,r in ipairs(new) do
  local t=r.skirt;t.frame=frame;t.dir=dirs[t.chain] or measured[t.chain]
 end
end
-- Isolate model copies and owners. Adding a renderer cannot change an
-- existing link's direction, even if the current pose has flipped sides.
local function prepareSkirts(root)
 local byFrame={}
 for _,g in ipairs(S.groups) do
  local frame=g.previewAxis or (root and root.transform)
  if frame and not g.blocked and not g.pending then
   local owners=byFrame[frame] or {};byFrame[frame]=owners
   local id=g.hero or false
   local items=owners[id] or {};owners[id]=items
   for _,r in ipairs(g.items) do
    if r.kind=='hips' or r.skirt then items[#items+1]=r end
   end
  end
 end
 for frame,owners in pairs(byFrame) do
  for _,items in pairs(owners) do
   local ok,e=pcall(prepareFrame,frame,items)
   if not ok then ev('axis skipped '..tostring(e)) end
  end
 end
end
-- All links with the same frozen direction use one world delta per tick.
-- Assign an absolute position from the live parent, not the previous proxy.
local function moveSkirt(r,out,up,cache)
 local t=r.skirt
 if out==0 and up==0 then
  r.proxy.localPosition=U.Vector3.zero;t.moved=false
  return
 end
 local offsets=cache[t.frame]
 if not offsets then offsets={};cache[t.frame]=offsets end
 local key=t.dir or t.part or t.all
 local diff=offsets[key]
 if not diff then
  out=math.min(450,math.max(-450,out))*.001
  up=math.min(450,math.max(-450,up))*.001
  local d=t.dir
  diff=t.frame:TransformPoint(U.Vector3(d and d.x*out or 0,up,d and d.z*out or 0))-t.frame.position
  offsets[key]=diff
 end
 r.proxy.position=r.bone.position+diff
 t.moved=true
end

-- Each group owns one renderer. Compare Transform references, never bone
-- names. Only modify a fresh copy of the CURRENT array (including on stop).
local pool=setmetatable({},{__mode='k'})
local available=setmetatable({},{__mode='k'})
local function park(rec)
    local p=rec.proxy
    if p and alive(p) and p.parent==rec.bone then
        neutral(p)
        if p.childCount==0 and not available[p] then
            available[p]=true
            local list=pool[rec.bone] or {};pool[rec.bone]=list
            list[#list+1]=p
        end
    end
end
local function acquire(b,name)
    local list=pool[b]
    while list and #list>0 do
        local p=table.remove(list)
        if available[p] and alive(p) and p.parent==b and p.childCount==0 then
            available[p]=nil;neutral(p);return p
        end
    end
    local p=U.GameObject('ABS03_Proxy_'..name).transform
    p:SetParent(b,false);neutral(p);return p
end
local function release(g)
    local map={}
    for _,rec in ipairs(g.items) do map[rec.proxy]=rec end
    local ok,err=pcall(function()
        local r=g.renderer
        if #g.items==0 or not alive(r) then return end
        local cur=r.bones;local changed=false
        for i=0,cur.Length-1 do
            local rec=map[cur[i]]
            if rec and alive(rec.bone) and alive(rec.proxy) and rec.proxy.parent==rec.bone then
                cur[i]=rec.bone;changed=true
            end
        end
        -- A Tug slot belongs to its owner. Leave its parent alive and neutral.
        if changed then
            r.bones=cur
            local verify=r.bones
            if not verify or verify.Length~=cur.Length then error('restore unconfirmed') end
            for i=0,verify.Length-1 do if map[verify[i]] then error('proxy still referenced') end end
        end
    end)
    if not ok then ev('release parked: '..tostring(err)) end
    for _,rec in ipairs(g.items) do
        if ok then pcall(park,rec) else pcall(neutral,rec.proxy) end
    end
end
local function cancelJob()
    if S.job then
        for _,rec in ipairs(S.job.items) do if rec.fresh and not S.job.reusing then
            -- A setter can throw AFTER accepting the new array. A possibly
            -- published proxy must not be recycled into a different binding.
            if S.job.writing then pcall(neutral,rec.proxy) else pcall(park,rec) end
        end end
        S.job=nil
    end
end
local retired={}
-- Publish confirmed renderers progressively; no per-snapshot ownership.
local scene={copies={},primary={},wait=0,queryIn=0,age=0,foundAt={},burst=0,passes=0,rejected=0}
local function resetScene(keep)
    local pool,seen={},{}
    local function add(r)
        if #pool<64 and not seen[r] then seen[r]=true;pool[#pool+1]=r end
    end
    if keep then
        for r in pairs(scene.copies) do add(r) end
        for _,r in ipairs(scene.candidates or {}) do if #pool>=64 then break end;add(r) end
        if scene.scan then for _,r in ipairs(scene.scan.pool) do if #pool>=64 then break end;add(r) end end
    end
    scene.ids={};scene.candidates=pool;scene.probe=0;scene.copies={};scene.primary={};scene.scan=nil;scene.wait=0;scene.burst=1.2
    scene.lastWorld=nil
    scene.dirty=false;scene.age=0;scene.foundAt={};scene.lastPreviewMs=nil;scene.matched=0;scene.rejected=0;scene.problem=nil;scene.guardIn=0;scene.cursor=0;scene.source=nil;scene.passes=0
end
-- Keep the last three party rigs skinned while they are off screen. Only
-- retain bindings while that exact root is alive; never bind by config ID.
-- The normal scan still validates current meshes and slots on return.
local recent={}
local function retire(groups)
    for _,g in ipairs(groups) do if #g.items>0 then retired[#retired+1]=g end end
end
-- Only the formation root is authoritative in the world. Do not infer world
-- membership from the active scene or the existence of a player: menus can
-- coexist with both. Check the model's own hierarchy, including pooled copies.
local worldNodes={azurworld=true,openworld=true,bigworld=true,worldactors=true,
    nodeplayer=true,nodenpc=true,nodehero=true,nodeactor=true,nodeentity=true,nodeactors=true,
    npcs=true,npc=true,npcpool=true,npcroot=true,npcactors=true,worldnpc=true,
    homeactors=true,homeactor=true,homenpc=true,homeland=true,homestead=true}
local function worldBranch(t)
    for depth=1,32 do
        if not t then return false end
        local name=tostring(t.name or ''):lower():gsub('%s*%(clone%)$','')
        local key=name:gsub('[^a-z0-9]','')
        if worldNodes[key] or name:match('^%[node%-npc') or name:match('^npc[_%-]')
            or name:match('^home[_%-]actor') then return name end
        -- A separately instantiated UI stage can share a high-level container.
        if name:find('ui_scene',1,true) or name:match('^pre_story_program_%d+$')
            or name:find('cutscene',1,true) or name:find('cinematic',1,true) then return false end
        t=t.parent
    end
    return 'depth-limit'
end
local function parkedWorld(root)
    return worldBranch(root.transform)
end
local function restore(immediate,remember)
    cancelJob()
    -- A preview is a transient owner, never a parked party rig. Retire it
    -- normally; inspect() can reclaim it if it becomes the next main model.
    for i=#S.groups,1,-1 do
        if S.groups[i].previewAxis then retire({table.remove(S.groups,i)}) end
    end
    resetScene(not immediate)
    if remember and S.hero and #S.records>0 and alive(S.root) and #S.groups>0 then
        local ok,world=pcall(parkedWorld,S.root)
        remember=ok and not world
    else remember=false end
    if remember then
        recent[#recent+1]={root=S.root,hero=S.hero,groups=S.groups}
    else retire(S.groups) end
    for i=#recent,1,-1 do
        if immediate or not alive(recent[i].root) then retire(table.remove(recent,i).groups) end
    end
    if immediate then while #retired>0 do release(table.remove(retired)) end end
    S.groups={};S.records={};S.skirts={};S.boundKey=nil;S.mask=nil;S.hero=nil;S.root=nil
    S.bodyRevision=-1;S.newItems=nil
end
local function visible(r)
    return r.enabled~=false and (not r.gameObject or r.gameObject.activeInHierarchy~=false)
end
local function rebuildList()
    S.records={};S.skirts={};S.mask=nil
    for _,g in ipairs(S.groups) do
        for _,rec in ipairs(g.items) do
            S.records[#S.records+1]=rec;rec.group=g
            if rec.skirt then S.skirts[#S.skirts+1]=rec end
        end
    end
end
-- A nearby explicit ID wins. Multiple different shadow proxies make an
-- ancestor ambiguous. Never substitute a generic mesh size for an ID.
local function identify(r)
    if not alive(r) or not r.enabled then return end
    local go=r.gameObject
    if not go or not go.activeInHierarchy then return end
    local label=tostring(r.name or ''):lower()
    if not (label:find('mesh_body',1,true) or label:find('mesh_cloth',1,true)) then return end
    local t=r.transform
    for depth=1,5 do
        if not t or (S.root and t==S.root.transform) then return end
        local name=tostring(t.name or '')
        local found=nil
        for tag in name:gmatch('%f[%d](1%d%d%d%d%d)%f[%D]') do
            if found and tag~=found then return end
            found=tag
        end
        local count=t.childCount
        if count and count<=64 then
            for k=0,count-1 do
                local child=t:GetChild(k)
                local mark=tostring(child.name or ''):lower():match('shadowproxy_(%d+)')
                if mark then
                    if found and mark~=found then return end
                    found=mark
                end
            end
        end
        if found then
            if found==S.hero or profiles[found] then
                local blocked=worldBranch(t)
                if blocked then
                    scene.lastWorld=blocked;scene.worldId=found
                    return
                end
                return t,found
            end
            return
        end
        t=t.parent
    end
end
local function ownsPreview(g)
    if not g.previewAxis then return true end
    local ok,axis,id=pcall(identify,g.renderer)
    return ok and axis~=nil and axis==g.previewAxis and id==g.hero
end
local function inspect(root)
    local main=root and root:GetComponentsInChildren(typeof(U.SkinnedMeshRenderer),true)
    local all={Length=0};local axes={};local seen={}
    local function add(r,axis)
        if not r or seen[r] then return end
        seen[r]=true;all[all.Length]=r;all.Length=all.Length+1;axes[r]=axis
    end
    if main then for i=0,main.Length-1 do add(main[i]) end end
    scene.primary={};for r in pairs(seen) do scene.primary[r]=true end
    local clothing={}
    for r,axis in pairs(scene.copies) do
        if not seen[r] then
            local ok,current,id=pcall(identify,r)
            if ok and current==axis and id==scene.ids[r] then
                if tostring(r.name):lower():find('mesh_body',1,true) then add(r,axis)
                else clothing[#clothing+1]=r end
            else scene.copies[r]=nil;scene.ids[r]=nil;scene.foundAt[r]=nil end
        else scene.copies[r]=nil;scene.ids[r]=nil;scene.foundAt[r]=nil end
    end
    for _,r in ipairs(clothing) do add(r,scene.copies[r]) end
    scene.dirty=false
    local old,groups={},{}
    -- A renderer may migrate to a different live root during a costume swap.
    -- Claim it from any parked/retiring group before processing old cleanup.
    local incoming={}
    local function reclaim(list)
        for i=#list,1,-1 do
            local g=list[i]
            if incoming[g.renderer] then
                table.remove(list,i);g.pending=true;g.wait=0;old[g.renderer]=g
            end
        end
    end
    if #retired>0 or #recent>0 then
        for i=0,all.Length-1 do if all[i] then incoming[all[i]]=true end end
        reclaim(retired)
        for i=#recent,1,-1 do
            local rig=recent[i]
            if not alive(rig.root) then retire(table.remove(recent,i).groups)
            else
                reclaim(rig.groups)
                if #rig.groups==0 then table.remove(recent,i) end
            end
        end
    end
    for _,g in ipairs(S.groups) do old[g.renderer]=g end
    for i=0,all.Length-1 do
        local r=all[i]
        if alive(r) then
            local g=old[r] or {renderer=r,items={},pending=true}
            old[r]=nil
            local owner=axes[r] and scene.ids[r] or S.hero
            if g.hero~=owner or g.previewAxis~=axes[r] then
                g.hero=owner;S.mask=nil
                for _,rec in ipairs(g.items) do rec.failed=true end
                g.previewAxis=axes[r];g.pending=true;g.wait=0;g.warm=false;S.prepare=true
            end
            g.blocked=false
            local vis=visible(r)
            if g.mesh~=r.sharedMesh or g.length==0 or (#g.items==0 and vis and not g.visible) then g.pending=true end
            if vis~=g.visible then g.visible=vis;S.mask=nil end
            groups[#groups+1]=g
        end
    end
    local removed=false
    for _,g in pairs(old) do retired[#retired+1]=g;removed=true end
    -- Prioritize visible bodies each time inventory changes, not just at entry.
    local priority={{},{},{}}
    for _,g in ipairs(groups) do
        local body=g.visible and tostring(g.renderer.name or ''):lower():find('mesh_body',1,true)
        local queue=priority[body and 1 or (g.visible and 2 or 3)]
        queue[#queue+1]=g
    end
    groups=priority[1]
    for i=2,3 do for _,g in ipairs(priority[i]) do groups[#groups+1]=g end end
    S.entering=false
    -- A new root can exist before its body/wardrobe is populated.
    S.groups=groups;S.inspectIn=S.arrival>0 and (#S.records==0 and .05 or .12) or (root and .25 or .75)
    if removed then rebuildList();S.prepare=true end
end
local function begin(g)
    local r=g.renderer
    if not alive(r) then return end
    local bones=r.bones
    if not bones or bones.Length==0 then return end
    local j={group=g,mesh=r.sharedMesh,source=bones,items={},index=0,byBone={},owner={},used={},repair={}}
    -- A null slot is only repairable with proof: same mesh, same layout, lost
    -- owned proxy, live original, and every other slot unchanged. No guessing
    -- from names or indices after a rig swap.
    if g.snapshot and g.mesh and g.mesh==j.mesh and bones.Length==g.length then
        for _,rec in ipairs(g.items) do
            if (not bones[rec.idx] or bones[rec.idx]==rec.proxy) and g.snapshot[rec.idx]==rec.proxy and not alive(rec.proxy) and alive(rec.bone) then
                j.repair[rec.idx]=rec.bone
            end
        end
        if next(j.repair) then
            for i=0,bones.Length-1 do
                if not j.repair[i] and bones[i]~=g.snapshot[i] then j.repair={};break end
            end
        end
    end
    for _,rec in ipairs(g.items) do
        j.byBone[rec.bone]=rec;j.owner[rec.proxy]=rec.bone
    end
    -- Fast return only for the exact saved layout. A game reset to our own
    -- live original is OK; even one unrelated/reordered slot forces a rescan.
    if g.warm and g.mesh==j.mesh and g.snapshot and g.length==bones.Length and #g.items>0 and #g.items<=96 then
        local matches=true;local slots={}
        for _,rec in ipairs(g.items) do
            if rec.failed or not alive(rec.proxy) or not alive(rec.bone) or rec.proxy.parent~=rec.bone then
                matches=false;break
            end
            slots[rec.idx]=rec
        end
        if matches then
            for i=0,bones.Length-1 do
                local rec=slots[i]
                if rec then
                    if bones[i]~=rec.bone and not linked(rec,bones[i]) then matches=false;break end
                elseif bones[i]~=g.snapshot[i] then matches=false;break end
            end
        end
        if matches then
            for _,rec in ipairs(g.items) do j.used[rec.proxy]=true end
            j.items=g.items;j.index=bones.Length;j.reusing=true
        end
    end
    g.warm=false
    S.job=j
end
local function scanSlot(j,i)
    local node=j.repair[i] or j.source[i]
    if not node or not alive(node) then return end
    local b=node;local p;local tug=false
    if node.name=='AzurLua_ClothTug' then
        p=node.parent
        if not alive(p) or not isProxy(p) then return end
        b=p.parent;tug=true
    elseif isProxy(node) then p=node;b=p.parent end
    if p and (not alive(b) or isProxy(b) or p.name~='ABS03_Proxy_'..b.name) then return end
    if p and j.owner[p] and j.owner[p]~=b then
        -- Do not adopt a proxy reparented by another system, even to a
        -- Transform with the same name. Do not change its parent either.
        ev('foreign parent; skipped');return
    end
    local name=tostring(b.name)
    if not S.inventorySet[name] then S.inventorySet[name]=true;S.inventory[#S.inventory+1]=name end
    local skirt=skirtSlot(name);local kind=skirt and 'skirt' or cat(name)
    if not kind or (not skirt and not groupActive(kind)) or (tug and not skirt) then return end
    local old=j.byBone[b]
    if not p and old and not j.used[old.proxy] and alive(old.proxy) and old.proxy.parent==b then p=old.proxy end
    local fresh=not p
    if not p then p=acquire(b,name) end
    available[p]=nil;j.used[p]=true
    if skirt then
        skirt.moved=not fresh -- an adopted proxy (e.g. with ClothTug) may need a one-time reset
        if old and old.skirt and old.proxy==p and not old.failed and old.hero==j.group.hero and j.group.mesh==j.mesh then
            skirt.frame=old.skirt.frame;skirt.dir=old.skirt.dir;skirt.moved=old.skirt.moved
        end
    end
    j.items[#j.items+1]={renderer=j.group.renderer,idx=i,bone=b,proxy=p,kind=kind,skirt=skirt,fresh=fresh}
    return true
end
-- Never publish a snapshot across frames. Re-read and compare every slot,
-- including non-ABS bones; abort if the game swapped meshes during staging.
local function commit(j)
    local g=j.group;local r=g.renderer
    if not alive(r) or r.sharedMesh~=j.mesh then return false end
    if not ownsPreview(g) then scene.dirty=true;return false end
    local cur=r.bones
    if not cur or cur.Length~=j.source.Length then return false end
    for i=0,cur.Length-1 do if cur[i]~=j.source[i] then return false end end
    local changed=false
    for _,rec in ipairs(j.items) do
        if not alive(rec.proxy) or not alive(rec.bone) or rec.proxy.parent~=rec.bone then return false end
        if not linked(rec,cur[rec.idx]) then cur[rec.idx]=rec.proxy;changed=true end
    end
    if changed then
        j.writing=true
        r.bones=cur
        local check=r.bones
        if not check or check.Length~=cur.Length then return false end
        for _,rec in ipairs(j.items) do if not linked(rec,check[rec.idx]) then return false end end
    end
    for _,rec in ipairs(g.items) do if not j.used[rec.proxy] then pcall(park,rec) end end
    if next(j.repair) then ev('repaired confirmed dead slot') end
    for _,rec in ipairs(j.items) do rec.hero=g.hero end
    g.snapshot=cur;g.items=j.items;g.length=cur.Length;g.mesh=j.mesh;g.pending=false;g.retry=0;g.readRetry=0
    S.job=nil;rebuildList()
    for _,rec in ipairs(g.items) do
        S.newItems[#S.newItems+1]=rec
        if rec.skirt and not rec.skirt.frame then S.prepare=true end
    end
    return true
end
-- Hard ceilings also work in hosts with no clock, or a coarse timer. The
-- clock is a soft limit; Unity's array assignment must remain indivisible.
local osLib=rawget(_G,'os')
local clock=osLib and osLib.clock
local function usable(fn)
    if type(fn)~='function' then return false end
    local ok,value=pcall(fn);return ok and type(value)=='number'
end
if not usable(clock) then
    clock=function() return U.Time.realtimeSinceStartup end
    if not usable(clock) then clock=nil end
end
local function exhausted(budget)
    return budget.slots<=0 or budget.proxies<=0 or budget.groups<=0 or
        (budget.untilTime and clock()>=budget.untilTime)
end
local function advance(j,budget)
    while j.index<j.source.Length do
        if scanSlot(j,j.index) then budget.proxies=budget.proxies-1 end
        j.index=j.index+1;budget.slots=budget.slots-1
        if exhausted(budget) then return true end
    end
    budget.groups=budget.groups-1
    return commit(j)
end
local function check(g)
    local r=g.renderer
    if not alive(r) or g.mesh~=r.sharedMesh then return false end
    local a=r.bones
    if not a or a.Length~=g.length then return false end
    for _,rec in ipairs(g.items) do
        if not alive(rec.proxy) or not alive(rec.bone) or rec.proxy.parent~=rec.bone
            or not linked(rec,a[rec.idx]) then return false end
    end
    return true
end
-- Unity returns a snapshot array in one native call. Never walk the whole
-- scene on that frame; classify small slices, and keep the prior set on error.
local function enumerate()
    local typ=typeof(U.SkinnedMeshRenderer)
    local ok,result=pcall(function() return U.Object.FindObjectsOfType(typ) end)
    if ok and result then scene.source='active';return result end
    scene.source='resources';return U.Resources.FindObjectsOfTypeAll(typ)
end
-- Keep a short path for pooled menu bodies even when disabled. A candidate
-- is never proof of ownership: re-check identity at discovery AND commit.
local function publish(r,axis,id)
    if scene.copies[r]==axis and scene.ids[r]==id then return end
    scene.copies[r]=axis;scene.ids[r]=id;scene.foundAt[r]=scene.age;scene.dirty=true;scene.burst=1.2
end
local function candidate(r)
    local name=tostring(r.name or ''):lower()
    return name:find('mesh_body',1,true) or name:find('mesh_cloth',1,true)
end
local function discover(dt,budget)
    if not S.hero then return end
    local pool=scene.candidates
    for i=1,math.min(scene.scan and 1 or 5,#pool) do
        scene.probe=scene.probe%#pool+1
        local r=pool[scene.probe]
        if not scene.primary[r] and not scene.copies[r] then
            local ok,axis,id=pcall(identify,r)
            if ok and axis then publish(r,axis,id) end
        end
        if scene.dirty or exhausted(budget) then return end
    end
    if not scene.scan then
        if scene.wait>0 or scene.queryIn>0 then return end
        -- Cadence is start-to-start, not full traversal plus an extra sleep.
        scene.queryIn=scene.burst>0 and .05 or .09
        local ok,list=pcall(enumerate)
        if not ok or not list then scene.problem=tostring(list);scene.wait=2;return end
        scene.scan={all=list,index=0,pool={},count=0,skipped=0}
        if exhausted(budget) then return end
    end
    local scan=scene.scan
    for n=1,(clock and 32 or 12) do
        if scan.index>=scan.all.Length then break end
        local r=scan.all[scan.index];scan.index=scan.index+1
        if r and not scene.primary[r] then
            local ok,match=pcall(candidate,r)
            if ok and match then
                scan.pool[#scan.pool+1]=r
                local valid,axis,id=pcall(identify,r)
                if valid and axis then
                    publish(r,axis,id);scan.count=scan.count+1
                elseif not valid then scan.skipped=scan.skipped+1 end
            elseif not ok then scan.skipped=scan.skipped+1 end
        end
        if exhausted(budget) then return end
    end
    if scan.index<scan.all.Length then return end
    scene.candidates=scan.pool;scene.probe=0
    scene.scan=nil;scene.passes=scene.passes+1;scene.problem=nil
    scene.rejected=scan.skipped;scene.matched=scan.count
end
-- Validate all copies before edits. When idle, rotate the full hierarchy
-- checks rather than repeatedly enumerating each sibling tree every frame.
local function guardCopies(dt)
    scene.guardIn=(scene.guardIn or 0)-dt
    local all=S.bodyRevision~=S.inputRevision
    local due=scene.guardIn<=0
    local copies=0
    for _,g in ipairs(S.groups) do if g.previewAxis then copies=copies+1 end end
    if copies==0 then return end
    if due then scene.guardIn=.10/copies;scene.cursor=(scene.cursor or 0)%copies+1 end
    local index=0
    for _,g in ipairs(S.groups) do
        if g.previewAxis then
            index=index+1
            local ok,vis=pcall(visible,g.renderer)
            if not ok or not vis or ((all or (due and index==scene.cursor)) and not ownsPreview(g)) then
                if S.job and S.job.group==g then cancelJob() end
                scene.copies[g.renderer]=nil;scene.ids[g.renderer]=nil;scene.foundAt[g.renderer]=nil;scene.wait=0;scene.dirty=true;g.blocked=true;S.mask=nil
                for _,rec in ipairs(g.items) do rec.failed=true end
            end
        end
    end
end
local function service(root,dt)
    local budget={slots=clock and 128 or 64,proxies=clock and 18 or 10,groups=clock and 3 or 2,untilTime=clock and clock()+.004}
    scene.age=scene.age+dt;scene.wait=scene.wait-dt;scene.queryIn=scene.queryIn-dt;scene.burst=math.max(0,scene.burst-dt)
    guardCopies(dt)
    S.arrival=math.max(0,S.arrival-dt)
    S.inspectIn=S.inspectIn-dt;S.healthTimer=S.healthTimer-dt
    for _,g in ipairs(S.groups) do g.wait=math.max(0,(g.wait or 0)-dt) end
    -- A hidden LOD can take several frames. Allow time for discovery while
    -- it is staging; yield that job only when inventory really needs refresh.
    local hidden=S.job and not S.job.group.visible
    if (not S.job or hidden) and (scene.dirty or (not S.job and S.inspectIn<=0 and not S.justInspected)) then
        if S.job then cancelJob() end
        S.justInspected=true;inspect(root)
        if exhausted(budget) then return true end
    else S.justInspected=false end
    if (not S.job or hidden) and not S.entering and not S.justInspected and not exhausted(budget) then
        local pending=false
        for _,g in ipairs(S.groups) do
            if g.pending and not g.blocked and g.visible and g.wait==0 then pending=true;break end
        end
        if pending and hidden then cancelJob() end
        if not pending then
            local limit=budget.untilTime
            if limit then budget.untilTime=math.min(limit,clock()+.0015) end
            local ok,err=pcall(discover,dt,budget)
            budget.untilTime=limit
            if not ok then scene.scan=nil;scene.wait=2;scene.problem=tostring(err) end
            if exhausted(budget) then return true end
            if scene.dirty then
                if S.job then cancelJob() end
                inspect(root);S.justInspected=true
                if exhausted(budget) then return true end
            end
        end
    end
    while not exhausted(budget) do
        if not S.job then
            for _,g in ipairs(S.groups) do
                if g.pending and not g.blocked and g.wait==0 then
                    local ok,err=pcall(begin,g)
                    if S.job then break end
                    g.readRetry=(g.readRetry or 0)+1
                    g.wait=math.min(.75,.032*2^math.min(g.readRetry-1,5))
                    budget.groups=budget.groups-1;ev('read deferred '..tostring(err))
                    if exhausted(budget) then return true end
                end
            end
        end
        if not S.job then break end
        local g=S.job.group
        local ok,done=pcall(advance,S.job,budget)
        if not ok or not done then
            cancelJob();g.retry=(g.retry or 0)+1;g.wait=math.min(2,.05*2^math.min(g.retry-1,6))
            ev('bind deferred '..tostring(done));return true
        end
        if S.job then return true end
    end
    if exhausted(budget) then return true end
    if #retired>0 then release(table.remove(retired));return true end
    if #S.groups>0 and S.healthTimer<=0 then
        S.healthTimer=.12/#S.groups
        S.cursor=(S.cursor or 0)%#S.groups+1
        local g=S.groups[S.cursor]
        if not g.pending then
            local ok,good=pcall(check,g)
            if not ok or not good then
                g.pending=true;S.mask=nil;ev('rig changed '..S.cursor)
            end
        end
    end
    for _,g in ipairs(S.groups) do if g.pending and (g.wait or 0)<=0 then return true end end
    return false
end
local function failed(rec)
    rec.failed=true;S.mask=nil
    if rec.group then rec.group.pending=true end
end
local function applyBody(list)
    local perHero={}
    for _,rec in ipairs(list) do
        if not rec.failed and not rec.skirt then
            local ok=pcall(function()
                if rec.proxy.parent~=rec.bone then error('parent changed') end
                local sample=rec.hero==S.hero and V or profiles[rec.hero]
                if not sample then return end
                local memo=perHero[sample]
                if not memo then memo={};perHero[sample]=memo end
                local x,y,z=scaleFor(rec.kind,sample,memo)
                rec.proxy.localScale=U.Vector3(x,y,z)
            end)
            if not ok then failed(rec) end
        end
    end
end
local function updateSkirts()
    local vis,perHero={},{}
    for _,rec in ipairs(S.skirts) do
        local t,g=rec.skirt,rec.group
        local sample=rec.hero==S.hero and V or profiles[rec.hero]
        if sample and not rec.failed and not g.blocked and t.frame then
            local out=t.dir and ((sample[t.all] or 0)+(t.part and sample[t.part] or 0)) or 0
            local up=(sample[t.all+8] or 0)+(t.part and sample[t.part+8] or 0)
            if t.moved or out~=0 or up~=0 then
                if vis[g]==nil then
                    local ok,v=pcall(visible,g.renderer);vis[g]=ok and v or false
                end
                if vis[g] then
                    local cache=perHero[sample]
                    if not cache then cache={};perHero[sample]=cache end
                    local ok=pcall(function()
                        if rec.proxy.parent~=rec.bone then error('parent changed') end
                        moveSkirt(rec,out,up,cache)
                    end)
                    if not ok then failed(rec) end
                end
            end
        end
    end
end
local function availability()
    if S.mask then return S.mask end
    local tags={};for i=1,184 do tags[i]='0' end
    for _,g in ipairs(S.groups) do
        for _,rec in ipairs(g.items) do
            if g.hero==S.hero and not g.pending and not rec.failed and groups[rec.kind] then
                for _,axisList in ipairs(groups[rec.kind]) do
                    for _,i in ipairs(axisList) do tags[type(i)=='table' and i[1] or i]='1' end
                end
            elseif g.hero==S.hero and not g.pending and not rec.failed and rec.skirt and rec.skirt.frame and g.visible then
                local t=rec.skirt
                for _,i in ipairs({t.all,t.part}) do if t.dir then tags[i]='1' end;tags[i+8]='1' end
            end
        end
    end
    S.mask=table.concat(tags);return S.mask
end
local api={}

-- ---------------------------------------------------------------------------
-- Per-character config file location.
-- History: the path used to be hardcoded to the developer install, then it was
-- discovered at runtime -- but every save still needed to create
-- "state\body.shape", and in this game's Lua VM Directory.CreateDirectory /
-- Directory.Exists are NOT exported (only the File.* family is). So on a clean
-- install the write threw DirectoryNotFoundException, the error was swallowed by
-- pcall, and per-character settings were never persisted. It only worked on the
-- developer machine because that folder had been created by hand.
-- Now: existence is probed with File.ReadAllText (never Directory.*), the
-- host-created "state\<modid>" folder is preferred (it always exists because the
-- host writes bones.txt there), and a file under Unity's persistentDataPath is the
-- last resort -- that folder always exists and needs no mkdir at all.
local STATE_CANDIDATES, STATE_PREFERRED, STATE_ERR
local function canRead(p)
    if p == nil then return false end
    local ok, v = pcall(function() return CS.System.IO.File.ReadAllText(p) end)
    return ok and type(v) == 'string'
end
local function dirExists(p)
    local ok, v = pcall(function() return CS.System.IO.Directory.Exists(p) end)
    return ok and v == true
end
local function joinPath(a, b)
    local ok, v = pcall(function() return CS.System.IO.Path.Combine(a, b) end)
    if ok and type(v) == 'string' and v ~= '' then return v end
    return a .. '\\' .. b
end
local function parentDir(p)
    local ok, v = pcall(function() return CS.System.IO.Path.GetDirectoryName(p) end)
    if ok and type(v) == 'string' and v ~= '' then return v end
    return nil
end
local function ensureDir(d)
    if d == nil then return false end
    local ok, err = pcall(function() CS.System.IO.Directory.CreateDirectory(d) end)
    if not ok then STATE_ERR = 'mkdir:' .. tostring(err) end
    return ok
end
-- A root is the AzurLua folder: probe by READING a known file, so this works even
-- when Directory.Exists / File.Exists are unavailable.
local function dataRoot()
 return joinPath(U.Application.persistentDataPath,'ABS Studio')
end
-- One preference per installation, independent of heroes and presets.
local languages={zh=true,ja=true,ko=true,en=true}
function api.readLanguage()
 local ok,v=pcall(function() return CS.System.IO.File.ReadAllText(joinPath(dataRoot(),'language.txt')) end)
 if ok and type(v)=='string' then
  local code=v:match('^%s*(%l%l)%s*$')
  if languages[code] then return code end
 end
 return 'zh'
end
function api.writeLanguage(code)
 if not languages[code] then return false end
 local ok=pcall(function()
  local dir=dataRoot()
  pcall(function() CS.System.IO.Directory.CreateDirectory(dir) end)
  CS.System.IO.File.WriteAllText(joinPath(dir,'language.txt'),code)
 end)
 return ok and api.readLanguage()==code
end
local function buildCandidates()
 if not STATE_CANDIDATES then
  local root=U.Application.persistentDataPath
  local d=dataRoot()
  STATE_CANDIDATES={joinPath(d,'abs_studio_v08.ini'),joinPath(d,'abs_studio_v07.ini'),joinPath(d,'abs_studio_v06.ini'),joinPath(d,'abs_studio_v03.ini'),joinPath(d,'abs_studio_v02.ini'),joinPath(root,'abs_studio_v07.ini'),joinPath(root,'abs_studio_v06.ini'),joinPath(root,'abs_studio_v03.ini'),joinPath(root,'abs_studio_v02.ini')}
 end
 return STATE_CANDIDATES
end
local function validStateText(text)
 -- Mirror main.lua:parseHeroes() enough to reject truncated/corrupt migration
 -- sources before they can shadow a good older save. This stays deliberately
 -- permissive about hero IDs and row order, but requires a complete row width.
 if type(text)~='string' or text=='' then return false, -1 end
 local native=text:match('^ABS([23678])|')
 local width=native and ({['2']=20,['3']=65,['6']=120,['7']=120,['8']=184})[native] or nil
 local body=native and text:sub(6) or text
 local seen,count={},0
 for row in body:gmatch('[^|\r\n]+') do
  local id,nums=row:match('^(%d+)=(.+)$')
  if not id or seen[id] or nums:find(',,',1,true) or nums:sub(1,1)==',' or nums:sub(-1)==',' then return false,-1 end
  local n=0
  for v in nums:gmatch('[^,]+') do
   local x=tonumber(v);if not x or math.abs(x)>10000 then return false,-1 end;n=n+1
  end
  if width and n~=width or not width and (n<2 or n>6) then return false,-1 end
  seen[id]=true;count=count+1
 end
 if count==0 then return false,-1 end
 return true,tonumber(native) or 0
end
function api.readHeroes()
 -- Read every candidate, validate its complete row shape, then choose the
 -- highest format version. A malformed v07 must not hide a valid v06/v03 save.
 local best,bestVersion='',-1
 for _,path in ipairs(buildCandidates()) do
  local ok,text=pcall(function() return CS.System.IO.File.ReadAllText(path) end)
  if ok and type(text)=='string' and text~='' then
   local valid,version=validStateText(text)
   if valid and version>bestVersion then best,bestVersion=text,version end
  end
 end
 if bestVersion>=0 then return best end
 local src=joinPath(U.Application.persistentDataPath,'azlua_beauty_heroes.ini')
 local ok,text=pcall(function() return CS.System.IO.File.ReadAllText(src) end)
 return ok and text or ''
end
-- Overwrite only the v0.8 file in the independent ABS Studio directory.
-- Older candidates are read-only migration sources; never silently write them.
function api.writeHeroes(text)
    local path=buildCandidates()[1]
    local valid,version=validStateText(text)
    if not valid or version~=8 then return false,path,'invalid_width' end
    if type(text)~='string' or not path then
        S.lastError='writeHeroes:bad_input'
        return false,path,'bad_input'
    end
    local dirOk,dirErr=ensureDir(parentDir(path))
    if not dirOk then
        S.lastError='writeHeroes:'..tostring(dirErr or STATE_ERR)
        return false,path,tostring(dirErr or STATE_ERR)
    end
    local ok,err=pcall(function() CS.System.IO.File.WriteAllText(path,text) end)
    if ok then
        STATE_PREFERRED=path
        S.lastError=nil
        return true,path,nil
    end
    S.lastError='writeHeroes:'..tostring(err)
    return false,path,tostring(err)
end
-- All candidate paths, one per line (diagnostics: shows what was tried).
function api.statePaths()
    local list = buildCandidates()
    local out = {}
    for i, p in ipairs(list) do out[#out + 1] = i .. '. ' .. tostring(p) end
    return table.concat(out, '\n')
end
-- Where the config lives (shown in the diagnostic dump).
function api.statePath()
    local p = STATE_PREFERRED
    if not p then
        local list = buildCandidates()
        p = list[1] or '(none)'
    end
    return tostring(p) .. (STATE_ERR and (' [dirErr=' .. tostring(STATE_ERR) .. ']') or '')
end

-- Whole-character scaling (permanent until changed): numpad 1 / 2 / 0.
-- Kept in module state so it survives character switches and model rebuilds; the
-- base localScale of each model is captured once and re-applied every frame.
-- NO upper limit on purpose: numpad 1 keeps multiplying (x1.25 per press) and the
-- character can be as big as you want. Only a lower bound is kept, so the model
-- can never be scaled to 0 (invisible / degenerate transforms).
local SCALE_MIN = 0.4
function api.scaleBy(factor)
    local v = (S.userScale or 1) * (factor or 1)
    if v < SCALE_MIN then v = SCALE_MIN end
    S.userScale = v
    ev('scale ' .. string.format('%.2f', v))
    return v
end
function api.scaleReset()
    S.userScale = 1
    ev('scale 1.00')
    return 1
end
function api.scaleGet()
    return S.userScale or 1
end

-- Camera follow: scale the third-person camera distance together with the
-- whole-character scale so a big model stays framed. Called only on zoom-key
-- presses (not every frame), so it cannot hit the 100ms tick budget.
-- API: ThirdPersonCharacter:get_cameraController() -> ThirdPersonCameraController
--      :get_followDistance() / :set_followDistance(float)
local camS = { ctrl=nil, base=nil, detail='' }
local function findCamCtrl()
    local found, note = nil, ''
    pcall(function()
        local t = CS.Lens.Gameplay.Modules.BigWorld.CharacterMovement.ThirdPersonCharacter
        if not t then note='type_missing'; return end
        local arr = U.Object.FindObjectsOfType(typeof(t))
        if not arr or arr.Length==0 then note='no_character'; return end
        for i=0, arr.Length-1 do
            local okc, c = pcall(function() return arr[i]:get_cameraController() end)
            if okc and c then found=c; note='ok'; break end
        end
        if not found then note='no_controller' end
    end)
    return found, note
end
-- Returns ONE table {ok, detail} to avoid the pcall multi-return boolean trap.
function api.cameraFollow(us)
    us = us or 1
    local ok, res = pcall(function()
        if camS.ctrl==nil or not alive(camS.ctrl) then
            camS.ctrl, camS.detail = findCamCtrl()
            camS.base = nil
        end
        local c = camS.ctrl
        if not c then return {false, 'no_ctrl:'..tostring(camS.detail)} end
        if camS.base==nil then
            local d=nil; pcall(function() d=c:get_followDistance() end)
            if type(d)=='number' and d>0 then camS.base=d end
        end
        if camS.base==nil then return {false, 'no_base'} end
        local target = camS.base * us
        pcall(function() c:set_followDistance(target) end)
        return {true, string.format('base=%.2f target=%.2f', camS.base, target)}
    end)
    if not ok then return false, tostring(res) end
    if type(res)~='table' then return false, 'bad_result' end
    return res[1], res[2]
end

function api.tick(root, s1, s2, dt, values, revision, hero, saved)
    if saved then
        for id,sample in pairs(saved) do
            if type(id)=='string' and id:match('^%d+$') and #sample==184 then
                profiles[id]=sample
            end
        end
        S.bodyRevision=-1;scene.wait=0
    end
    if values then V=values elseif S.inputRevision~=revision then return false,'resend_values' end
    S.inputRevision=revision;dt=dt or .016;revision=revision or 0
    local ok,a,b=pcall(function()
        hero=hero and tostring(hero) or nil
        if root and not alive(root) then return false,'waiting_entity' end
        if not root and not hero then
            if S.boundKey then restore() end
            return false,'waiting_entity'
        end
        local key=root and root:GetInstanceID() or 'preview'
        if key~=S.boundKey or S.root~=root or hero~=S.hero then
            restore(false,hero~=nil);S.boundKey=key;S.root=root;S.hero=hero
            for i=#recent,1,-1 do
                local rig=recent[i]
                if rig.root==root then
                    table.remove(recent,i)
                    S.groups=rig.groups
                    for _,g in ipairs(S.groups) do g.pending=true;g.warm=rig.hero==hero;g.wait=0;g.retry=0 end
                    ev('warm rig '..key);break
                end
            end
            while #recent>3 do retire(table.remove(recent,1).groups) end
            S.inventory={};S.inventorySet={};S.entering=true;S.justInspected=false;S.arrival=.55;S.firstBody=nil;S.switchAge=0
            S.inspectIn=0;S.healthTimer=0;S.cursor=0;S.prepare=false
            ev('root '..key)
        end
        S.hero=hero
        -- Whole-character scale (see api.scaleBy). Re-applied every frame so it
        -- also survives model rebuilds; the base scale is captured once per model.
        do
            local tr = nil
            if root then pcall(function() tr = root.transform end) end
            if tr ~= nil then
                if S.scaleBaseKey ~= key then
                    S.scaleBaseKey = key
                    S.scaleBase = nil
                    S.scaleApplied = false
                    S.scaleRoot = root
                    pcall(function() S.scaleBase = tr.localScale end)
                end
                local us = S.userScale or 1
                if S.scaleBase ~= nil then
                    if math.abs(us - 1) > 0.001 then
                        pcall(function()
                            tr.localScale = U.Vector3(S.scaleBase.x * us,
                                                      S.scaleBase.y * us,
                                                      S.scaleBase.z * us)
                        end)
                        S.scaleApplied = true
                    elseif S.scaleApplied then
                        pcall(function() tr.localScale = S.scaleBase end)
                        S.scaleApplied = false
                    end
                end
            end
        end
        if not S.entering and not S.firstBody then S.switchAge=S.switchAge+dt end
        S.newItems={}
        local busy=service(root,dt)
        S.strength=s1;S.strength2=s2
        local body=S.bodyRevision~=revision
        if body then applyBody(S.records) elseif #S.newItems>0 then applyBody(S.newItems) end
        if S.prepare then
            S.prepare=false;S.mask=nil
            local ok,err=pcall(prepareSkirts,root)
            if not ok then ev('skirt axis: '..tostring(err)) end
        end
        updateSkirts()
        for _,rec in ipairs(S.newItems) do
            local found=scene.foundAt[rec.renderer]
            if found and not rec.skirt and not rec.failed then
                scene.lastPreviewMs=math.floor((scene.age-found)*1000+.5)
                scene.foundAt[rec.renderer]=nil
            end
        end
        if not S.firstBody then
            for _,rec in ipairs(S.newItems) do
                if not rec.skirt and not rec.failed then
                    S.firstBody=math.floor(S.switchAge*1000+.5)
                    ev('first body after detection '..S.firstBody..'ms');break
                end
            end
        end
        S.newItems=nil
        S.bodyRevision=revision
        if busy then return true,'binding' end
        return true,'ready'
    end)
    if not ok then
        S.lastError=tostring(a);ev('tick: '..S.lastError);S.inspectIn=.75;S.justInspected=false
        if S.job then cancelJob() end
        S.bodyRevision=-1
        return false,S.lastError
    end
    local preview=false
    for _,g in ipairs(S.groups) do
        if g.hero==S.hero and g.previewAxis and not g.blocked and not g.pending and #g.items>0 then preview=true;break end
    end
    if b~='ready' then return a,b,nil,preview end
    return a,b,availability(),preview
end
-- Dump all blend shapes (morph keys) of the current character's skinned renderers.
function api.dumpShapes(root)
    local lines = {}
    local ok, err = pcall(function()
        if root == nil or not alive(root) then lines[1]='no_root'; return end
        local renderers = root:GetComponentsInChildren(typeof(U.SkinnedMeshRenderer), true)
        if not renderers then lines[1]='no_renderers'; return end
        for i = 0, renderers.Length - 1 do
            local r = renderers[i]
            if r and alive(r) then
                local n = r.sharedMesh and r.sharedMesh.blendShapeCount or 0
                lines[#lines+1] = 'RENDERER ' .. tostring(r.name) .. ' shapes=' .. tostring(n)
                if n > 0 and r.sharedMesh then
                    for k = 0, n-1 do
                        local nm = r.sharedMesh:GetBlendShapeName(k)
                        lines[#lines+1] = '  [' .. k .. '] ' .. tostring(nm) .. ' w=' .. tostring(r:GetBlendShapeWeight(k))
                    end
                end
            end
        end
    end)
    if not ok then lines[#lines+1] = 'ERR ' .. tostring(err) end
    return table.concat(lines, '\n')
end

-- Report chest-related blend shapes found on the current character.
function api.reportMorphs()
    local lines = {}
    lines[#lines+1] = 'morphKeys=' .. #S.morphs .. ' coef=' .. tostring(0) .. ' strength=' .. tostring(S.strength)
    if #S.morphs == 0 then
        lines[#lines+1] = '(no drivable breast/bust/chest blend shapes on this model)'
    end
    for _, m in ipairs(S.morphs) do
        local cur = 'nil'
        if alive(m.renderer) then
            local okW, w = pcall(function() return m.renderer:GetBlendShapeWeight(m.index) end)
            if okW then cur = tostring(w) end
        end
        lines[#lines+1] = string.format('DRIVE [%d] %s base=%.1f cur=%s',
            m.index, m.name, m.base or 0, cur)
    end
    -- (Full per-mesh shape list is in shapes.txt via dumpShapes.)
    return table.concat(lines, '\n')
end

function api.report()
    local lines = {}
    lines[#lines+1]='ABS 1.0.2 renderers='..#S.groups..' proxies='..#S.records..' error='..tostring(S.lastError)
    local n=0;for _,g in ipairs(S.groups) do if g.previewAxis then n=n+1 end end
    lines[#lines+1]='SCENE hero='..tostring(S.hero)..' main='..tostring(S.root~=nil)..' preview='..n..' source='..tostring(scene.source)..' scans='..scene.passes..' matched='..tostring(scene.matched or 0)..' errors='..scene.rejected..' previewBindMs='..tostring(scene.lastPreviewMs)..' scanError='..tostring(scene.problem)
    local owners={}
    for _,g in ipairs(S.groups) do if g.previewAxis then
        local id=tostring(g.hero);owners[id]=(owners[id] or 0)+1
    end end
    for id,count in pairs(owners) do lines[#lines+1]='PREVIEW id='..id..' renderers='..count..' profile='..(id==S.hero and 'live' or 'saved') end
    if scene.lastWorld then lines[#lines+1]='WORLD_SKIP id='..scene.worldId..' node='..scene.lastWorld:sub(1,60):gsub('%c','?') end
    lines[#lines+1] = 'STATE ' .. api.statePath()
    lines[#lines+1] = 'EVENTS:'
    for _, e in ipairs(EV) do lines[#lines+1] = '  ' .. e end
    -- No second Unity scan for diagnostics. Report the last scheduled check.
    for i,g in ipairs(S.groups) do
        lines[#lines+1]=i..(g.previewAxis and ' preview' or ' main')..': slots='..#g.items..' pending='..tostring(g.pending)..' retries='..tostring(g.retry or 0)
    end
    lines[#lines+1] = 'ALL(' .. #(S.inventory or {}) .. '):'
    for _, name in ipairs(S.inventory or {}) do lines[#lines+1] = tostring(name) end
    return table.concat(lines, '\n')
end
function api.stop()
    pcall(restore,true)
    -- Leave the character at its normal size when the mod is disabled.
    if S.scaleApplied and S.scaleRoot ~= nil and S.scaleBase ~= nil and alive(S.scaleRoot) then
        local tr = nil
        pcall(function() tr = S.scaleRoot.transform end)
        if tr ~= nil then pcall(function() tr.localScale = S.scaleBase end) end
    end
    S.scaleApplied = false
    S.userScale = 1
    return true
end
-- Plain JSON preset storage. Files never contain a hero ID.
local PRESET_DIR
local function presetDirectory()
 if not PRESET_DIR then
  PRESET_DIR=joinPath(dataRoot(),'presets')
 end
 ensureDir(PRESET_DIR);return PRESET_DIR
end
function api.presetDirectory() return presetDirectory() end
function api.presetList()
 local out={};local ok,files=pcall(function() return CS.System.IO.Directory.GetFiles(presetDirectory(),'*.abson') end)
 if ok and files then
  for i=0,files.Length-1 do
   local path=tostring(files[i]);local name=path:match('[^\\/]+$');if name then out[#out+1]=name end
  end
 end
 table.sort(out);return table.concat(out,'\n')
end
function api.presetOpen()
 local path=presetDirectory():gsub('\\','/')
 local ok,err=pcall(function() CS.UnityEngine.Application.OpenURL('file:///'..path) end)
 return ok,ok and path or tostring(err)
end
local function safePresetName(name)
 return type(name)=='string' and #name>0 and not name:find('[\\/]') and not name:find('%.%.',1,true) and name:lower():sub(-6)=='.abson'
end
function api.presetRead(name)
 if not safePresetName(name) then return nil,'bad_name' end
 local ok,text=pcall(function() return CS.System.IO.File.ReadAllText(joinPath(presetDirectory(),name)) end)
 return ok and text or nil,tostring(text)
end
function api.presetWrite(name,text)
 if not safePresetName(name) or type(text)~='string' then return false,'bad_input' end
 local ok,err=pcall(function() CS.System.IO.File.WriteAllText(joinPath(presetDirectory(),name),text) end)
 return ok,ok and presetDirectory() or tostring(err)
end
function api.presetDelete(name)
 if not safePresetName(name) then return false,'bad_name' end
 local ok,err=pcall(function() CS.System.IO.File.Delete(joinPath(presetDirectory(),name)) end)
 return ok,ok and presetDirectory() or tostring(err)
end
local old=rawget(_G,'__ABS_STUDIO08')
if old and old.safeRetire and old.stop then pcall(old.stop) end
api.safeRetire=true
rawset(_G,'__ABS_STUDIO08',api)
return true
]==]



