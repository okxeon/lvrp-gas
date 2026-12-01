fx_version 'cerulean'
game 'gta5'
lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'config_gas.lua',
    '@es_extended/imports.lua'
}

client_scripts {
    'client.lua',
    'client_util.lua',
    'client_gas.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

files {
    'gas.html'
}

ui_page 'gas.html'

export 'isVehicleElectric'
server_export 'doesPlayerManageGasStation'