local gasBlips = {}
gasStationData = nil
local stationUiRendered
local playerSpawned = false
local deliveryData

--have you spawn manager trigger this when your player is loaded into the game, or replace with your own logic
AddEventHandler("playerSpawned",function()
    playerSpawned = true
end)

--event to show all users in game the gas stations gas prices, if a station is empty, oe for sale
RegisterNetEvent('lvrp-gas:syncStationData')
AddEventHandler('lvrp-gas:syncStationData', function(data, updateBlips, updateUiForStation)
    gasStationData = data
    if updateBlips then
        for gasStation, stationData in pairs(gasStationData) do
            if not stationData.heli then
                local blip
                if not gasBlips[gasStation] then
                    blip = AddBlipForCoord(Config.gasStations[gasStation].blip)
                else
                    blip = gasBlips[gasStation]
                end
                SetBlipSprite(blip, 361)
                if stationData.owned then
                    if stationData.litresAvailable == 0 then
                        SetBlipColour(blip, 9)
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentString("Gas Station - Empty")
                        EndTextCommandSetBlipName(blip)
                    else
                        SetBlipColour(blip, 1)
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentString("Gas Station - $" .. stationData.gasPrice .. "/L")
                        EndTextCommandSetBlipName(blip)
                    end
                else
                    SetBlipColour(blip, 0)
                    BeginTextCommandSetBlipName("STRING")
                    AddTextComponentString("Gas Station For Sale")
                    EndTextCommandSetBlipName(blip)
                end
                
                SetBlipScale(blip, 0.8)
                SetBlipAsShortRange(blip, true)
                gasBlips[gasStation] = blip
            end
        end
    end
    if updateUiForStation and stationUiRendered and stationUiRendered == updateUiForStation then
        SendNUIMessage({
            type = "update",
            data = gasStationData[updateUiForStation],
        })
    end
end)

--main loop to determine if a player is near a gas station buy menu / manager menu
CreateThread(function()
    while not playerSpawned and not gasStationData do Wait(1000) end
    while true do
        local sleep = 1000
        local playerPos = GetEntityCoords(PlayerPedId())

        for gasStation, stationData in pairs(Config.gasStations) do
            if gasStationData and gasStationData[gasStation] and not stationData.heli then
                local menuCoords
                if gasStationData[gasStation].owner or not stationData.buyCoords then
                    menuCoords = stationData.menu
                else
                    menuCoords = stationData.buyCoords
                end
                local distance = #(playerPos - menuCoords)
                if distance < 50 then
                    sleep = 0
                    DrawMarker(23, menuCoords.x, menuCoords.y, menuCoords.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.7, 0.7, 0.7, 57,223,254, 255, false, true, 2, false, nil, nil, false)
                    if distance < 1 then
                        if gasStationData[gasStation].owned and (gasStationData[gasStation].owner == ESX.PlayerData.identifier or gasStationData[gasStation].keys[ESX.PlayerData.identifier]) then
                            displayHelpNoti("Press ~INPUT_CONTEXT~ to manage this gas station", true)
                            if IsControlJustReleased(0, 38) then
                                stationUiRendered = gasStation
                                SetNuiFocus(true, true)
                                SendNUIMessage({
                                    type = "open",
                                    owner = gasStationData[gasStation].owner == ESX.PlayerData.identifier,
                                    data = gasStationData[gasStation],
                                    name = gasStation
                                })
                            end
                        elseif not gasStationData[gasStation].owned then
                            displayHelpNoti("Press ~INPUT_CONTEXT~ to buy this gas station for ~g~$" .. stationData.stationPrice .. "~w~", true)
                            if IsControlJustReleased(0, 38) then
                                local alert = lib.alertDialog({
                                    header = gasStation,
                                    content = 'Are you sure you want to buy this gas station for $' .. stationData.stationPrice,
                                    centered = true,
                                    cancel = true
                                })
                                if alert and alert == "confirm" then
                                    local result, message = lib.callback.await('lvrp-gas:purchaseGasStation', false, gasStation)
                                    if result then
                                        ShowFullscreenBonusNotify(gasStation .. " Purchased!", "", "", "HUD_COLOUR_RED")
                                        Wait(2500)
                                        if stationData.buyCoords then
                                            local alert = lib.alertDialog({
                                                header = gasStation,
                                                content = 'You are now the owner of ' .. gasStation.. ". As the owner you and all employees you hire will be given keys to the doors inside the ags station. Head to the managers office to begin managing your station.",
                                                centered = true
                                            })
                                        else
                                            local alert = lib.alertDialog({
                                                header = gasStation,
                                                content = 'You are now the owner of ' .. gasStation.. ". Open the menu to manage your station.",
                                                centered = true
                                            })
                                        end
                                    else
                                        lib.notify({position="bottom",type="error",title="Error",description=message})
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

RegisterNUICallback('close', function(data, cb)
    stationUiRendered = nil
    SetNuiFocus(false, false)
    SendNUIMessage({type = "close"})
    cb('ok')
end)

RegisterNUICallback('updateFuelPrice', function(data, cb)
    local result, message = lib.callback.await('lvrp-gas:updateFuelPrice', false, data.name, data.price)
    if result then
        lib.notify({position="bottom",type="success",title="Success",description="Fuel price has been updated!"})
    else
        lib.notify({position="bottom",type="error",title="Error",description=message})
    end
    cb('ok')
end)

RegisterNUICallback('purchaseUpgrade', function(data, cb)
    local result, message = lib.callback.await('lvrp-gas:purchaseUpgrade', false, data.name, data.upgrade)
    if result then
        CreateThread(function()
            SetNuiFocus(false, false)
            SendNUIMessage({type = "close"})
            Wait(2500)
            if stationUiRendered then
                SetNuiFocus(true, true)
                SendNUIMessage({
                    type = "open",
                    owner = gasStationData[stationUiRendered].owner == ESX.PlayerData.identifier,
                    data = gasStationData[stationUiRendered],
                    name = stationUiRendered
                })
            end
        end)
        ShowFullscreenBonusNotify("UPGRADE PURCHASED", "", "", "HUD_COLOUR_GREEN")
    else
        lib.notify({position="bottom",type="error",title="Error",description=message})
    end
    cb('ok')
end)

RegisterNUICallback('giveKey', function(data, cb)
    local result, message = lib.callback.await('lvrp-gas:giveStationKey', false, data.name, data.id)
    if result then
        lib.notify({position="bottom",type="success",title="Success",description="Keys have been given!"})
    else
        lib.notify({position="bottom",type="error",title="Error",description=message})
    end
    cb('ok')
end)

RegisterNUICallback('takeKey', function(data, cb)
    local result, message = lib.callback.await('lvrp-gas:takeStationKey', false, data.name, data.id)
    if result then
        lib.notify({position="bottom",type="success",title="Success",description="Keys have been removed"})
    else
        lib.notify({position="bottom",type="error",title="Error",description=message})
    end
    cb('ok')
end)

RegisterNUICallback('depositFunds', function(data, cb)
    local input = lib.inputDialog('Deposit Funds', {
        {type = 'number', label = 'How much money do you want to deposit?', icon = 'dollar', required = true},
    })
    if input and input[1] then
        local result, message = lib.callback.await('lvrp-gas:depositFunds', false, data.name, input[1])
        if result then
            lib.notify({position="bottom",type="success",title="Success",description="Funds have been deposited successfully"})
        else
            lib.notify({position="bottom",type="error",title="Error",description=message})
        end
    end
    cb('ok')
end)

RegisterNUICallback('withdrawFunds', function(data, cb)
    if gasStationData[data.name] and gasStationData[data.name].owner ~= ESX.PlayerData.identifier then
        lib.notify({position="bottom",type="error",title="Error",description="Only the owner can withdraw funds"})
        return
    end
    local input = lib.inputDialog('Withdraw Funds', {
        {type = 'number', label = 'How much money do you want to withdraw?', min = 1, max = gasStationData[data.name].bankAccount, icon = 'dollar'},
    })
    if input and input[1] then
        local result, message = lib.callback.await('lvrp-gas:withdrawFunds', false, data.name, input[1])
        if result then
            lib.notify({position="bottom",type="success",title="Success",description="Funds have been withdrawn successfully"})
        else
            lib.notify({position="bottom",type="error",title="Error",description=message})
        end
    end
    cb('ok')
end)

RegisterNUICallback('deliverGas', function(data, cb)
    local result, message, _deliveryData = lib.callback.await('lvrp-gas:startDelivery', false, data.name, data.level)
    if not result then
        lib.notify({position="bottom",type="error",title="Error",description=message})
        return
    end
    CreateThread(function()
        stationUiRendered = nil
        SetNuiFocus(false, false)
        SendNUIMessage({
            type = "close",
        })
        deliveryData = _deliveryData
        createDeliveryVehicle()
    end)
    cb('ok')
end)

RegisterNUICallback('sellStation', function(data, cb)
    local alert = lib.alertDialog({
        header = data.name,
        content = 'Are you sure you want to sell this gas station? You will get back ' .. math.floor(Config.gasStations[data.name].stationPrice * 0.8),
        centered = true,
        cancel = true
    })
    if alert and alert == "confirm" then
        local result, message = lib.callback.await('lvrp-gas:sellGasStation', false, data.name)
        if not result then
            lib.notify({position="bottom",type="error",title="Error",description=message})
            return
        end
        stationUiRendered = nil
        SetNuiFocus(false, false)
        SendNUIMessage({type = "close"})
        --if you dont have lb phone replace with your own phone noti logic
        if GetResourceState("lb-phone") == "started" then
            exports["lb-phone"]:SendNotification({
                app = "Wallet",
                title = "Transaction",
                content = message,
            })
        end
    end
    cb('ok')
end)

RegisterNUICallback('transferStation', function(data, cb)
    local options = {}
    for identifier, playersName in pairs(gasStationData[data.name].keys) do
        table.insert(options, {
            label = playersName,
            value = identifier
        })
    end
    local input = lib.inputDialog('Transfer ' .. data.name, {
        {type = 'select', label = 'New Owner', description = 'Select from the list of key holders who the ownership should be moved to.', icon = 'person', required = true, options = options},
    })
    if input and input[1] then
        local result, message = lib.callback.await('lvrp-gas:transferGasStation', false, data.name, input[1])
        if result then
            lib.notify({position="bottom",type="success",title="Success",description="You transfered the gas station successfully."})
            stationUiRendered = nil
            SetNuiFocus(false, false)
            SendNUIMessage({type = "close"})
        else
            lib.notify({position="bottom",type="error",title="Error",description=message})
            return
        end
    end

    cb('ok')
end)

function createDeliveryVehicle()
    local vehHash = GetHashKey(Config.upgrades.trucks[deliveryData.level].truck)
    RequestModel(vehHash)
    while not HasModelLoaded(vehHash) do Wait(100) end
    local vehicle = CreateVehicle(vehHash, Config.gasStations[deliveryData.gasStation].truckSpawn, true, false)
    while not DoesEntityExist(vehicle) do Wait(100) end
    Entity(vehicle).state:set('fuelLevel', 100.0, true)
    local vehNet
    for i = 1, 60 do
        local _vehNet = NetworkGetNetworkIdFromEntity(vehicle)
        if NetworkDoesNetworkIdExist(_vehNet) then
            vehNet = _vehNet
            break
        end
        Wait(1000)
    end
    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
    for i = 1, 60 do
        if NetworkGetEntityOwner(vehicle) == PlayerId() then
            break
        end
        Wait(1000)
    end
    lib.setVehicleProperties(vehicle, {plate = Config.gasStations[deliveryData.gasStation].plate})
    SetVehicleLivery(vehicle, 0)
    Wait(1000)
    local truckSyncResult, truckSyncMessage = lib.callback.await('lvrp-gas:syncDeliveryTruck', false, vehNet)
    if truckSyncResult then
        deliveryData.vehicle = vehicle
        driveToGasResupply()
    else
        lib.callback.await('lvrp-gas:cancelDelivery')
        if DoesEntityExist(vehicle) then
            DeleteEntity(vehicle)
            deliveryData = nil
        end
    end
end

local deliveryBlip
local deliveryVehicleBlip

function failedDelivery(reason)
    lib.callback.await('lvrp-gas:cancelDelivery')
    lib.notify({position="bottom",type="error",title="Error",description=reason,duration=5000})
    deliveryData = nil
    ClearAllBlipRoutes()
    if DoesBlipExist(deliveryBlip) then
        RemoveBlip(deliveryBlip)
    end
    if DoesBlipExist(deliveryVehicleBlip) then
        RemoveBlip(deliveryVehicleBlip)
    end
end

function driveToGasResupply()
    local deliveryCoords = Config.resupplyAreas[deliveryData.restockAreaIndex]
    deliveryBlip = AddBlipForCoord(vec3(deliveryCoords.x, deliveryCoords.y, deliveryCoords.z))
    SetBlipSprite(deliveryBlip, 479)
    SetBlipColour(deliveryBlip, 1)
    SetBlipScale(deliveryBlip, 1.0)
    SetBlipAsShortRange(deliveryBlip, false)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Gas Supply")
    EndTextCommandSetBlipName(deliveryBlip)
    SetBlipRoute(deliveryBlip, true)
    deliveryVehicleBlip = AddBlipForEntity(deliveryData.vehicle)
    SetBlipSprite(deliveryVehicleBlip, 477)
    SetBlipColour(deliveryVehicleBlip, 0)
    SetBlipScale(deliveryVehicleBlip, 1.0)
    SetBlipAsShortRange(deliveryVehicleBlip, false)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Delivery Vehicle")
    EndTextCommandSetBlipName(deliveryVehicleBlip)

    while deliveryData do
        if not DoesEntityExist(deliveryData.vehicle) then
            failedDelivery("Vehicle no longer exists.")
            return
        end
        if GetEntityHealth(deliveryData.vehicle) <= 0 then
            failedDelivery("The delivery vehicle was destroyed.")
            return
        end
        local helptext = "Go and pickup the shipment of ~r~gas~w~."
        local playerPos = GetEntityCoords(PlayerPedId())
        local distance = #(playerPos - vec3(deliveryCoords.x, deliveryCoords.y, deliveryCoords.z))
        if distance < 100 then
            if Config.upgrades.trucks[deliveryData.level].trailer and not deliveryData.trailer then
                createGasTanker()
            elseif deliveryData.trailer and DoesEntityExist(deliveryData.trailer) then
                helptext = "Connect to the ~r~gas tanker~w~."
                local retval, attachedTrailer = GetVehicleTrailerVehicle(deliveryData.vehicle)
                if deliveryData.trailer == attachedTrailer then
                    driveGasBacktoStation()
                    return
                end
            elseif Config.upgrades.trucks[deliveryData.level].prop then
                helptext = "Go to the ~r~marker~w~ to pickup the ~r~gas~w~."
                DrawMarker(39, deliveryCoords.x, deliveryCoords.y, deliveryCoords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.5, 255,0,0, 255, false, true, 2, false, nil, nil, false)
                if distance < 2.5 then
                    displayHelpNoti("Press ~INPUT_CONTEXT~ to pickup the ~r~gas~w~.", true)
                    if IsControlJustReleased(0, 38) then
                        FreezeEntityPosition(deliveryData.vehicle, true)
                        DoScreenFadeOut(1000)
                        Wait(1500)
                        local propSync, propSyncMessage = lib.callback.await('lvrp-gas:syncDeliveryTrailer', false)
                        FreezeEntityPosition(deliveryData.vehicle, false)
                        createTankProp()
                        DoScreenFadeIn(1000)
                        driveGasBacktoStation()
                        return
                    end
                end
            end
        end

        DrawTextBottomCenter(helptext, 0.5, 0.95)
        Wait(0)
    end
end

function createTankProp()
    local propHash = Config.upgrades.trucks[deliveryData.level].prop
    local truckPos = GetEntityCoords(deliveryData.vehicle)
    RequestModel(propHash)
    while not HasModelLoaded(propHash) do Wait(100) end
    deliveryData.props = {}
    for i = 1, 3 do
        local prop = CreateObject(propHash, truckPos.x, truckPos.y, truckPos.z - 2.0, false, false, false)
        AttachEntityToEntity(prop, deliveryData.vehicle, 0, 0.0, (0.5 - (i * 0.6)), 0.2, 0.0, 0.0, 0.0, true, true, false, false, 2, true)
        table.insert(deliveryData.props, prop)
    end
end

function createGasTanker()
    local trailerHash = GetHashKey(Config.upgrades.trucks[deliveryData.level].trailer)
    RequestModel(trailerHash)
    while not HasModelLoaded(trailerHash) do Wait(100) end
    local trailer = CreateVehicle(trailerHash, Config.resupplyAreas[deliveryData.restockAreaIndex], true, false)
    while not DoesEntityExist(trailer) do Wait(100) end
    local tNet
    for i = 1, 60 do
        local _tNet = NetworkGetNetworkIdFromEntity(trailer)
        if NetworkDoesNetworkIdExist(_tNet) then
            tNet = _tNet
            break
        end
        Wait(1000)
    end
    Wait(1000)
    lib.setVehicleProperties(trailer, {plate = Config.gasStations[deliveryData.gasStation].plate})
    SetVehicleLivery(trailer, 0)
    local trailerSync, trailerSyncMessage = lib.callback.await('lvrp-gas:syncDeliveryTrailer', false, tNet)
    if trailerSync then
        deliveryData.trailer = trailer
    else
        print('FAILED TO SYNC TRAILER', trailerSyncMessage)
        if DoesEntityExist(trailer) then
            DeleteEntity(trailer)
        end
    end
end

function driveGasBacktoStation()
    if DoesBlipExist(deliveryBlip) then
        SetBlipRoute(deliveryBlip, false)
        RemoveBlip(deliveryBlip)
    end
    local returnCoords = vec3(Config.gasStations[deliveryData.gasStation].truckSpawn)
    if gasBlips[deliveryData.gasStation] then
        SetBlipRoute(gasBlips[deliveryData.gasStation], true)
    end
    while deliveryData do
        local helptext = "Drive back to ~r~"..deliveryData.gasStation.."~w~."
        if not DoesEntityExist(deliveryData.vehicle) then
            failedDelivery("Vehicle no longer exists.")
            return
        end
        if GetEntityHealth(deliveryData.vehicle) <= 0 then
            failedDelivery("The delivery vehicle was destroyed.")
            return
        end

        if deliveryData.trailer then
            if not DoesEntityExist(deliveryData.trailer) then
                failedDelivery("Trailer no longer exists.")
                return
            end
            if GetEntityHealth(deliveryData.trailer) <= 0 then
                failedDelivery("The delivery trailer was destroyed.")
                return
            end
            local retval, attachedTrailer = GetVehicleTrailerVehicle(deliveryData.vehicle)
            if not retval or attachedTrailer ~= deliveryData.trailer then
                helptext = "Reconnect to the ~r~gas tanker~w~."
            end
        end

        local playerPos = GetEntityCoords(PlayerPedId())
        local distance = #(playerPos - returnCoords)
        if distance < 15 then
            displayHelpNoti("Press ~INPUT_CONTEXT~ to deliver the ~r~gas~w~.", true)
            if IsControlJustReleased(0, 38) then
                local result, message = lib.callback.await('lvrp-gas:finishDelivery')
                if result then
                    lib.notify({position="bottom",type="success",title="Success",description="Delivery completed"})
                    SetBlipRoute(gasBlips[deliveryData.gasStation], false)
                    if deliveryData.props then
                        for index, prop in ipairs(deliveryData.props) do
                            DeleteEntity(prop)
                        end
                    end
                    deliveryData = nil
                    return
                else
                    lib.notify({position="bottom",type="error",title="Error",description=message})
                end
            end
        end

        DrawTextBottomCenter(helptext, 0.5, 0.95)
        
        Wait(0)
    end
end

RegisterNetEvent('lvrp-gas:reconnectAndResumeGasRun')
AddEventHandler('lvrp-gas:reconnectAndResumeGasRun', function(serverDeliveryData)
    while not playerSpawned do Wait(2500) end
    Wait(2500)
    deliveryData = serverDeliveryData
    if deliveryData.sVehicleNet then
        local vehicle = NetworkGetEntityFromNetworkId(deliveryData.sVehicleNet)
        if DoesEntityExist(vehicle) then
            deliveryData.vehicle = vehicle
        else
            failedDelivery("Delivery vehicle no longer exists")
            return
        end
    end
    if deliveryData.sTrailerNet then
        local trailer = NetworkGetEntityFromNetworkId(deliveryData.sTrailerNet)
        if DoesEntityExist(trailer) then
            deliveryData.trailer = trailer
        else
            failedDelivery("Gas tanker no longer exists")
            return
        end
    end
    if not deliveryData.trailer and not deliveryData.prop then
        driveToGasResupply()
    elseif deliveryData.trailer or deliveryData.prop then
        driveGasBacktoStation()
    end
end)