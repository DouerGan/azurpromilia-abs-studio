-- One configurable hotkey: <prefix>_vk/_ctrl/_alt/_shift in config/<id>.ini, pressed once per key-down while the game
-- is focused and no text field is active. Same rules as camera.firstperson/hotkey.lua, with the prefix as a parameter.
local api={}
local modifiers={[0x10]=true,[0x11]=true,[0x12]=true,[0x5b]=true,[0x5c]=true,[0xa0]=true,[0xa1]=true,[0xa2]=true,[0xa3]=true,[0xa4]=true,[0xa5]=true}
local names={[192]='`',[219]='[',[221]=']',[8]='Backspace',[37]='←',[38]='↑',[39]='→',[40]='↓',[0x20]='Space',[0x09]='Tab',[0x24]='Home',[0x23]='End',[0x2d]='Insert',[0x2e]='Delete',[0xbb]='+',[0xbd]='-',[0x6b]='Num+',[0x6d]='Num-', [220]='\\'}
function api.binding(setting,prefix,default,fast)
 local key=setting(prefix..'_vk',default)
 local ctrl,alt,shift=setting(prefix..'_ctrl',false),setting(prefix..'_alt',false),setting(prefix..'_shift',false)
 local rshift=false
 if math.type(key)~='integer' or key<8 or key>254 or modifiers[key] or key==0x1b or (key==0x73 and alt) or (key==0x2e and ctrl and alt) then key=default;ctrl=false;alt=false;shift=fast or false end
 local name=key>=0x70 and key<=0x87 and 'F'..(key-0x6f) or (key>=0x30 and key<=0x39 or key>=0x41 and key<=0x5a) and string.char(key) or names[key] or string.format('VK %02X',key)
 return {key=key,ctrl=ctrl,alt=alt,shift=shift,rshift=rshift,label=(ctrl and 'Ctrl+' or '')..(alt and 'Alt+' or '')..(shift and 'Shift+' or '')..name,signature=key..':'..tostring(ctrl)..':'..tostring(alt)..':'..tostring(shift)..':'..tostring(rshift)}
end
local spec={
 {'toggle',192,false,false},
 {'prev',219,false,false},
 {'next',221,false,false},
 {'before',38,false,true},
 {'after',40,false,true},
 {'dec',37,false,true},
 {'inc',39,false,true},
 {'confirm',220,false,false},
}
function api.new()
 local bindings,refresh,was,mouse={},0,false,true
 local backheld=false
 return function(ctx,dt,focused,typing)
  local down=ctx.key_down
  refresh=refresh-dt
  if refresh<=0 then
   refresh=1
   mouse=ctx.setting('drag',true)
   for i,a in ipairs(spec) do
    local b=api.binding(ctx.setting,a[1],a[2],a[3])
    if not bindings[i] or b.signature~=bindings[i].signature then
     b.held=down(b.key);bindings[i]=b
    end
   end
  end
  local ctrl,alt,shift,rshift=down(17),down(18),down(0xA0),down(0xA1)
  local edit,toggle,preset,confirm,fast,reset
  for i,a in ipairs(spec) do
   local b=bindings[i];local held=down(b.key)
   local fastCandidate=(a[1]=='before' or a[1]=='after' or a[1]=='dec' or a[1]=='inc') and rshift and not b.rshift
   local match=focused and was and held and ctrl==b.ctrl and alt==b.alt and shift==b.shift and (rshift==b.rshift or fastCandidate)
   local fire=match and not b.held
   if not match then b.timer=nil
   elseif fire and a[4] then b.timer=.36
   elseif b.timer then b.timer=b.timer-dt;if b.timer<=0 then fire=true;b.timer=.082 end end
   b.held=held
   if fire then
    if i==1 then toggle=true
    elseif a[1]=='confirm' then confirm=true
    elseif a[1]=='preset' then preset=true
    else edit=edit or a[1];fast=fastCandidate end
   end
  end
  local back=focused and down(8)
  if back and not backheld then reset=true end
  backheld=back
  was=focused
  if (toggle or edit or preset or confirm or reset) and typing() then toggle=false;edit=nil;preset=nil;confirm=nil;fast=nil;reset=nil end
  return toggle,edit,preset,confirm,fast,reset,mouse,bindings
 end
end
return api
