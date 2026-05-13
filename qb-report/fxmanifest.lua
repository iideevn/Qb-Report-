fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Qaraata / ChatGPT'
description 'QBCore NUI report system with Discord webhook'
version '1.0.0'

shared_script 'config.lua'
client_script 'client.lua'
server_script 'server.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js'
}

dependency 'qb-core'
