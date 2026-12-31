-- ABS 1.0.2: a passive screen-space canvas. No camera, cursor or timescale changes.
local mod={};local C=require('controls');local defs=C.defs
local L=require('locale');local T=L.t
local ui,drag,mouse,idx,builder,reopen
local labels={['104001']='源千代',['107002']='米沙',['107001']='西芙莉雅',['108005']='牛牛',['112002']='羊羊',['199001']='女主',['199002']='男主',['101010']='小玉',['101029']='小玉皮肤',['103002']='红宝石',['101014']='兰香子',['109002']='夏尔',['101007']='芃芃',['101008']='佩佩',['199003']='诺诺',['107003']='阿比',['108002']='璐璐卡',['108003']='米蒂',['101003']='寒悠悠',['102001']='莉莉',['108001']='忒拉拉',['109001']='未音',['199008']='枫糖',['111001']='法兰塔',['112001']='姬瑟贝露'}

local sections,order,sectionOf=C.sections,{},{}
for i,n in ipairs(C.order) do order[i]=n end
for pg,page in ipairs(sections) do for n=1,page.count do sectionOf[page.offset+n]=pg end end
-- UI mapping only. Do not reorder definitions, keys or save slots.
local letter=1
local function selectLetter(n)
 letter=n;drag=nil
 local skirtBase=sections[#sections].offset
 for row=1,8 do order[skirtBase+row]=C.skirtId(n,row) end
end
local function marked(text,on)
 return on and ('['..text..']') or text
end
-- Ellipsize whole UTF-8 characters before adding selection punctuation.
local function abbrev(s,limit)
 local chars,width={},0
 for ch in s:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
  chars[#chars+1]=ch;width=width+(#ch==1 and 1 or 2)
 end
 if width<=limit then return s end
 local last,tail=#chars,0
 while last>0 and tail<9 do tail=tail+(#chars[last]==1 and 1 or 2);last=last-1 end
 local first,cost=0,tail+2
 while first<last do
  cost=cost+(#chars[first+1]==1 and 1 or 2)
  if cost>limit then break end
  first=first+1
 end
 return table.concat(chars,'',1,first)..'…'..table.concat(chars,'',last+1)
end

local left,length=294,168
local function close(g)
 builder=nil;reopen=nil
 local old=ui;ui=nil;drag=nil;mouse=true
 if old then
  if old.root then pcall(g.invoke,old.root,'SetActive',{'System.Boolean'},false) end
  for _,obj in ipairs({old.root,old.font}) do pcall(g.invoke,old.Object,'Destroy',{'UnityEngine.Object'},obj) end
 end
end
local function layout(g)
 local h=g.invoke(ui.Screen,'get_height',{})
 local w=g.invoke(ui.Screen,'get_width',{})
 ui.h=h;ui.w=w;ui.s=math.min(1.8,math.min(h/700,math.max(1,h/920)),w/640);ui.s=math.max(.45,ui.s)
end
local function create(g)
 ui={};local u=ui;u.editorObjs={};u.buildingPreset=false
 for _,key in ipairs({'Object','GameObject','Canvas','RectTransform','Vector2','Color','Screen','Font','Text','Image'}) do
  u[key]=assert(g.find((key=='Text' or key=='Image') and 'UnityEngine.UI' or 'UnityEngine',key),key)
 end
 local function vec(x,y) return g.new(u.Vector2,{'System.Single','System.Single'},x,y) end
 local function put(obj,key,typ,v) g.invoke(obj,'set_'..key,{typ},v) end
 local function add(obj,k) return g.invoke(obj,'AddComponent',{'System.Type'},g.reflection_type(u[k])) end
 local function obj(k) return g.new(u.GameObject,{'System.String'},'ABS_'..k) end
 layout(g);local s=u.s
 u.root=obj('Panel');g.invoke(u.root,'SetActive',{'System.Boolean'},false)
 local cv=add(u.root,'Canvas');put(cv,'renderMode','UnityEngine.RenderMode',0);put(cv,'sortingOrder','System.Int32',29810)
 local parent=g.invoke(u.root,'get_transform',{})
 for _,family in ipairs(L.fonts[L.index]) do
  local ok,font=pcall(g.invoke,u.Font,'CreateDynamicFontFromOSFont',{'System.String','System.Int32'},family,math.floor(20*s))
  if ok and font then u.font=font;break end
 end
 if not u.font then u.font=assert(g.invoke(u.Font,'CreateDynamicFontFromOSFont',{'System.String','System.Int32'},'Microsoft YaHei',math.floor(20*s))) end
 local function color(r,b,c,a) return g.new(u.Color,{'System.Single','System.Single','System.Single','System.Single'},r,b,c,a or 1) end
 local accent=color(.271,.208,.455);local ink=color(.094,.137,.231);local grey=color(.224,.267,.365)
 local paper=color(1,.988,.961);local track=color(.60,.616,.698);local gold=color(.71,.541,.251)
 local anchor=vec(0,.5)
 -- Loading a whole canvas in one tick can exhaust the host callback budget.
 -- Only yield between complete items, never across a managed call or pcall.
 local count=0
 local function item(name,x,y,w,h,col,size,value)
  if builder and count>=6 then count=0;coroutine.yield() end
  count=count+1
  local o=obj(name);local ok,r=pcall(function()
   local a=add(o,size and 'Text' or 'Image');local rect=g.invoke(o,'GetComponent',{'System.Type'},g.reflection_type(u.RectTransform))
   g.invoke(rect,'SetParent',{'UnityEngine.Transform','System.Boolean'},parent,false)
   put(rect,'anchorMin','UnityEngine.Vector2',anchor);put(rect,'anchorMax','UnityEngine.Vector2',anchor)
   put(rect,'sizeDelta','UnityEngine.Vector2',vec(w*s,h*s));put(rect,'anchoredPosition','UnityEngine.Vector2',vec((x+w/2)*s,-y*s))
   put(a,'raycastTarget','System.Boolean',false);put(a,'color','UnityEngine.Color',col)
   if size then
    if L.index~=1 and (name:match('^Label') or name:match('^Group') or name:match('^Tab') or name=='Section' or name=='Help' or name=='SkirtHint') then size=math.min(size,12) end
    put(a,'font','UnityEngine.Font',u.font);put(a,'fontSize','System.Int32',math.floor(size*s+.5));put(a,'alignment','UnityEngine.TextAnchor',3);put(a,'horizontalOverflow','UnityEngine.HorizontalWrapMode',1);put(a,'text','System.String',value or '') end
   local result={rect=rect,a=a,obj=o}
   if not u.buildingPreset and name~='PresetTab' then u.editorObjs[#u.editorObjs+1]=o end
   return result
  end)
  if not ok then pcall(g.invoke,u.Object,'Destroy',{'UnityEngine.Object'},o);error(r) end
  return r
 end
 local warn=color(.67,.24,.09);local dim=color(.35,.37,.44);local tile=color(.863,.835,.953)
 local fill=color(.349,.259,.608);local plum=color(.22,.137,.412);local rail=color(.894,.898,.937)
 local styleOK=true
 local function bold(t,on)
  if styleOK then styleOK=pcall(put,t.a,'fontStyle','UnityEngine.FontStyle',on and 1 or 0) end
  return t
 end
 local function right(t) put(t.a,'alignment','UnityEngine.TextAnchor',5);return t end
 local function center(t) put(t.a,'alignment','UnityEngine.TextAnchor',4);return t end
 item('Card',22,-20,528,560,paper);item('Rail',22,-20,144,560,rail)
 item('Rule',22,-299,528,2,gold)
 bold(center(item('Brand',22,-274,144,32,accent,18,'◆ ABS')),true)
 center(item('Subtitle',22,-249,144,25,ink,14,T('身形工作台')))
 item('Trim',36,-227,116,1,gold)
 local mark=item('Mark',28,0,132,30,accent);local edge=item('Edge',28,0,3,30,gold)
 local tabs={}
 for i,sec in ipairs(sections) do tabs[i]=bold(item('Tab'..i,37,-207+30*(i-1),122,28,ink,14,string.format('%02d %s',i,T(sec.short))),true) end
 bold(item('LanguageTab',37,148,122,28,ink,14,L.index==4 and 'Language' or T('语言')..' / Language'),true)
 u.presetTab=bold(item('PresetTab',37,184,122,28,ink,14,T('预设管理')),true)
 item('LowerTrim',36,215,116,1,gold)
 center(item('Credit',22,239,144,24,ink,12,'By DouerGan.  ·  v1.0.2'));center(item('Version',22,263,144,24,grey,12,'v 1.0.2'))
 u.title=bold(item('Section',182,-277,115,34,ink,18),true)
 u.match=bold(right(item('SkirtCount',302,-277,232,30,accent,14,'')),true)
 u.hero=item('Hero',302,-277,159,26,grey,13);u.count=right(item('Page',460,-277,74,26,accent,14))
 u.save=item('Save',182,-250,230,24,accent,13);u.mode=right(item('Mode',419,-250,115,24,grey,13))
 u.help=item('Help',182,-226,352,23,grey,13)
 u.note=item('Hint',182,-202,352,24,ink,13)
 item('Min',left,-179,50,22,grey,12,'−450%');item('ZeroLabel',left+length*.32-5,-179,33,22,grey,12,'0')
 right(item('Max',left+length-52,-179,52,22,grey,12,'+450%'))
 u.rows={};u.groups={}
 local highlight=item('Selected',174,0,368,27,tile);local stripe=item('Focus',174,0,3,25,accent)
 for k=1,2 do
  local y=-154+(k-1)*135
  u.groups[k]=bold(item('Group'..k,182,y,109,26,accent,14),true)
  item('Line'..k,left,y,240,1,gold)
 end
 u.skirtButtons={}
 u.skirtLabel=bold(item('SkirtLabel',182,151,62,28,accent,14,T('裙摆组')),true)
 for n=1,8 do
  u.skirtButtons[n]=center(item('SkirtBank'..n,246+(n-1)*36,151,36,28,accent,14,''))
 end
 u.skirtHint=center(item('SkirtHint',182,187,352,26,ink,13,''))
 u.skirtTip=center(item('SkirtTip',182,220,352,24,grey,12,T('联调 + 分调 · 外扩、抬起分别限幅 · 退格归零当前项')))
 function u.skirtMode(on,mask)
  if u.hasSkirt~=on then
   for _,btn in ipairs(u.skirtButtons) do g.invoke(btn.obj,'SetActive',{'System.Boolean'},on) end
   for _,t in ipairs({u.skirtHint,u.skirtTip,u.skirtLabel,u.match}) do g.invoke(t.obj,'SetActive',{'System.Boolean'},on) end
   for _,t in ipairs({u.hero,u.count}) do g.invoke(t.obj,'SetActive',{'System.Boolean'},not on) end
   u.hasSkirt=on;u.lastLetter=nil
  end
  if not on or (u.lastLetter==letter and u.lastMask==mask) then return end
  local function has(n,r) local j=C.skirtId(n,r);return mask and mask:sub(j,j)=='1' end
  local total=0
  for n,btn in ipairs(u.skirtButtons) do
   local found=has(n,1) or has(n,5)
   if found then total=total+1 end
   local suffix=not mask and '…' or found and '' or '×'
   put(btn.a,'color','UnityEngine.Color',n==letter and plum or found and accent or dim)
   bold(btn,n==letter);u.text(btn,marked(string.char(64+n)..suffix,n==letter))
  end
  local key=string.char(64+letter)
  u.text(u.title,T('裙摆')..' / '..key)
  u.text(u.match,not mask and T('读取中') or total==0 and T('未匹配到裙摆骨骼') or T('已匹配 %d/8 组',total))
  local detail={T('当前 %s',key)}
  for i,side in ipairs({T('左'),T('中'),T('右')}) do
   local out,up=has(letter,i+1),has(letter,i+5)
   local state=not mask and T('读取中') or out and up and T('已匹配') or up and T('仅抬起') or out and T('仅外扩') or T('未匹配')
   detail[#detail+1]=side..': '..state
  end
  u.text(u.skirtHint,table.concat(detail,'   '));u.lastLetter=letter;u.lastMask=mask
 end

 local function build(i)
  local cy=-154+i*27+(i>4 and 27 or 0);local objects={}
  local function row(name,x,w,h,col,size,text)
   local t=item(name..i,x,cy,w,h,col,size,text);objects[#objects+1]=t.obj;return t
  end
  local label=row('Label',182,109,26,ink,13)
  local value=bold(right(row('Value',472,63,26,accent,14)),true)
  row('Track',left,length,6,track);local bar=row('Fill',left,1,6,fill)
  row('Zero',left+length*.32-1,2,14,ink)
  local dot=center(row('Thumb',left-12,24,27,plum,18,'●'))
  u.rows[i]={label=label,value=value,bar=bar,dot=dot,y=cy,objects=objects,active=true}
 end
 -- Build spare rows while the canvas is hidden; changing tabs is then cheap.
 local capacity=0
 for _,sec in ipairs(sections) do capacity=math.max(capacity,sec.count) end
 for i=1,capacity do build(i) end
 function u.page(pg,page)
  if u.pg==pg then return end
  for i=#u.rows+1,page.count do build(i) end
  for i,r in ipairs(u.rows) do
   local enabled=i<=page.count
   if r.active~=enabled then for _,o in ipairs(r.objects) do g.invoke(o,'SetActive',{'System.Boolean'},enabled) end;r.active=enabled end
  end
  local y=(207-30*(pg-1))*s
  put(mark.rect,'anchoredPosition','UnityEngine.Vector2',vec(94*s,y))
  put(edge.rect,'anchoredPosition','UnityEngine.Vector2',vec(29.5*s,y))
  for i,t in ipairs(tabs) do
   put(t.a,'color','UnityEngine.Color',i==pg and paper or ink)
   u.text(t,marked(string.format('%02d %s',i,T(sections[i].short)),i==pg))
  end
  u.text(u.title,T(page.name));u.text(u.count,string.format('%02d  /  %02d',pg,#sections))
  u.text(u.groups[1],T(page.first));u.text(u.groups[2],T(page.second));u.pg=pg
 end
 function u.text(t,v) if t.value~=v then put(t.a,'text','System.String',v);t.value=v end end
 function u.set(i,j,v,missing)
  local r=u.rows[i];local selected=order[idx]==j
  if r.v==v and r.j==j and r.sel==selected and r.miss==missing then return end
  local pos=length*C.pos(v);local zero=length*.32;local w=math.abs(pos-zero)
  local value=v==0 and '0%' or string.format('%+.1f%%',v):gsub('%.0%%','%%')
  local title=j<=120 and L.row(j,defs[j][2]) or T(C.banks[math.floor((j-121)/8)+1].side)
  u.text(r.label,marked(title,selected));u.text(r.value,missing=='reading' and T('读取中') or missing and T('未匹配') or value)
  if selected then
   put(highlight.rect,'anchoredPosition','UnityEngine.Vector2',vec(358*s,-r.y*s))
   put(stripe.rect,'anchoredPosition','UnityEngine.Vector2',vec(175.5*s,-r.y*s))
  end
  bold(r.label,selected);put(r.label.a,'color','UnityEngine.Color',missing and dim or selected and plum or ink)
  local alert=v>150 or v< -150
  put(r.value.a,'color','UnityEngine.Color',missing and dim or alert and warn or v==0 and grey or accent)
  put(r.dot.a,'color','UnityEngine.Color',missing and dim or alert and warn or plum)
  put(r.bar.a,'color','UnityEngine.Color',missing and dim or alert and warn or selected and plum or fill)
  put(r.bar.rect,'sizeDelta','UnityEngine.Vector2',vec(w*s,6*s));put(r.bar.rect,'anchoredPosition','UnityEngine.Vector2',vec((left+(zero+pos)/2)*s,-r.y*s));put(r.dot.rect,'anchoredPosition','UnityEngine.Vector2',vec((left+pos)*s,-r.y*s));r.v=v;r.j=j;r.sel=selected;r.miss=missing
 end
 -- Preset page: one .abson file is one slot; no hero ID is shown or stored.
 u.put=put;u.accent=accent;u.ink=ink;u.buildingPreset=true
 u.preset={active=false,files={},selected=1,scroll=0,focus=1,pending=nil,objs={},rows={}}
 local function pobj(t) u.preset.objs[#u.preset.objs+1]=t.obj;return t end
 pobj(item('PresetBg',22,-20,528,560,paper));pobj(item('PresetRail',22,-20,144,560,rail))
 u.preset.back=pobj(item('PresetBack',37,-207,122,28,ink,14,T('← 身形编辑')))
 u.preset.shared=#u.preset.objs
 pobj(item('PresetLanguage',37,148,122,28,ink,14,L.index==4 and 'Language' or T('语言')..' / Language'))
 pobj(item('PresetMark',28,184,132,30,accent))
 pobj(bold(item('PresetSelected',37,184,122,28,paper,14,marked(T('预设管理'),true)),true))
 pobj(bold(item('PresetTitle',182,-277,250,34,ink,18,T('身形预设 / 插槽')),true))
 u.preset.path=pobj(item('PresetPath',182,-246,352,24,grey,12,T('目录：')..'ABS Studio\\presets'))
 u.preset.info=pobj(item('PresetInfo',182,-218,352,24,accent,13,T('每个 .abson 文件就是一个身形插槽')))
 for i=1,8 do
  local y=-176+(i-1)*38
  u.preset.rows[i]=pobj(item('PresetRow'..i,190,y,326,30,ink,14,''));u.preset.rows[i].y=y
 end
 u.preset.hint=pobj(item('PresetHint',182,128,352,23,grey,12,''))
 u.preset.apply=pobj(item('PresetApply',182,158,55,28,plum,13,T('应用')))
 u.preset.overwrite=pobj(item('PresetOverwrite',241,158,55,28,plum,13,T('覆盖')))
 u.preset.new=pobj(item('PresetNew',300,158,55,28,plum,13,T('新建')))
 u.preset.zero=pobj(item('PresetZero',359,158,55,28,plum,13,T('全0')))
 u.preset.delete=pobj(item('PresetDelete',418,158,55,28,plum,13,T('删除')))
 u.preset.refresh=pobj(item('PresetRefresh',477,158,57,28,plum,13,T('刷新')))
 u.preset.open=pobj(item('PresetOpen',182,190,90,28,plum,12,T('打开目录')))
 u.preset.status=pobj(bold(item('PresetStatus',182,235,352,56,warn,12,''),true))
 u.preset.captions={T('应用'),T('覆盖'),T('新建'),T('全0'),T('删除'),T('刷新'),T('打开目录')}
 put(u.preset.status.a,'horizontalOverflow','UnityEngine.HorizontalWrapMode',0)
 for _,r in ipairs(u.preset.rows) do put(r.a,'supportRichText','System.Boolean',false) end
 put(u.preset.status.a,'supportRichText','System.Boolean',false)
 -- Share the background, rail and editor link; no language action is a preset operation.
 u.lang={objs={},rows={},choice=L.index}
 local function langItem(...)
  local t=item(...);u.lang.objs[#u.lang.objs+1]=t.obj;return t
 end
 langItem('LanguageMark',28,148,132,30,accent)
 bold(langItem('LanguageSelected',37,148,122,28,paper,14,marked(T('语言'),true)),true)
 langItem('LanguagePresets',37,184,122,28,ink,14,T('预设管理'))
 bold(langItem('LanguageTitle',182,-277,352,34,ink,19,T('界面语言')),true)
 langItem('LanguageCurrent',182,-237,352,28,accent,14,T('当前语言：%s',L.names[L.index]))
 for i=1,#L.codes do
  local y=-164+(i-1)*56
  local row=langItem('LanguageRow'..i,190,y,330,44,ink,17,'')
  row.y=y;u.lang.rows[i]=row
 end
 u.lang.apply=bold(langItem('LanguageApply',190,84,330,36,plum,16,''),true)
 u.lang.hint=langItem('LanguageHint',182,135,352,30,ink,13,'')
 u.lang.leave=langItem('LanguageLeave',182,166,352,30,grey,12,'')
 u.lang.status=langItem('LanguageStatus',182,224,352,36,accent,13,'')
 for _,o in ipairs(u.lang.objs) do g.invoke(o,'SetActive',{'System.Boolean'},false) end
 u.buildingPreset=false
 u.preset.buttons={u.preset.apply,u.preset.overwrite,u.preset.new,u.preset.zero,u.preset.delete,u.preset.refresh,u.preset.open}
 for _,o in ipairs(u.preset.objs) do g.invoke(o,'SetActive',{'System.Boolean'},false) end
 if builder then coroutine.yield() end
end
local function pointer(g)
 local c=g.find('UnityEngine','Cursor');if not c or not g.invoke(c,'get_visible',{}) or g.invoke(c,'get_lockState',{})==1 then return end
 local p=g.invoke(g.find('UnityEngine','Input'),'get_mousePosition',{})
 return g.get(p,'x')/ui.s,(ui.h/2-g.get(p,'y'))/ui.s
end
local function startPanel(g)
 if coroutine and coroutine.create and coroutine.resume and coroutine.yield and coroutine.status then
  builder=coroutine.create(function() create(g) end)
 else create(g) end
 mouse=true
end
function mod.loading() return builder~=nil end
mod.close=close
function mod.start(ctx)
 selectLetter(1);idx=1;mouse=true
end
function mod.tick(ctx,dt,id,vals,adjust,focused,typing,save,mask,toggle,action,fast,confirm,reset,allow,b,presetToggle,presetApi,toJson,fromJson)
 local g=ctx.game;local down=ctx.key_down
 if not focused then close(g);return false end
 if toggle then
  if ui or builder then close(g);return false end
  startPanel(g)
 end
 if not ui and not builder and presetToggle then startPanel(g) end
 if builder then
  local ok,err=coroutine.resume(builder)
  if not ok then close(g);error(err) end
  if coroutine.status(builder)~='dead' then return true end
  builder=nil
 end
 if not ui then return false end
 if not ui.presented then g.invoke(ui.root,'SetActive',{'System.Boolean'},true);ui.presented=true end
 local function ptext(t,v) if t and t.value~=v then ui.put(t.a,'text','System.String',v);t.value=v end end
 local function safeCall(fn,...)
  if type(fn)~='function' then return false,nil end
  local ok,a,b=pcall(fn,...)
  return ok and a~=false,a,b
 end
 local p=ui.preset
 local function cancel()
  p.pending=nil;ptext(p.status,'')
 end
 local switched=ui.id~=id
 if switched then
  ui.id=id;drag=nil;mouse=true;cancel()
  ui.text(ui.hero,(L.index==1 and labels[id] or T('角色'))..'   /   '..id)
 end
 -- Sample the edge every tick, including while the cursor is locked or typing.
 -- A single press cannot simultaneously dispatch a mouse and keyboard confirmation.
 local hit=down(1);local pressed=hit and not mouse;mouse=hit
 local can,x,y=false,nil,nil
 if allow and (pressed or drag or ui.pointerActive==nil or (ui.probe or 0)<=0) then
  local ok,px,py=pcall(pointer,g);can=ok and px~=nil and py~=nil
  ui.pointerActive=can;ui.probe=.05
  if can then x,y=px,py end
 else ui.probe=(ui.probe or 0)-dt end
 ui.pointerActive=allow and ui.pointerActive or false
 local click=pressed and can and not typing() and not switched
 if not hit or not can or (drag and typing()) then drag=nil end
 if ui.h~=g.invoke(ui.Screen,'get_height',{}) or ui.w~=g.invoke(ui.Screen,'get_width',{}) then close(g);return true end

 local function pvisible(on,language)
  cancel()
  ui.lang.active=language or false;ui.preset.active=on and not language;drag=nil
  ui.pg=nil;ui.hasSkirt=nil;ui.lastLetter=nil;ui.bindings=nil
  for _,r in ipairs(ui.rows) do r.active=not on end
  ui.text(ui.presetTab,marked(T('预设管理'),on))
  for _,o in ipairs(ui.editorObjs) do g.invoke(o,'SetActive',{'System.Boolean'},not on) end
  for i,o in ipairs(ui.preset.objs) do
   g.invoke(o,'SetActive',{'System.Boolean'},on and (not language or i<=ui.preset.shared))
  end
  for _,o in ipairs(ui.lang.objs) do g.invoke(o,'SetActive',{'System.Boolean'},ui.lang.active) end
  ui.put(ui.presetTab.a,'color','UnityEngine.Color',on and ui.accent or ui.ink)
 end
 local function plist()
  cancel()
  local ok,raw=safeCall(presetApi and presetApi.list)
  raw=(ok and type(raw)=='string') and raw or ''
  ui.preset.files={}
  if type(raw)=='string' then for line in raw:gmatch('[^\r\n]+') do if line:match('%.abson$') then ui.preset.files[#ui.preset.files+1]=line end end end
  table.sort(ui.preset.files);if ui.preset.selected>#ui.preset.files then ui.preset.selected=#ui.preset.files end;if ui.preset.selected<1 then ui.preset.selected=1 end
 end
 local function pdraw()
  local total=#ui.preset.files
  if ui.preset.selected<1 then ui.preset.selected=1 end
  if total>0 and ui.preset.selected>total then ui.preset.selected=total end
  ui.preset.scroll=math.max(0,math.min(math.max(0,total-#ui.preset.rows),ui.preset.selected-1))
  for i,row in ipairs(ui.preset.rows) do
   local n=i+ui.preset.scroll;local name=ui.preset.files[n] or ''
   name=marked(abbrev(name,32),name~='' and n==ui.preset.selected)
   ui.text(row,name)
   ui.put(row.a,'color','UnityEngine.Color',n==ui.preset.selected and ui.accent or ui.ink)
  end
  ui.text(ui.preset.info,total>0 and T('预设 %d / %d',ui.preset.selected,total) or T('暂无预设 · 请选择新建'))
  for i,b in ipairs(ui.preset.buttons or {}) do
   ui.text(b,marked(ui.preset.captions[i],i==ui.preset.focus))
   ui.put(b.a,'color','UnityEngine.Color',i==ui.preset.focus and ui.accent or ui.ink)
  end
 end
 local function presetName(zero)
  local stamp
  local ok,v=pcall(function() return os and os.date and os.date('%Y%m%d_%H%M%S') end)
  stamp=ok and v or tostring(math.floor((os and os.clock and os.clock() or 0)*1000))
  local base='ABS_预设_'..tostring(id)..'_'..stamp
  local name=base..'.abson';local n=2
  while ui.preset.files and table.concat(ui.preset.files,'|'):find(name,1,true) do name=base..'_'..n..'.abson';n=n+1 end
  return name
 end
 local function pcreate(zero)
  local name=presetName(zero);local data
  if zero then local a={};for i=1,#defs do a[i]=0 end;data=toJson(a,true) else data=toJson(vals) end
  if presetApi and presetApi.write then
   local ok=safeCall(presetApi.write,name,data)
   if ok then plist();for i,v in ipairs(ui.preset.files) do if v==name then ui.preset.selected=i end end;pdraw();ptext(ui.preset.status,zero and T('已新建全0预设：')..name or T('已新建：')..name)
   else ptext(ui.preset.status,T('新建失败：未写入文件')) end
  end
 end
 local function pnew() pcreate(false) end
 local function pzero() pcreate(true) end
 local function papply()
  local name=ui.preset.files[ui.preset.selected];if not name or not presetApi or not presetApi.read then ptext(ui.preset.status,T('请先选择 .abson 文件'));return end
  local ok,text=safeCall(presetApi.read,name)
   if not ok or type(text)~='string' then ptext(ui.preset.status,T('读取失败：文件未删除'));return end
   local parsed,nextv,found=safeCall(fromJson,text,vals)
  if not parsed then nextv=nil end
  if not nextv then ptext(ui.preset.status,T('文件可读但没有有效身形参数'));return end
  for i=1,#defs do adjust(i,nextv[i] or 0) end
  ptext(ui.preset.status,T('已应用：%s（%d 项）',name,found))
 end
 local function psave()
  local name=ui.preset.files[ui.preset.selected];if not name then ptext(ui.preset.status,T('没有选中的预设，请先新建'));return end
  local ok=safeCall(presetApi and presetApi.write,name,toJson(vals))
  if ok then ptext(ui.preset.status,T('已覆盖：')..name) else ptext(ui.preset.status,T('写入失败，原文件未改动')) end
 end
 local function pdelete()
  local name=ui.preset.files[ui.preset.selected];if not name then ptext(ui.preset.status,T('没有选中的预设'));return end
  local ok=safeCall(presetApi and presetApi.delete,name)
  if ok then plist();pdraw();ptext(ui.preset.status,T('已删除：')..name) else ptext(ui.preset.status,T('删除失败：原文件未改动')) end
 end
 local function openPreset()
  if not ui.preset.active then
   cancel();ui.preset.focus=1;plist();pdraw()
   if presetApi and presetApi.directory then local ok,path=safeCall(presetApi.directory);if ok then ptext(ui.preset.path,T('目录：')..tostring(path)) end end
   ui.text(p.hint,T('↑↓选择预设 · ←→选择操作 · %s确认',b[8].label))
   pvisible(true)
  end
 end
 local lang=ui.lang
 local function drawLanguage()
  for i,row in ipairs(lang.rows) do
   local name=L.options[L.index][i]
   ui.text(row,marked(string.format('%02d   %s',i,name),i==lang.choice)..(i==L.index and '   *' or ''))
   ui.put(row.a,'color','UnityEngine.Color',i==lang.choice and ui.accent or ui.ink)
  end
  ui.text(lang.apply,b[8].label..'   '..T('应用'))
  ui.text(lang.hint,T('方向键选择 · %s 应用',b[8].label))
  ui.text(lang.leave,T('%s / %s 切页，离开本页取消选择',b[2].label,b[3].label))
 end
 local function openLanguage()
  if lang.active then return end
  pvisible(true,true);lang.choice=L.index;ui.text(lang.status,'');drawLanguage()
 end
 local function switchPage(step)
  local total=#sections+2
  local current=lang.active and total or p.active and total-1 or sectionOf[idx]
  local target=(current-1+step)%total+1
  if target==total then openLanguage()
  elseif target==total-1 then openPreset()
  else
   if p.active or lang.active then pvisible(false) end
   idx=sections[target].offset+1
  end
 end
 -- Pending confirmations belong to this panel instance, never to the save file.
 -- Both devices call the same dispatcher. Names below are always the raw filenames.
 local function selectTarget(file,op)
  file=math.max(1,math.min(math.max(1,#p.files),file))
  op=math.max(1,math.min(#p.buttons,op))
  if file~=p.selected or op~=p.focus then cancel() end
  p.selected=file;p.focus=op;pdraw()
 end
 local function runOperation(op)
  local name=p.files[p.selected]
  if op==1 or op==2 or op==5 then
   if not name then cancel();ptext(p.status,T('请先选择预设'));return end
   local token=p.pending
   if not token or token.hero~=id or token.file~=name or token.op~=op then
    cancel();p.pending={hero=id,file=name,op=op}
    local display=abbrev(name:gsub('%.abson$',''),32)
    local prompt=T(op==1 and '再次确认应用「%s」，未保存的调整会丢失。' or op==2 and '再次确认覆盖「%s」。' or '再次确认删除「%s」。',display)
    ptext(p.status,prompt);return
   end
  end
  cancel() -- consume before any operation that can fail or raise
  if op==1 then papply()
  elseif op==2 then psave()
  elseif op==3 then pnew()
  elseif op==4 then pzero()
  elseif op==5 then pdelete()
  elseif op==6 then plist();pdraw();ptext(p.status,T('已刷新预设列表'))
  elseif op==7 then
   local ok=safeCall(presetApi and presetApi.open)
   ptext(p.status,ok and T('已请求打开预设目录') or T('打开目录失败，请手动访问存储目录'))
  end
 end
 if reopen then
  openLanguage();ui.text(lang.status,T(reopen));reopen=nil;return true
 end
 if click and x>=28 and x<=160 and math.abs(y-148)<=15 then
  openLanguage();return true
 end
 if presetToggle then cancel();openPreset();confirm=false;click=false end
 if action=='prev' or action=='next' then
  drag=nil;switchPage(action=='prev' and -1 or 1);action=nil;confirm=false;click=false
 end
 if lang.active then
  local step=({before=-1,after=1,dec=-1,inc=1})[action]
  if step then
   lang.choice=(lang.choice-1+step)%#L.codes+1;confirm=false
   ui.text(lang.status,'');drawLanguage()
  elseif click then
   confirm=false
   if x>=28 and x<=160 then
    if math.abs(y+207)<=15 then pvisible(false)
    elseif math.abs(y-184)<=15 then openPreset() end
   elseif x>=182 and x<=534 then
    for i,row in ipairs(lang.rows) do
     if math.abs(y-row.y)<=22 then lang.choice=i;ui.text(lang.status,'');drawLanguage();return true end
    end
    confirm=math.abs(y-84)<=18
   end
  end
  if confirm then
   local code=L.codes[lang.choice]
   local ok,saved=safeCall(presetApi and presetApi.language,code)
   local message=ok and saved==true and '语言已保存' or '仅本次生效，语言设置未能保存'
   if lang.choice==L.index then ui.text(lang.status,T(message))
   else
    -- Static labels and the OS font are built together, in the original frame batches.
    L.set(code);close(g);reopen=message;startPanel(g)
   end
  end
  if builder or lang.active or p.active then return true end
  click=false;confirm=false;action=nil;reset=false
 end
 if p.active then
  if switched then cancel();pdraw();return true end
  if action=='before' or action=='after' then
   selectTarget(p.selected+(action=='before' and -1 or 1),1)
  elseif action=='dec' or action=='inc' then
   selectTarget(p.selected,p.focus+(action=='dec' and -1 or 1))
  elseif click then
   if x>=28 and x<=160 and math.abs(y+207)<=15 then
    pvisible(false);ui.page(sectionOf[idx],sections[sectionOf[idx]])
   elseif x>=182 and x<=534 then
    for i,row in ipairs(p.rows) do
     if p.files[i+p.scroll] and math.abs(y-row.y)<=15 then selectTarget(i+p.scroll,1);return true end
    end
    local op
    if math.abs(y-158)<=14 then
     local col=math.floor((x-182)/59)
     if col<=5 and (x-182)%59<55 then op=col+1 end
    elseif math.abs(y-190)<=14 and x<262 then op=7 end
    if op then selectTarget(p.selected,op);runOperation(op) end
   end
  elseif confirm then runOperation(p.focus) end
  if p.active then return true end
  click=false;confirm=false;action=nil
 end

 local function missing(j)
  if j>120 and not mask then return 'reading' end
  return mask and mask:sub(j,j)=='0'
 end
 local function editable(j) return j<=120 or (mask and mask:sub(j,j)=='1') end
 if action or reset or confirm then drag=nil end
 if confirm and sectionOf[idx]==#sections and not switched then selectLetter(letter%8+1);click=false end

 if reset and not switched and editable(order[idx]) then drag=nil;adjust(order[idx],0) end
 if action and not switched then
  drag=nil
  if action=='before' or action=='after' then idx=(idx-1+(action=='before' and -1 or 1))%#order+1
  else
   local delta=({inc=1,dec=-1})[action]
   if delta and editable(order[idx]) then adjust(order[idx],vals[order[idx]]+delta*(fast and 10 or 1)) end
  end
 end
 local pg=sectionOf[idx];local page=sections[pg];local offset=page.offset
 ui.page(pg,page)
 ui.text(ui.mode,ui.pointerActive and T('鼠标 / 键盘') or T('键盘模式'))
 if click and x>=28 and x<=160 then
  drag=nil
  if math.abs(y-184)<=15 then openPreset()
  else
   for i,sec in ipairs(sections) do
    if math.abs(y+207-30*(i-1))<15 then
     pg=i;page=sec;offset=sec.offset;idx=offset+1;ui.page(pg,page);break
    end
   end
  end
 elseif click and pg==#sections and x>=246 and x<534 and math.abs(y-151)<=14 then
  selectLetter(math.floor((x-246)/36)+1)
 elseif click and x>=174 and x<=542 then
  for i=1,page.count do
   if math.abs(y-ui.rows[i].y)<=13.5 then
    idx=offset+i
    if x>=left-3 and x<=left+length+3 and editable(order[idx]) then drag=order[idx] end
    break
   end
  end
 end
 if drag and editable(drag) then adjust(drag,C.value((x-left)/length)) else drag=nil end

 if ui.preset.active then return true end
 ui.skirtMode(pg==#sections,mask)
 if ui.helpPage~=pg or ui.confirmKey~=b[8] or ui.bindings~=b[2] or ui.inc~=b[7] or ui.next~=b[3] or ui.dec~=b[6] then
  if pg==#sections then
   ui.text(ui.help,T('↑↓ 选择 · ←→ 调整 · %s 换组 · 右 Shift 加速',b[8].label))
  else
   ui.text(ui.help,T('%s/%s 翻页 · ↑↓ 选择 · ←→ 调整 · 右Shift 加速',b[2].label,b[3].label))
  end
  ui.helpPage=pg;ui.confirmKey=b[8];ui.bindings=b[2];ui.inc=b[7];ui.next=b[3];ui.dec=b[6]
 end
 for i=1,page.count do local j=order[offset+i];ui.set(i,j,vals[j],missing(j)) end
 local j=order[idx]
 local msg=pg==#sections and not mask and T('读取中') or missing(j) and T('未匹配：当前服装不支持此项') or (vals[j]>80 or vals[j]< -45) and T('大幅调节，注意衣物接缝与拉伸') or T(defs[j][6])
 ui.text(ui.note,msg)
 ui.text(ui.save,'ABS 1.0.2  /  '..save)
 return true
end
return mod
