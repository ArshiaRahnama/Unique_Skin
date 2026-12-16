Bridge = Bridge or {}

local function started(res)
  local s = GetResourceState(res)
  return s == 'started' or s == 'starting'
end
Bridge.started = started

function Bridge.detect()
  local want = tostring(Config.Framework or 'auto'):lower()
  if want == 'esx' or want == 'esx_old' or want == 'qb' then return want end
  if started('qb-core') then return 'qb' end
  if started('es_extended') then
    local ok, obj = pcall(function() return exports['es_extended']:getSharedObject() end)
    if ok and obj then return 'esx' end
    return 'esx_old'
  end
  if started('essentialmode') then return 'esx_old' end
  return nil
end

function Bridge.fw()
  if not Bridge._fw then Bridge._fw = Bridge.detect() end
  return Bridge._fw
end

function Bridge.core()
  if Bridge._core then return Bridge._core end
  local fw, obj = Bridge.fw(), nil
  if fw == 'qb' then
    local ok, o = pcall(function() return exports['qb-core']:GetCoreObject() end)
    obj = ok and o or nil
  elseif fw == 'esx' then
    local ok, o = pcall(function() return exports['es_extended']:getSharedObject() end)
    obj = ok and o or nil
  end
  if not obj and (fw == 'esx' or fw == 'esx_old') then
    TriggerEvent('esx:getSharedObject', function(o) obj = o end)
  end
  Bridge._core = obj
  return obj
end

function Bridge.await(timeout)
  local untilTime = GetGameTimer() + (timeout or 60000)
  while GetGameTimer() < untilTime do
    if Bridge.fw() and Bridge.core() then return true end
    Citizen.Wait(250)
  end
  return false
end

function Bridge.debug(...)
  if Config.Debug then print('^5[unique_skin]^7', ...) end
end
