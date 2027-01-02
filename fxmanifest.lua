fx_version 'cerulean'
game 'gta5'
name 'rsg-droneshow'
author 'RexShack'
version '1.1.2'
repository 'https://github.com/Rexshack-FiveM/rsg-droneshow'
description 'RSG drone light shows for FiveM for GTA V Enhanced: every player sees the same formations over the city'
shared_scripts { '@rsg-core/shared/locale.lua', '@rsg-core/shared/callback.lua', 'shared/config.lua', 'shared/formations.lua' }
client_scripts { 'client/main.lua', 'client/menu.lua' }
server_script 'server/main.lua'
ui_page 'html/index.html'
files { 'html/*', 'locales/*.json' }
dependencies { 'rsg-core' }
