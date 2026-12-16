import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import *

NATIVES=r'''
CALLS = {}
local function rec(n, ret) return function(...) CALLS[n] = (CALLS[n] or 0) + 1; _last = _last or {}; _last[n] = {...}; return ret end end
for _, n in ipairs({'SetPedHeadBlendData','SetPedEyeColor','SetPedHairColor','SetPedFaceFeature','SetPedComponentVariation','ClearPedProp','SetPedPropIndex','SetPedHeadOverlay','SetPedHeadOverlayColor','RequestModel','SetPlayerModel','SetModelAsNoLongerNeeded','SetPedDefaultComponentVariation','SetEntityHealth'}) do _G[n] = rec(n) end
local model = 1
function GetHashKey(s) return s == 'mp_f_freemode_01' and 2 or 1 end
function PlayerPedId() return 100 end
function PlayerId() return 1 end
function GetEntityModel() return model end
function HasModelLoaded() return true end
function SetPlayerModel(_, h) model = h; CALLS.SetPlayerModel = (CALLS.SetPlayerModel or 0) + 1 end
function GetEntityHealth() return 200 end
function GetNumberOfPedDrawableVariations(ped, id) return 50 + id end
function GetNumberOfPedTextureVariations(ped, id, d) return 7 end
function GetNumberOfPedPropDrawableVariations(ped, id) return 30 end
function GetNumberOfPedPropTextureVariations(ped, id, d) return 5 end
function GetPedHeadOverlayNum(id) return 20 end
'''
lua=make('client','x'); lua.execute(NATIVES)
lua.execute("RESOURCES['qb-core']='started'")
load(lua,'config.lua','shared/locale.lua','bridge/shared.lua','bridge/client.lua','bridge/skinchanger.lua')
assert lua.eval('Bridge.fw()')=='qb' and lua.eval('Bridge.builtinActive()') is True

# getData: structure the menu relies on
lua.execute("local c, m; TriggerEvent('skinchanger:getData', function(a, b) c, m = a, b end); COMP, MAX = c, m")
n=lua.eval('#COMP'); print('components:',n)
assert n>=90
names=set(lua.eval("(function() local t={} for i,c in ipairs(COMP) do t[c.name]=c end return t end)()").keys())
for need in ['sex','mom','dad','tshirt_1','tshirt_2','torso_1','arms','arms_2','pants_1','helmet_1','glasses_1','hair_1','hair_2','hair_color_1','beard_1','nose_1','chin_4','neck_thickness','bodyb_4','eye_color']:
    assert need in names, need
labels=set(json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','locales','en.json')))['labels'].keys())
print('UI labels not provided by built-in skinchanger:', sorted(labels-names))
print('built-in components without a UI label:', sorted(names-labels))
assert lua.eval("MAX.torso_1")==60 and lua.eval("MAX.torso_2")==6 and lua.eval("MAX.helmet_1")==29 and lua.eval("MAX.nose_1")==10
assert lua.eval("(function() for _,c in ipairs(COMP) do if c.name=='helmet_1' then return c.componentId end end end)()")==0
assert lua.eval("(function() for _,c in ipairs(COMP) do if c.name=='torso_2' then return c.textureof end end end)()")=='torso_1'

# change a value -> natives are applied, getSkin reflects it
lua.execute("TriggerEvent('skinchanger:change','torso_1', 44)")
lua.execute("local s; TriggerEvent('skinchanger:getSkin', function(x) s = x end); SKIN = s")
assert lua.eval("SKIN.torso_1")==44 and lua.eval("CALLS.SetPedComponentVariation")>0
# props: -1 clears, >=0 sets
lua.execute("TriggerEvent('skinchanger:change','helmet_1', -1)"); assert lua.eval("CALLS.ClearPedProp")>0
lua.execute("TriggerEvent('skinchanger:change','glasses_1', 3)"); assert lua.eval("CALLS.SetPedPropIndex")>0
# loadSkin with a female skin swaps the model once
lua.execute("done=false; TriggerEvent('skinchanger:loadSkin', {sex=1, hair_1=9, unknown_key=3}, function() done=true end)")
lua.execute("pump(500)")
assert lua.eval("done") is True and lua.eval("CALLS.SetPlayerModel")==1
lua.execute("local s; TriggerEvent('skinchanger:getSkin', function(x) s = x end); SKIN = s")
assert lua.eval("SKIN.sex")==1 and lua.eval("SKIN.hair_1")==9 and lua.eval("SKIN.unknown_key") is None
# loadClothes merges
lua.execute("TriggerEvent('skinchanger:loadClothes', SKIN, {bproof_1=11, bproof_2=2})")
lua.execute("local s; TriggerEvent('skinchanger:getSkin', function(x) s = x end); SKIN2 = s")
assert lua.eval("SKIN2.bproof_1")==11 and lua.eval("SKIN2.hair_1")==9
# inactive when a real skinchanger exists (ESX)
lua=make('client','x'); lua.execute(NATIVES); lua.execute("RESOURCES['es_extended']='started' RESOURCES['skinchanger']='started' EXPORTS['es_extended']={getSharedObject=function() return {} end}")
load(lua,'config.lua','shared/locale.lua','bridge/shared.lua','bridge/client.lua','bridge/skinchanger.lua')
assert lua.eval('Bridge.builtinActive()') is False
lua.execute("got=false; TriggerEvent('skinchanger:getSkin', function() got=true end)"); assert lua.eval('got') is False
print('built-in skinchanger OK')

# ---------- client main: loads, menu opens, NUI payload has locales ----------
lua=make('client','x'); lua.execute(NATIVES)
lua.execute(r'''
RESOURCES['qb-core']='started'
NUI = {}
function SendNUIMessage(m) NUI[#NUI+1] = m end
function SetNuiFocus() end
function RegisterNUICallback(n, fn) NUICB = NUICB or {}; NUICB[n] = fn end
function CreateCam() return 1 end function DoesCamExist() return true end
function SetCamActive() end function RenderScriptCams() end function SetCamRot() end function SetEntityHeading() end
function GetPedPropIndex() return -1 end function IsEntityDead() return false end function GetPlayerPed() return 1 end
function DisableControlAction() end function GetEntityCoords() return {x=0.0,y=0.0,z=0.0} end
function SetCamCoord() end function PointCamAtCoord() end
function exports_register() end
_G.exports = setmetatable({}, { __call = function(self, name, fn) REG = REG or {}; REG[name] = fn end, __index = exports })
EXPORTS['qb-core'] = { GetCoreObject = function() return { Functions = { GetPlayerData = function() return { job = { name = 'nojob' } } end } } end }
''')
load(lua,'config.lua','shared/locale.lua','bridge/shared.lua','bridge/client.lua','bridge/skinchanger.lua','client/main.lua')
lua.execute("pump(1000)")
lua.execute("TriggerEvent('esx_skin:openMenu', function() end, function() end)")
lua.execute("pump(500)")
msg=lua.eval("NUI[#NUI]")
assert msg['type']=='show' and msg['mode']=='full' and msg['allowSwitch'] is True and msg['lang']=='en'
assert 'en' in msg['locales'].keys() and 'fa' in msg['locales'].keys() and len(list(msg['elements'].values()))>=90
assert lua.eval("REG ~= nil and REG.OpenMenu ~= nil") is True
# whitelist for 'nojob' hides configured values
lua.execute("RES=nil; NUICB.skin_change({name='torso_1', value=31}, function(r) RES=r end)")
res=lua.eval("RES"); print('whitelist result:',dict(res.items()))
print('client main OK')
