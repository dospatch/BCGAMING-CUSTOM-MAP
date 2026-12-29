fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'bcgaming-map'
author 'BCGAMING'
description 'Standalone hybrid San Andreas navigation and operations map'
version '0.1.0'

ui_page 'web/index.html'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
    'data/postals.json',
    'data/postal-sectors.json',
    'data/pois.json',
    'data/zones.json',
    'data/businesses.json',
    'data/roads.json',
    'data/buildings.json',
    'data/jurisdictions.json',
    'data/audit.json',
    'data/weather.json'
}
