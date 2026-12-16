import json, sys
from lupa import LuaRuntime
import os
ROOT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')+os.sep

def make(side, fw, extra=''):
    lua=LuaRuntime(unpack_returned_tuples=True, register_eval=False)
    def py2lua(o):
        if isinstance(o,dict):
            t=lua.table()
            for k,v in o.items(): t[k]=py2lua(v)
            return t
        if isinstance(o,list):
            t=lua.table()
            for i,v in enumerate(o,1): t[i]=py2lua(v)
            return t
        return o
    def lua2py(o):
        if lupa_is_table(o):
            keys=list(o.keys())
            if keys and all(isinstance(k,int) for k in keys): return [lua2py(o[k]) for k in sorted(keys)]
            return {k:lua2py(o[k]) for k in keys}
        return o
    def lupa_is_table(o): return hasattr(o,'keys') and hasattr(o,'values')
    g=lua.globals()
    g.py_decode=lambda s: py2lua(json.loads(s))
    g.py_encode=lambda t: json.dumps(lua2py(t),sort_keys=True)
    g.py_read=lambda p: open(ROOT+p,encoding='utf-8').read() if __import__('os').path.exists(ROOT+p) else None
    prelude=r'''
IS_SERVER = %s
_time, _threads, _log, _events, _handlers, _cmds, _db = 0, {}, {}, {}, {}, {}, {}
json = { decode = py_decode, encode = py_encode }
function IsDuplicityVersion() return IS_SERVER end
function GetCurrentResourceName() return 'unique_skin' end
function LoadResourceFile(res, p) return py_read(p) end
function SaveResourceFile(res, p, data) _log[#_log+1] = {'save', p, data} return true end
function GetGameTimer() return _time end
Citizen = {}
function Citizen.Wait(ms) coroutine.yield(ms or 0) end
function Citizen.CreateThread(fn) local co = coroutine.create(fn); _threads[#_threads+1] = {co=co, wake=0}; end
Wait = Citizen.Wait
function pump(ms)
  local untilT = _time + ms
  while _time <= untilT do
    for i = #_threads, 1, -1 do
      local th = _threads[i]
      if th and _time >= th.wake then
        local ok, w = coroutine.resume(th.co)
        if not ok then print('THREAD ERROR', w) table.remove(_threads, i)
        elseif coroutine.status(th.co) == 'dead' then table.remove(_threads, i)
        else th.wake = _time + (w or 0) end
      end
    end
    _time = _time + 50
  end
end
function RegisterNetEvent(n) end
RegisterServerEvent = RegisterNetEvent
function AddEventHandler(n, fn) _handlers[n] = _handlers[n] or {}; table.insert(_handlers[n], fn) end
function TriggerEvent(n, ...) for _, fn in ipairs(_handlers[n] or {}) do fn(...) end end
function fire(n, src, ...) _G.source = src; for _, fn in ipairs(_handlers[n] or {}) do fn(...) end end
function TriggerClientEvent(n, src, ...) _events[#_events+1] = {n, src, ...} end
function TriggerServerEvent(n, ...) _events[#_events+1] = {'S:'..n, ...} end
function RegisterCommand(n, fn) _cmds[n] = fn end
function IsPlayerAceAllowed() return false end
RESOURCES = {}
function GetResourceState(r) return RESOURCES[r] or 'missing' end
EXPORTS = {}
exports = setmetatable({}, { __index = function(_, res)
  return setmetatable({}, { __index = function(_, fn)
    return function(_, ...)
      local r = EXPORTS[res]
      if not r or not r[fn] then error('no export '..res..':'..fn) end
      return r[fn](...)
    end
  end })
end })
EXPORTS.oxmysql = { query = function(sql, params, cb) _db[#_db+1] = {sql, params}; if cb then cb(_dbRows or {}) end end }
''' % ('true' if side=='server' else 'false')
    lua.execute(prelude)
    lua.execute(extra)
    return lua

def load(lua, *files):
    for f in files:
        lua.execute(open(ROOT+f,encoding='utf-8').read().replace('\r',''))
