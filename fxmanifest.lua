fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'kd_lockpick'
author 'Koma Development · komadev.dk'
description 'KD-Lockpick: a clean lockpick minigame with an export for any script, plus vehicle lockpicking. Standalone, 0.00 ms idle.'
version '1.0.1'
distribution 'free' -- free (MIT, GitHub) | paid (Tebex) | koma-club (Koma Club only, never on GitHub)

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
    'web/locales/*.js',
}

shared_scripts {
    'config.lua',
    'shared/locale.lua',
    'locales/*.lua',
}

client_scripts {
    'client/main.lua',
    'client/vehicle.lua',
    'client/version.lua',
}

server_scripts {
    'server/main.lua',
    'server/version.lua',
}
