Locale = { dict = {}, order = {} }

local function read(code)
  local raw = LoadResourceFile(GetCurrentResourceName(), ('locales/%s.json'):format(code))
  if not raw then return nil end
  local ok, data = pcall(json.decode, raw)
  if ok and type(data) == 'table' then return data end
  return nil
end

for _, code in ipairs(Config.Languages or { 'en' }) do
  local d = read(code)
  if d then
    Locale.dict[code] = d
    Locale.order[#Locale.order + 1] = code
  else
    print(('^3[unique_skin] locale "%s" is missing or is not valid JSON^7'):format(code))
  end
end

local function find(d, key)
  local o = d
  for part in key:gmatch('[^.]+') do
    if type(o) ~= 'table' then return nil end
    o = o[part]
  end
  return o
end

function Locale.t(key, vars, code)
  code = code or Config.Language or 'en'
  local v = find(Locale.dict[code], key)
  if v == nil then v = find(Locale.dict.en, key) end
  if v == nil then return key end
  if type(v) == 'string' and vars then
    v = (v:gsub('{(%w+)}', function(k)
      if vars[k] ~= nil then return tostring(vars[k]) end
      return '{' .. k .. '}'
    end))
  end
  return v
end

L = Locale.t
