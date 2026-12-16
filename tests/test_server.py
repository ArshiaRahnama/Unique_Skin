import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import *

def server(setup):
    lua=make('server','x'); lua.execute(setup)
    load(lua,'config.lua','shared/locale.lua','bridge/shared.lua','bridge/server.lua','server/main.lua')
    lua.execute('pump(3000)'); return lua
def evs(lua,name): return [e for e in lua.eval('_events').values() if e[1]==name or e[1]=='S:'+name]
def dbs(lua): return list(lua.eval('_db').values())

# ---------- locale ----------
lua=make('server','x'); load(lua,'config.lua','shared/locale.lua')
assert lua.eval("L('chat.no_permission')").startswith('You do not')
assert lua.eval("L('chat.no_permission', nil, 'fa')").startswith('شما')
assert lua.eval("L('chat.framework', {fw='QBCore'})")=='Unique Skin running on QBCore.'
assert lua.eval("L('nope.key')")=='nope.key' and lua.eval("#Locale.order")==2
print('locale OK')

# ---------- QBCore ----------
lua=server(r'''
RESOURCES['qb-core']='started'
local core = { Functions = {
  GetPlayer = function(src) return ({[7]={PlayerData={citizenid='ABC123',job={name='police'}}}})[src] end,
  HasPermission = function(src, grp) return src == 7 and (grp == 'admin' or grp == 'mod') end } }
EXPORTS['qb-core'] = { GetCoreObject = function() return core end }
''')
assert lua.eval('Bridge.fw()')=='qb'
assert any('CREATE TABLE IF NOT EXISTS `unique_skins`' in d[1] for d in dbs(lua))
lua.execute("fire('esx_skin:save', 7, {sex=1, hair_1=4})")
last=dbs(lua)[-1]; assert 'INSERT INTO `unique_skins`' in last[1] and last[2]['@id']=='ABC123'
n=len(dbs(lua)); lua.execute("fire('esx_skin:save', 7, {sex=5}) fire('esx_skin:save', 7, 'x') fire('esx_skin:save', 99, {sex=0})")
assert len(dbs(lua))==n, 'invalid skin must not hit the db'
assert lua.eval("Bridge.hasPermission(7,'skin')") is True and lua.eval("Bridge.isAdmin(7)") is False
lua.execute("_dbRows = { { skin = '{\"sex\":1,\"hair_1\":4}' } }")
lua.execute("fire('unique_skin:cb', 7, 'unique_skin:getPlayerSkin', 1)")
r=evs(lua,'unique_skin:cbResult'); assert r and r[-1][3]==1, r
lua.execute("_cmds['changevest'](7, {'x','y'})")
assert evs(lua,'QBCore:Notify'), 'qb notify'
print('QBCore server OK')

# ---------- ESX old ----------
lua=server(r'''
RESOURCES['es_extended']='started'
local xp = { identifier='steam:1', permission_level=5, job={name='nojob'} }
local core = { GetPlayerFromId=function(s) return s==3 and xp or nil end, RegisterServerCallback=function(n,f) _esxcb=_esxcb or {}; _esxcb[n]=f end }
AddEventHandler('esx:getSharedObject', function(cb) cb(core) end)
''')
assert lua.eval('Bridge.fw()')=='esx_old'
assert lua.eval("Bridge.hasPermission(3,'skin')") is True and lua.eval("Bridge.hasPermission(3,'saveskin')") is False
lua.execute("fire('esx_skin:save', 3, {sex=0})")
last=dbs(lua)[-1]; assert 'UPDATE users SET' in last[1] and last[2]['@id']=='steam:1'
assert lua.eval("_esxcb ~= nil and _esxcb['esx_skin:getPlayerSkin'] ~= nil") is True
lua.execute("_cmds['changevest'](3, {'1'})"); assert evs(lua,'esx:showNotification')
lua.execute("_cmds['skin'](3, {})"); assert evs(lua,'esx_skin:openSaveableMenu')
print('ESX old server OK')

# ---------- ESX Legacy ----------
lua=server(r'''
RESOURCES['es_extended']='started'
local xp = { identifier='char1:abc', job={name='ambulance'}, getGroup=function() return 'admin' end }
local core = { GetPlayerFromId=function(s) return s==5 and xp or nil end, RegisterServerCallback=function() end }
EXPORTS['es_extended'] = { getSharedObject = function() return core end }
''')
assert lua.eval('Bridge.fw()')=='esx'
assert lua.eval("Bridge.hasPermission(5,'skin')") is True        # admin >= admin
assert lua.eval("Bridge.isAdmin(5)") is False                    # admin < superadmin
lua.execute("fire('esx_skin:save', 5, {sex=1})"); assert 'UPDATE users' in dbs(lua)[-1][1]
# forced framework via config
lua=make('server','x'); lua.execute("RESOURCES['qb-core']='started' RESOURCES['es_extended']='started'")
load(lua,'config.lua'); lua.execute("Config.Framework='esx_old'"); load(lua,'shared/locale.lua','bridge/shared.lua')
assert lua.eval('Bridge.fw()')=='esx_old'
print('ESX Legacy server OK')
