version "1.0"

client_scripts {
    'utils/sh_utils.lua',
    'sh_config.lua',

    'utils/sh_framework.lua',

    'locales/*.lua',

    'client/main.lua'
}

server_scripts {
    'utils/sh_utils.lua',
    'sh_config.lua',
    'sv_config.lua',

    'utils/sh_framework.lua',

    'locales/*.lua',

    'server/main.lua',
}

fx_version 'cerulean'
game 'gta5'
