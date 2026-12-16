Config = {}

Config.Framework = 'auto'

Config.Languages           = { 'en', 'fa' }
Config.Language            = 'en'
Config.UILanguage          = 'en'
Config.AllowLanguageSwitch = true

Config.MenuColors = { primary = '#a16207', secondary = '#e8b230' }
Config.LockColors = false

Config.Camera = {
  defaultZoom   = 0.60,
  defaultHeight = 0.65,
  zoomMin       = 0.35,
  zoomMax       = 2.50,
  heightMin     = -1.20,
  heightMax     = 0.90,
  rotateSpeed   = 0.45,
  smoothing     = 0.08,
}

Config.Commands = {
  skin       = 'skin',
  saveskin   = 'saveskin',
  changevest = 'changevest',
}

Config.Permissions = {
  skin         = { level = 4, group = 'admin' },
  saveskin     = { level = 9, group = 'admin' },
  changevest   = { level = 9, group = 'admin' },
  saveSkinFile = { level = 1, group = 'admin' },
}
Config.GroupRank = { user = 0, helper = 1, mod = 1, moderator = 1, admin = 2, superadmin = 3, god = 4 }

Config.AdminWhitelistLevel   = 100
Config.AdminWhitelistGroup   = 'superadmin'
Config.AdminWhitelistGroupQB = 'god'

Config.AutoLoadSkin   = true
Config.SaveOnSubmit   = false
Config.PostLoadServerEvents = { 'bms:tattoo:activateTattooShop2' }

Config.UseBuiltinSkinchanger = 'auto'

Config.QBTable = 'unique_skins'
Config.Debug   = false

Config.WhitelistJobs = { 'nojob' }

Config.whitelist = {
    jobs = {
        {name = "torso_1", value = 31},
        {name = "torso_1", value = 40},

    },

    admins = {
        {name = "torso_1", value = 44},
    },
}

Config.ShopBlacklist = {

      [0] = {

        ["tshirt_1"] = {
          [123] = true,
          [184] = true,
          [185] = true,
          [188] = true,
          [189] = true,
          [190] = true,
          [191] = true,
          [192] = true,
          [193] = true,
          [194] = true,
          [195] = true,
          [196] = true,
          [197] = true,
          [198] = true,
          [199] = true,
          [200] = true,
          [201] = true,
          [202] = true,
          [203] = true,
          [204] = true,
          [205] = true,
          [206] = true,
          [207] = true,
          [208] = true,
          [209] = true,
          [210] = true,
          [211] = true,
          [212] = true,
          [213] = true,
          [214] = true,
          [215] = true,
          [216] = true,
          [217] = true,
          [218] = true,
          [219] = true,
          [220] = true,
          [221] = true,
          [222] = true,
          [223] = true,
          [224] = true,
          [225] = true,
          [226] = true,
        },

        ["torso_1"] = {
            [421] = true,
            [422] = true,
            [423] = true,
            [424] = true,
            [425] = true,
            [426] = true,
            [427] = true,
            [428] = true,
            [429] = true,
            [430] = true,
            [431] = true,
            [432] = true,
            [433] = true,
            [434] = true,
            [435] = true,
            [436] = true,
            [437] = true,
            [438] = true,
            [439] = true,
            [440] = true,
            [441] = true,
            [442] = true,
            [443] = true,
            [444] = true,
            [445] = true,
            [446] = true,
            [447] = true,
            [449] = true,
            [450] = true,
            [451] = true,
            [452] = true,
            [453] = true,
            [454] = true,
            [455] = true,
            [456] = true,
            [457] = true,
            [458] = true,
            [459] = true,
            [460] = true,
        },

        ["pants_1"] = {
            [1000] = true,
        },

        ["helmet_1"] = {
            [116] = true,
            [117] = true,
            [118] = true,
            [119] = true,
            [122] = true,
        },

        ["chain_1"] = {
          [125] = true,
          [126] = true,
          [127] = true,
          [128] = true,
          [148] = true,
          [196] = true,
          [197] = true,
          [198] = true,
          [199] = true,
          [200] = true,
          [201] = true,
          [202] = true,
          [203] = true,
          [204] = true,
          [205] = true,
          [206] = true,
          [207] = true,
          [208] = true,
          [209] = true,
          [210] = true,
          [211] = true,
          [212] = true,
          [213] = true,
          [214] = true,
          [215] = true,
          [216] = true,
          [217] = true,
          [218] = true,
          [219] = true,
          [220] = true,
          [221] = true,
          [222] = true,
          [223] = true,
          [224] = true,
          [225] = true,
          [226] = true,
          [227] = true,
          [228] = true,
          [229] = true,
          [230] = true,
          [231] = true,
          [232] = true,
          [233] = true,
        },

        ["bags_1"] = {
          [1000] = true,
        },

      ["decals_1"] = {
        [70] = true,
        [72] = true,
        [77] = true,
        [120] = true,
        [121] = true,
        [122] = true,
        [123] = true,
        [124] = true,
        [125] = true,
        [126] = true,
        [127] = true,
        [128] = true,
        [129] = true,
        [130] = true,
        [131] = true,
        [132] = true,
        [133] = true,
        [134] = true,
        [135] = true,
        [136] = true,
        [137] = true,
        [138] = true,
        [139] = true,
        [140] = true,
        [141] = true,
        [142] = true,
        [143] = true,
        [144] = true,
        [145] = true,
        [146] = true,
        [147] = true,
        [148] = true,
        [149] = true,
        [150] = true,
        [151] = true,
        [152] = true,
        [153] = true,
        [154] = true,
        [155] = true,
        [156] = true,
        [157] = true,
        [158] = true,
        [159] = true,
        [160] = true,
        [161] = true,
        [162] = true,
        [163] = true,
        [164] = true,
        [165] = true,
        [166] = true,
        [167] = true,
        [168] = true,
        [169] = true,
        [170] = true,
        [171] = true,
        [172] = true,
        [173] = true,
        [174] = true,
        [175] = true,
        [176] = true,
      },

      },

      [1] = {

        ["tshirt_1"] = {
          [35] = true,
          [105] = true,
          [105] = true,
          [153] = true,
          [159] = true,
          [160] = true,
          [189] = true,
          [190] = true,
          [222] = true,
        },

        ["torso_1"] = {
            [1000] = true,
        },

        ["pants_1"] = {
            [1000] = true,
        },

        ["helmet_1"] = {
          [115] = true,
          [116] = true,
          [117] = true,
          [118] = true,
          [121] = true,
        },

        ["chain_1"] = {
          [1000] = true,
        },

      ["decals_1"] = {
        [65] = true,
        [66] = true,
        [79] = true,
        [81] = true,
        [86] = true,
        [128] = true,
        [129] = true,
        [130] = true,
        [131] = true,
        [132] = true,
        [133] = true,
        [134] = true,
        [135] = true,
        [136] = true,
        [137] = true,
        [138] = true,
        [139] = true,
        [140] = true,
        [141] = true,
        [142] = true,
        [143] = true,
        [144] = true,
        [145] = true,
        [146] = true,
        [147] = true,
        [148] = true,
        [149] = true,
        [150] = true,
        [151] = true,
        [152] = true,
        [153] = true,
        [154] = true,
        [155] = true,
        [156] = true,
        [157] = true,
        [158] = true,
        [159] = true,
        [160] = true,
        [161] = true,
        [162] = true,
        [163] = true,
        [164] = true,
        [165] = true,
        [166] = true,
        [167] = true,
        [168] = true,
        [169] = true,
        [170] = true,
        [171] = true,
        [172] = true,
        [173] = true,
        [174] = true,
        [175] = true,
      },

      }
}
