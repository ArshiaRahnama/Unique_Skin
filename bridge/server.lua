Bridge.callbacks = {}

function Bridge.registerCallback(name, fn)
  Bridge.callbacks[name] = fn
end

RegisterNetEvent('unique_skin:cb')
AddEventHandler('unique_skin:cb', function(name, reqId, ...)
  local src, args = source, { ... }
  local fn = Bridge.callbacks[name]
  if not fn then return end
  fn(src, function(...) TriggerClientEvent('unique_skin:cbResult', src, reqId, ...) end, table.unpack(args))
end)

local function dbQuery(sql, params, cb)
  local ok = pcall(function() exports.oxmysql:query(sql, params, cb) end)
  if not ok then exports.oxmysql:execute(sql, params, cb) end
end

local function qbTable()
  return (Config.QBTable or 'unique_skins'):gsub('[^%w_]', '')
end

function Bridge.initStorage()
  if Bridge.fw() ~= 'qb' then return end
  dbQuery(('CREATE TABLE IF NOT EXISTS `%s` (`identifier` VARCHAR(64) NOT NULL, `skin` LONGTEXT NULL, PRIMARY KEY (`identifier`))'):format(qbTable()), {})
end

function Bridge.loadSkin(id, cb)
  if Bridge.fw() == 'qb' then
    dbQuery(('SELECT skin FROM `%s` WHERE identifier = @id'):format(qbTable()), { ['@id'] = id }, function(rows)
      cb(rows and rows[1] and rows[1].skin or nil)
    end)
  else
    dbQuery('SELECT skin FROM users WHERE identifier = @id', { ['@id'] = id }, function(rows)
      cb(rows and rows[1] and rows[1].skin or nil)
    end)
  end
end

function Bridge.saveSkin(id, encoded)
  if Bridge.fw() == 'qb' then
    dbQuery(('INSERT INTO `%s` (identifier, skin) VALUES (@id, @skin) ON DUPLICATE KEY UPDATE skin = VALUES(skin)'):format(qbTable()),
      { ['@id'] = id, ['@skin'] = encoded })
  else
    dbQuery('UPDATE users SET `skin` = @skin WHERE identifier = @id', { ['@skin'] = encoded, ['@id'] = id })
  end
end

function Bridge.getPlayer(src)
  local core = Bridge.core()
  if not core then return nil end
  if Bridge.fw() == 'qb' then
    local p = core.Functions.GetPlayer(src)
    if not p then return nil end
    local job = p.PlayerData.job or {}
    return { id = p.PlayerData.citizenid, job = { name = job.name }, raw = p }
  end
  local x = core.GetPlayerFromId(src)
  if not x then return nil end
  return { id = x.identifier, job = x.job or {}, raw = x }
end

local function groupRank(group)
  local ranks = Config.GroupRank or {}
  return ranks[group] or 0
end

local function esxGroup(x)
  if type(x.getGroup) == 'function' then
    local ok, g = pcall(x.getGroup)
    if ok and g then return g end
  end
  return x.group or 'user'
end

function Bridge.hasPermission(src, key)
  local rule = Config.Permissions and Config.Permissions[key]
  if not rule then return false end
  local player = Bridge.getPlayer(src)
  if not player then return false end
  local fw = Bridge.fw()

  if fw == 'qb' then
    local core = Bridge.core()
    local ok, res = pcall(function() return core.Functions.HasPermission(src, rule.group) end)
    if ok and res then return true end
    return IsPlayerAceAllowed(src, 'command') == true
  end

  local x = player.raw
  if fw == 'esx_old' or x.permission_level ~= nil then
    return (tonumber(x.permission_level) or 0) >= (rule.level or 1)
  end
  return groupRank(esxGroup(x)) >= groupRank(rule.group)
end

function Bridge.isAdmin(src)
  local player = Bridge.getPlayer(src)
  if not player then return false end
  local fw = Bridge.fw()
  if fw == 'qb' then
    local core = Bridge.core()
    local ok, res = pcall(function() return core.Functions.HasPermission(src, Config.AdminWhitelistGroupQB or 'god') end)
    return ok and res == true
  end
  local x = player.raw
  if fw == 'esx_old' or x.permission_level ~= nil then
    return (tonumber(x.permission_level) or 0) >= (Config.AdminWhitelistLevel or 100)
  end
  return groupRank(esxGroup(x)) >= groupRank(Config.AdminWhitelistGroup or 'superadmin')
end

function Bridge.notify(src, msg, kind)
  if Bridge.fw() == 'qb' then
    TriggerClientEvent('QBCore:Notify', src, msg, kind or 'error')
  else
    TriggerClientEvent('esx:showNotification', src, msg)
  end
end
