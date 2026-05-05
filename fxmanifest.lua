fx_version 'cerulean'
game 'gta5'

description 'Uno Game Script with NUI'
version '1.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'shared/*.lua'
}

server_scripts {
    'server/main.lua'
}

client_scripts {
    'client/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/UNO_cards_deck.svg',
    'html/fonts/*.woff2'
}

dependency 'es_extended'
dependency 'ox_inventory'
dependency 'ox_target'
