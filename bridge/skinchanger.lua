local order, spec, overlays = {}, {}, {}

local HEAD  = { 0.55,  0.68 }
local TORSO = { 1.00,  0.25 }
local LEGS  = { 1.20, -0.45 }
local FEET  = { 0.90, -0.80 }
local BODY  = { 1.60,  0.00 }

local function add(c, zc)
  zc = zc or BODY
  c.zoomOffset, c.camOffset = zc[1], zc[2]
  c.min = c.min or 0
  order[#order + 1] = c
  spec[c.name] = c
end

add({ name = 'sex', kind = 'sex', max = 1 }, BODY)
add({ name = 'mom', kind = 'blend', max = 45 }, HEAD)
add({ name = 'dad', kind = 'blend', max = 45 }, HEAD)
add({ name = 'face_md_weight', kind = 'blend', max = 100, default = 50 }, HEAD)
add({ name = 'skin_md_weight', kind = 'blend', max = 100, default = 50 }, HEAD)

local features = {
  nose_1 = 0, nose_2 = 1, nose_3 = 2, nose_4 = 3, nose_5 = 4, nose_6 = 5,
  eyebrows_5 = 6, eyebrows_6 = 7, cheeks_1 = 8, cheeks_2 = 9, cheeks_3 = 10,
  eye_squint = 11, lip_thickness = 12, jaw_1 = 13, jaw_2 = 14,
  chin_1 = 15, chin_2 = 16, chin_3 = 17, chin_4 = 18, neck_thickness = 19,
}
local featureOrder = { 'nose_1','nose_2','nose_3','nose_4','nose_5','nose_6','eyebrows_5','eyebrows_6','cheeks_1','cheeks_2','cheeks_3','eye_squint','lip_thickness','jaw_1','jaw_2','chin_1','chin_2','chin_3','chin_4','neck_thickness' }
for _, n in ipairs(featureOrder) do
  add({ name = n, kind = 'feature', id = features[n], min = -10, max = 10 }, HEAD)
end

add({ name = 'hair_1', kind = 'comp', id = 2 }, HEAD)
add({ name = 'hair_2', kind = 'tex', of = 'hair_1' }, HEAD)
add({ name = 'hair_color_1', kind = 'haircolor', max = 63 }, HEAD)
add({ name = 'hair_color_2', kind = 'haircolor', max = 63 }, HEAD)
add({ name = 'eye_color', kind = 'eye', max = 31 }, HEAD)

local ovDefs = {
  { 'eyebrows', 2, 1, 2 }, { 'beard', 1, 1, 2 }, { 'chest', 10, 1, 1 },
  { 'makeup', 4, 2, 2 },   { 'lipstick', 8, 2, 2 }, { 'blush', 5, 2, 1 },
  { 'blemishes', 0 },      { 'age', 3 },            { 'complexion', 6 },
  { 'sun', 7 },            { 'moles', 9 },          { 'bodyb', 11 },
}
for _, d in ipairs(ovDefs) do
  local p, id, ctype, ncol = d[1], d[2], d[3], d[4] or 0
  local zc = (p == 'chest' or p == 'bodyb') and TORSO or HEAD
  local o = { id = id, style = p .. '_1', opacity = p .. '_2', ctype = ctype }
  add({ name = o.style, kind = 'ovstyle', id = id }, zc)
  add({ name = o.opacity, kind = 'ovopacity', id = id, max = 10 }, zc)
  if ncol >= 1 then o.c1 = p .. '_3'; add({ name = o.c1, kind = 'ovcolor', id = id, max = 63 }, zc) end
  if ncol >= 2 then o.c2 = p .. '_4'; add({ name = o.c2, kind = 'ovcolor', id = id, max = 63 }, zc) end
  overlays[#overlays + 1] = o
end
do
  local o = { id = 12, style = 'bodyb_3', opacity = 'bodyb_4' }
  add({ name = o.style, kind = 'ovstyle', id = 12 }, TORSO)
  add({ name = o.opacity, kind = 'ovopacity', id = 12, max = 10 }, TORSO)
  overlays[#overlays + 1] = o
end

local comps = {
  { 'tshirt_1', 'tshirt_2', 8, TORSO }, { 'torso_1', 'torso_2', 11, TORSO },
  { 'decals_1', 'decals_2', 10, TORSO }, { 'arms', 'arms_2', 3, TORSO },
  { 'pants_1', 'pants_2', 4, LEGS },    { 'shoes_1', 'shoes_2', 6, FEET },
  { 'mask_1', 'mask_2', 1, HEAD },      { 'bproof_1', 'bproof_2', 9, TORSO },
  { 'chain_1', 'chain_2', 7, TORSO },   { 'bags_1', 'bags_2', 5, TORSO },
}
for _, d in ipairs(comps) do
  add({ name = d[1], kind = 'comp', id = d[3] }, d[4])
  add({ name = d[2], kind = 'tex', of = d[1] }, d[4])
end
local props = {
  { 'helmet_1', 'helmet_2', 0, HEAD }, { 'glasses_1', 'glasses_2', 1, HEAD },
  { 'ears_1', 'ears_2', 2, HEAD },     { 'watches_1', 'watches_2', 6, TORSO },
  { 'bracelets_1', 'bracelets_2', 7, TORSO },
}
for _, d in ipairs(props) do
  add({ name = d[1], kind = 'prop', id = d[3], min = -1, default = -1 }, d[4])
  add({ name = d[2], kind = 'ptex', of = d[1], id = d[3] }, d[4])
end

local skin = nil

local function defaults(sex)
  local s = {}
  for _, c in ipairs(order) do
    if c.default ~= nil then s[c.name] = c.default else s[c.name] = 0 end
  end
  s.sex = sex or 0
  s.tshirt_1, s.torso_1, s.arms = 15, 15, 15
  if s.sex == 1 then s.pants_1, s.shoes_1 = 15, 35 else s.pants_1, s.shoes_1 = 21, 34 end
  return s
end

local function merge(base, over)
  for k, v in pairs(over or {}) do
    if spec[k] and tonumber(v) then base[k] = tonumber(v) end
  end
  return base
end

local function copy(t)
  local r = {}
  for k, v in pairs(t) do r[k] = v end
  return r
end

local function applyOverlay(ped, s, o)
  local style = s[o.style] or 0
  if style < 0 then style = 255 end
  SetPedHeadOverlay(ped, o.id, style, (s[o.opacity] or 0) / 10 + 0.0)
  if o.ctype and o.c1 then
    local c1 = s[o.c1] or 0
    SetPedHeadOverlayColor(ped, o.id, o.ctype, c1, o.c2 and (s[o.c2] or 0) or c1)
  end
end

local function applyAll(ped, s)
  SetPedHeadBlendData(ped, s.mom, s.dad, 0, s.mom, s.dad, 0,
    (s.face_md_weight or 50) / 100 + 0.0, (s.skin_md_weight or 50) / 100 + 0.0, 0.0, false)
  SetPedEyeColor(ped, s.eye_color or 0)
  SetPedHairColor(ped, s.hair_color_1 or 0, s.hair_color_2 or 0)
  for _, c in ipairs(order) do
    if c.kind == 'feature' then
      SetPedFaceFeature(ped, c.id, (s[c.name] or 0) / 10 + 0.0)
    elseif c.kind == 'comp' then
      local tex = 0
      for _, t in ipairs(order) do if t.kind == 'tex' and t.of == c.name then tex = s[t.name] or 0 break end end
      SetPedComponentVariation(ped, c.id, s[c.name] or 0, tex, 2)
    elseif c.kind == 'prop' then
      local v = s[c.name] or -1
      if v < 0 then
        ClearPedProp(ped, c.id)
      else
        local tex = 0
        for _, t in ipairs(order) do if t.kind == 'ptex' and t.of == c.name then tex = s[t.name] or 0 break end end
        SetPedPropIndex(ped, c.id, v, tex, true)
      end
    end
  end
  for _, o in ipairs(overlays) do applyOverlay(ped, s, o) end
end

local function ensureModel(sex)
  local hash = GetHashKey(sex == 1 and 'mp_f_freemode_01' or 'mp_m_freemode_01')
  if GetEntityModel(PlayerPedId()) == hash then return PlayerPedId() end
  RequestModel(hash)
  local untilTime = GetGameTimer() + 8000
  while not HasModelLoaded(hash) and GetGameTimer() < untilTime do Citizen.Wait(10) end
  if not HasModelLoaded(hash) then return PlayerPedId() end
  local health = GetEntityHealth(PlayerPedId())
  SetPlayerModel(PlayerId(), hash)
  SetModelAsNoLongerNeeded(hash)
  local ped = PlayerPedId()
  SetPedDefaultComponentVariation(ped)
  if health and health > 100 then SetEntityHealth(ped, health) end
  return ped
end

local function active()
  return Bridge.builtinActive()
end

local function ensureSkin()
  if not skin then skin = defaults(0) end
  return skin
end

local function parentOf(c) return spec[c.of] end

local function maxFor(c, ped, s)
  local k = c.kind
  if k == 'comp' then return GetNumberOfPedDrawableVariations(ped, c.id) - 1 end
  if k == 'tex' then
    local p = parentOf(c)
    return math.max(GetNumberOfPedTextureVariations(ped, p.id, s[p.name] or 0) - 1, 0)
  end
  if k == 'prop' then return GetNumberOfPedPropDrawableVariations(ped, c.id) - 1 end
  if k == 'ptex' then
    local p = parentOf(c)
    local drawable = s[p.name] or -1
    if drawable < 0 then return 0 end
    return math.max(GetNumberOfPedPropTextureVariations(ped, p.id, drawable) - 1, 0)
  end
  if k == 'ovstyle' then return GetPedHeadOverlayNum(c.id) - 1 end
  return c.max or 0
end

AddEventHandler('skinchanger:getData', function(cb)
  if not active() then return end
  local s, ped = ensureSkin(), PlayerPedId()
  local components, maxVals = {}, {}
  for _, c in ipairs(order) do
    local componentId = nil
    if c.kind == 'comp' or c.kind == 'prop' then componentId = c.id end
    components[#components + 1] = {
      name = c.name, label = c.name, value = s[c.name] or 0, min = c.min,
      zoomOffset = c.zoomOffset, camOffset = c.camOffset,
      componentId = componentId, textureof = c.of,
    }
    maxVals[c.name] = maxFor(c, ped, s)
  end
  cb(components, maxVals)
end)

AddEventHandler('skinchanger:getSkin', function(cb)
  if not active() then return end
  cb(copy(ensureSkin()))
end)

AddEventHandler('skinchanger:change', function(name, value)
  if not active() then return end
  local c, s = spec[name], ensureSkin()
  if not c then return end
  value = tonumber(value) or 0
  s[name] = value
  if c.kind == 'sex' then
    local ped = ensureModel(value)
    applyAll(ped, s)
  else
    applyAll(PlayerPedId(), s)
  end
end)

AddEventHandler('skinchanger:loadSkin', function(data, cb)
  if not active() then return end
  data = type(data) == 'table' and data or {}
  local sex = tonumber(data.sex) or 0
  skin = merge(defaults(sex), data)
  skin.sex = sex
  local ped = ensureModel(sex)
  applyAll(ped, skin)
  TriggerEvent('skinchanger:modelLoaded')
  if cb then cb() end
end)

AddEventHandler('skinchanger:loadClothes', function(base, clothes)
  if not active() then return end
  local s = merge(ensureSkin(), base)
  merge(s, clothes)
  skin = s
  applyAll(PlayerPedId(), s)
end)

function Bridge.builtinActive()
  local v = Config.UseBuiltinSkinchanger
  if v == true then return true end
  if v == false then return false end
  return Bridge.fw() == 'qb' and not Bridge.started('skinchanger')
end
