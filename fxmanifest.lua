fx_version 'bodacious'
game 'gta5'

name 'Unique Skin'
description 'Unique Skin — premium NUI skin menu for ESX & QBCore'
author 'Arshia Rahnama'
repository 'https://github.com/ArshiaRahnama'
version '2.0.0'

provide 'esx_skin'

shared_scripts {
  'config.lua',
  'shared/locale.lua',
  'bridge/shared.lua',
}

server_scripts {
  'bridge/server.lua',
  'server/main.lua',
}

client_scripts {
  'bridge/client.lua',
  'bridge/skinchanger.lua',
  'client/main.lua',
}

ui_page 'ui/index.html'

files {
  'ui/index.html',
  'ui/assets/index.js',
  'ui/assets/index.css',
  'ui/assets/i18n.js',
  'ui/assets/logo.png',
  'ui/fonts/*.ttf',
  'ui/fonts/*.woff2',
  'locales/*.json',
}

exports {
  'OpenMenu',
  'OpenSaveableMenu',
  'CloseMenu',
  'GetLastSkin',
}
