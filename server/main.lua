Citizen.CreateThread(function()
  if not Bridge.await() then
    print('^1[unique_skin] no supported framework found (es_extended / qb-core). Set Config.Framework.^7')
    return
  end
  Bridge.initStorage()
  print(('^2[unique_skin] ready — framework: %s^7'):format(Bridge.fw()))

  local core = Bridge.core()
  if Bridge.fw() ~= 'qb' and core and core.RegisterServerCallback then
    core.RegisterServerCallback('esx_skin:getPlayerSkin', function(source, cb)
      Bridge.callbacks['unique_skin:getPlayerSkin'](source, cb)
    end)
  end
end)

local function noPermission(src)
  Bridge.notify(src, L('chat.no_permission'), 'error')
end

Bridge.registerCallback('unique_skin:getPlayerSkin', function(source, cb)
  local player = Bridge.getPlayer(source)
  if not player then cb(nil, {}) return end

  local job = player.job or {}
  local jobSkin = { skin_male = job.skin_male, skin_female = job.skin_female }

  Bridge.loadSkin(player.id, function(raw)
    local skin = nil
    if raw ~= nil and raw ~= '' then
      local ok, decoded = pcall(json.decode, raw)
      if ok then skin = decoded end
    end
    cb(skin, jobSkin)
  end)
end)

Bridge.registerCallback('unique_skin:isAdmin', function(source, cb)
  cb(Bridge.isAdmin(source))
end)

RegisterServerEvent('esx_skin:save')
AddEventHandler('esx_skin:save', function(skin)
  local player = Bridge.getPlayer(source)
  if not player then return end

  if type(skin) ~= 'table' then return end
  local sex = tonumber(skin.sex)
  if sex ~= 0 and sex ~= 1 then return end
  local encoded = json.encode(skin)
  if #encoded > 8192 then return end

  Bridge.saveSkin(player.id, encoded)
end)

RegisterServerEvent('esx_skin:responseSaveSkin')
AddEventHandler('esx_skin:responseSaveSkin', function(skin)
  if not Bridge.hasPermission(source, 'saveSkinFile') then return end
  if type(skin) ~= 'table' then return end

  local old = LoadResourceFile(GetCurrentResourceName(), 'skins.txt') or ''
  SaveResourceFile(GetCurrentResourceName(), 'skins.txt', old .. json.encode(skin) .. '\n\n', -1)
end)

local function command(key, handler)
  local name = Config.Commands and Config.Commands[key]
  if not name then return end
  RegisterCommand(name, function(source, args)
    if source == 0 then return end
    if not Bridge.getPlayer(source) then return end
    if not Bridge.hasPermission(source, key) then noPermission(source) return end
    handler(source, args)
  end, false)
end

command('skin', function(source)
  TriggerClientEvent('esx_skin:openSaveableMenu', source)
  TriggerClientEvent('esx_skin:requestSaveSkin', source)
end)

command('saveskin', function(source)
  TriggerClientEvent('esx_skin:requestSaveSkin', source)
end)

command('changevest', function(source, args)
  if not (args[1] and args[2]) then
    Bridge.notify(source, L('chat.invalid_syntax'), 'error')
    return
  end
  local a, b = tonumber(args[1]), tonumber(args[2])
  if not (a and b) then
    Bridge.notify(source, L('chat.invalid_number'), 'error')
    return
  end
  TriggerClientEvent('esx_skin:changeVest', source, a, b)
end)
