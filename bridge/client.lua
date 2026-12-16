Bridge.PlayerLoaded = false
local listeners = {}

local reqId, pending = 0, {}

function Bridge.callback(name, cb, ...)
  reqId = reqId + 1
  pending[reqId] = cb
  TriggerServerEvent('unique_skin:cb', name, reqId, ...)
end

RegisterNetEvent('unique_skin:cbResult')
AddEventHandler('unique_skin:cbResult', function(id, ...)
  local cb = pending[id]
  pending[id] = nil
  if cb then cb(...) end
end)

local function loaded()
  Bridge.PlayerLoaded = true
  for _, fn in ipairs(listeners) do
    Citizen.CreateThread(fn)
  end
end

function Bridge.onPlayerLoaded(fn) listeners[#listeners + 1] = fn end
function Bridge.isLoaded() return Bridge.PlayerLoaded end

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', loaded)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded')
AddEventHandler('QBCore:Client:OnPlayerLoaded', loaded)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job) Bridge._job = job and job.name or nil end)
RegisterNetEvent('QBCore:Client:OnJobUpdate')
AddEventHandler('QBCore:Client:OnJobUpdate', function(job) Bridge._job = job and job.name or nil end)

function Bridge.getJobName()
  if Bridge._job then return Bridge._job end
  local core = Bridge.core()
  if not core then return nil end
  local data
  if Bridge.fw() == 'qb' then
    data = core.Functions and core.Functions.GetPlayerData and core.Functions.GetPlayerData()
  else
    data = core.GetPlayerData and core.GetPlayerData()
  end
  return data and data.job and data.job.name or nil
end

Citizen.CreateThread(function()
  if not Bridge.await() then return end
  local core = Bridge.core()
  if Bridge.fw() == 'qb' then
    if LocalPlayer and LocalPlayer.state and LocalPlayer.state.isLoggedIn then Bridge.PlayerLoaded = true end
  elseif core and core.IsPlayerLoaded and core.IsPlayerLoaded() then
    Bridge.PlayerLoaded = true
  end
  Bridge.debug('framework:', Bridge.fw(), 'loaded:', Bridge.PlayerLoaded)
end)
