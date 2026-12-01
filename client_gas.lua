
--target options to fill up a vehicle with gas

exports.ox_target:addModel(GasConfig.pumpModels, {
    {
        distance = 1.5,
        icon = "fas fa-gas-pump",
        label = "Pump Gas",
        canInteract = function(entity)
            local entityPos = GetEntityCoords(entity)
            local playerPos = GetEntityCoords(PlayerPedId())
            local nearHeliStation
            for gasStation, stationData in pairs(Config.gasStations) do
                local distance = #(stationData.blip - entityPos)
                if distance < 25 then
                    nearStation = gasStation
                    break
                end
            end
            if not nearStation or (not gasStationData[nearStation].heli and not gasStationData[nearStation].owner) then
                DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~r~This station has no gas~w~", 100, true)
                return false
            end
            local vehicle
            local vehicleDist = 9999
            local lastVehicle = GetVehiclePedIsIn(PlayerPedId(), true)
            if lastVehicle and DoesEntityExist(lastVehicle) then
                if #(GetEntityCoords(lastVehicle) - entityPos) < 4.0 and #(GetEntityCoords(lastVehicle) - playerPos) < 2.5 then
                    vehicle = lastVehicle
                end
            end
            if not vehicle then
                for index, poolVeh in ipairs(GetGamePool('CVehicle')) do
                    if DoesEntityExist(poolVeh) then
                        local poolVehDist = #(entityPos - GetEntityCoords(poolVeh))
                        if poolVehDist < vehicleDist and poolVehDist < 4.0 and #(GetEntityCoords(poolVeh) - playerPos) < 2.5 then
                            vehicle = poolVeh
                            vehicleDist = poolVehDist
                        end
                    end
                end
            end
            if not vehicle then
                DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~r~No nearby vehicle to fuel~w~", 250, true)
                return false
            end
            if not Entity(vehicle).state.fuelLevel then
                return false
            end
            if Entity(vehicle).state.isFueling then
                -- DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.75, "~r~This vehicle is already being fueled~w~", 250, true)
                return false
            end
            if IsPedInVehicle(PlayerPedId(), vehicle, true) then
                DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~r~Get out of the vehicle to pump gas~w~", 250, true)
                return false
            end
            if not DoesVehicleUseFuel(vehicle) then
                DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~r~This vehicle does not use gas~w~", 250, true)
                return false
            end
            local vehModel = GetEntityModel(vehicle)
            if GasConfig.electricVehicles[vehModel] then
                DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~r~This vehicle is electric and does not take gas~w~", 250, true)
                return false
            end
            if Entity(PlayerPedId()).state.isFueling then
                -- DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.75, "~r~You are already pumping gas to another vehicle~w~", 250, true)
                return false
            end
            if Config.gasStations[nearStation].heli then
                if GetVehicleClass(vehicle) ~= 15 then
                    DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~r~This pump only services helicopters~w~", 250, true)
                    return false
                end
                DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~g~$25~w~ / Liter", 250, true)
            else
                if gasStationData[nearStation].litresAvailable == 0 then
                    DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~r~This station is out of gas~w~", 250, true)
                    return false
                end
                DrawText3DForXTime(entityPos.x, entityPos.y, entityPos.z + 1.8, "~g~$"..gasStationData[nearStation].gasPrice.."~w~ / Liter", 250, true)
            end
            return true
        end,
        onSelect = function(data)
            local entityPos = GetEntityCoords(data.entity)
            local playerPos = GetEntityCoords(PlayerPedId())
            local nearStation
            for gasStation, stationData in pairs(Config.gasStations) do
                local distance = #(stationData.blip - entityPos)
                if distance < 25 then
                    nearStation = gasStation
                    break
                end
            end
            if not nearStation then
                return false
            end
            local vehicle
            local vehicleDist = 9999
            local lastVehicle = GetVehiclePedIsIn(PlayerPedId(), true)
            if lastVehicle and DoesEntityExist(lastVehicle) then
                if #(GetEntityCoords(lastVehicle) - entityPos) < 4.0 and #(GetEntityCoords(lastVehicle) - playerPos) < 2.5 then
                    vehicle = lastVehicle
                end
            end
            if not vehicle then
                for index, poolVeh in ipairs(GetGamePool('CVehicle')) do
                    if DoesEntityExist(poolVeh) then
                        local poolVehDist = #(entityPos - GetEntityCoords(poolVeh))
                        if poolVehDist < vehicleDist and poolVehDist < 4.0 and #(GetEntityCoords(poolVeh) - playerPos) < 2.5 then
                            vehicle = poolVeh
                            vehicleDist = poolVehDist
                        end
                    end
                end
            end
            if not vehicle then
                return false
            end
            if not Entity(vehicle).state.fuelLevel then
                return false
            end
            fuelVehicleWithGas(vehicle, data.entity, nearStation)
        end,
    },
    {
        distance = 1.5,
        label = "Fill Jerry Can",
        icon = "fas fa-hand",
        canInteract = function(entity)
            local entityPos = GetEntityCoords(entity)
            local playerPos = GetEntityCoords(PlayerPedId())
            local nearStation
            for gasStation, stationData in pairs(Config.gasStations) do
                local distance = #(stationData.blip - entityPos)
                if distance < 25 then
                    nearStation = gasStation
                    break
                end
            end
            if not nearStation or not gasStationData[nearStation].owner then
                return false
            end
            local currentWeapon = exports.ox_inventory:getCurrentWeapon()
            if currentWeapon and currentWeapon.name == "WEAPON_PETROLCAN" and not Entity(PlayerPedId()).state.isFueling and currentWeapon.metadata and currentWeapon.metadata.durability then
                return true
            else
                return false
            end
        end,
        onSelect = function(data)
            local entityPos = GetEntityCoords(data.entity)
            local playerPos = GetEntityCoords(PlayerPedId())
            local nearStation
            for gasStation, stationData in pairs(Config.gasStations) do
                local distance = #(stationData.blip - entityPos)
                if distance < 25 then
                    nearStation = gasStation
                    break
                end
            end
            if not nearStation or not gasStationData[nearStation].owner then
                return false
            end
            local currentWeapon = exports.ox_inventory:getCurrentWeapon()
            if not currentWeapon or currentWeapon.name ~= "WEAPON_PETROLCAN" or Entity(PlayerPedId()).state.isFueling or not currentWeapon.metadata or not currentWeapon.metadata.durability then
                return false
            end
            local jerryCanLitersLeft = (25.0 * (currentWeapon.metadata.durability or 0 / 100))
            local jerryCanLitersToFull = 25.0 - jerryCanLitersLeft
            local cost = math.floor(jerryCanLitersToFull * gasStationData[nearStation].gasPrice)
            if cost < 0 then
                cost = 500
            end
            local alert = lib.alertDialog({
                header = gasStation,
                content = 'It will cost $'..cost..' to fill up this jerry can. Are you sure you want to continue?',
                centered = true,
                cancel = true
            })
            if alert and alert == "confirm" then
                local result, message = lib.callback.await('lvrp-gas:fillUpJerryCan', false, nearStation, currentWeapon.slot)
                if result then
                    --if you dont have lb-phone replace with your own phone noti logic
                    if GetResourceState("lb-phone") == "started" then
                        exports["lb-phone"]:SendNotification({
                            app = "Wallet",
                            title = "Transaction",
                            content = message,
                        })
                    end
                else
                    lib.notify({position="bottom",type="error",title="Error",description=message})
                end
            end
        end
    }
})


local refuelingCost = 0

function fuelVehicleWithGas(vehicle, pump, gasStation)
    local result, message = lib.callback.await('lvrp-gas:startPumpingGas', false, gasStation, NetworkGetNetworkIdFromEntity(vehicle), GetVehicleClass(vehicle))
    if not result then
        lib.notify({position="bottom",type="error",title="Error",description=message})
        return
    end

    RequestAnimDict("timetable@gardener@filling_can")
    while not HasAnimDictLoaded("timetable@gardener@filling_can") do Wait(100) end
    TaskTurnPedToFaceEntity(PlayerPedId(), vehicle, 1500)
    TaskPlayAnim(PlayerPedId(), "timetable@gardener@filling_can", "gar_ig_5_filling_can", 8.0, 1.0, -1, 49, 0, false, false, false)

    CreateThread(function()
        Wait(1600)
        SetEntityHeading(PlayerPedId(), GetEntityHeading(PlayerPedId()) - 90.0)
        while Entity(PlayerPedId()).state.isFueling do
            DisableAllControlActions(0)
            EnableControlAction(0, 1, true)--look around
            EnableControlAction(0, 2, true)--look around
            EnableControlAction(0, 249, true)-- talk
            EnableControlAction(0, 202, true)--backspace
            displayHelpNoti("Press ~INPUT_FRONTEND_CANCEL~ to stop pumping gas", true)
            if IsControlJustReleased(0, 202) then
                ClearPedTasks(PlayerPedId())
                Entity(PlayerPedId()).state:set('isFueling', false, true)
            end
            local currentFuelPercent = Entity(vehicle).state.fuelLevel
            local formattedFuelPercent = string.format("%.2f", currentFuelPercent)
            local classMaxLiters = GasConfig.vehicleClasses[GetVehicleClass(vehicle)].maxLiters
            local currentFuelLiters = (classMaxLiters * (currentFuelPercent / 100))
            local formattedLiters = string.format("%.1f", currentFuelLiters)
            local pumpPos = GetEntityCoords(pump)

            if Config.gasStations[gasStation].heli then
                DrawText3D(pumpPos.x, pumpPos.y, pumpPos.z + 1.9, "~g~$25~w~ / Liter\n" .. formattedLiters .. "/"..classMaxLiters.." Liters ("..formattedFuelPercent.."%)\nThis sale ~g~$"..refuelingCost)
            else
                DrawText3D(pumpPos.x, pumpPos.y, pumpPos.z + 1.9, "~g~$" .. gasStationData[gasStation].gasPrice .. "~w~ / Liter\n" .. formattedLiters .. "/"..classMaxLiters.." Liters ("..formattedFuelPercent.."%)\nThis sale ~g~$"..refuelingCost)
            end

            Wait(0)
        end
    end)
end

RegisterNetEvent('lvrp-gas:updateVehiclesGasAmount')
AddEventHandler('lvrp-gas:updateVehiclesGasAmount', function(vehNet, percent)
    local vehicle = NetworkGetEntityFromNetworkId(vehNet)
    if vehicle and DoesEntityExist(vehicle) then
        SetVehicleFuelLevel(vehicle, percent)
    end
end)

RegisterNetEvent('lvrp-gas:updateGasPumpingStatus')
AddEventHandler('lvrp-gas:updateGasPumpingStatus', function(newPrice, isDone, gasStation)
    refuelingCost = newPrice
    if isDone then
        if GetResourceState("lb-phone") == "started" then
            exports["lb-phone"]:SendNotification({
                app = "Wallet",
                title = "Transaction",
                content = "You spent $" .. refuelingCost .. " at " .. gasStation,
            })
        end
        ClearPedTasks(PlayerPedId())
    end
end)

CreateThread(function()
	local lastEntity = 0
	while true do
		local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
		if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == PlayerPedId() and lastEntity ~= vehicle then
			lastEntity = vehicle
            if GasConfig.electricVehicles[GetEntityModel(vehicle)] then --electric
                SetFuelConsumptionState(false)
                SetVehicleFuelLevel(vehicle, 100.0) --right now just set electric vehicles to 100% fuel, adjust later if we do electric charging
                Entity(vehicle).state:set('fuelLevel', 100.0, true)
            else --gas car
                SetFuelConsumptionState(true)
                SetFuelConsumptionRateMultiplier(GasConfig.vehicleClasses[GetVehicleClass(vehicle)].consumptionRate)
                print(vehicle, GasConfig.vehicleClasses[GetVehicleClass(vehicle)].consumptionRate, Entity(vehicle).state.fuelLevel)
                Wait(1000)
                if Entity(vehicle).state.fuelLevel then
                    SetVehicleFuelLevel(vehicle, Entity(vehicle).state.fuelLevel)
                else
                    local fuelRng = math.random(GasConfig.pedCarGasRngMin, GasConfig.pedCarGasRngMax) + 0.0
                    SetVehicleFuelLevel(vehicle, fuelRng)
                    print('set vehicles fuel to rng', fuelRng)
                end
                while vehicle and DoesEntityExist(vehicle) and GetPedInVehicleSeat(vehicle, -1) == PlayerPedId() do
                    Entity(vehicle).state:set('fuelLevel', GetVehicleFuelLevel(vehicle), true)
                    Wait(1000)
                end
                lastEntity = 0
            end
		end
		Wait(1000)
	end
end)

function isVehicleElectric(vehicle)
    if not DoesEntityExist(vehicle) then
        return false
    end
    return GasConfig.electricVehicles[GetEntityModel(vehicle)]
end

CreateThread(function()
    while not LocalPlayer.state.playerSpawned do Wait(1000) end
    while true do
        local sleep = 1000

        local currentWeapon = exports.ox_inventory:getCurrentWeapon()
        if currentWeapon and currentWeapon.name == "WEAPON_PETROLCAN" and currentWeapon.metadata and currentWeapon.metadata.durability > 0 and not Entity(PlayerPedId()).state.isFueling then
            sleep = 0
            local playerPos = GetEntityCoords(PlayerPedId())
            for index, poolVehicle in ipairs(GetGamePool("CVehicle")) do
                if DoesEntityExist(poolVehicle) and Entity(poolVehicle).state.fuelLevel and not GasConfig.electricVehicles[GetEntityModel(poolVehicle)] then
                    local tankOffset = GetOffsetFromEntityInWorldCoords(poolVehicle, -0.75, -1.5, 0.5)
                    local distance = #(playerPos - tankOffset)
                    if distance < 1.5 then
                        DrawText3D(tankOffset.x, tankOffset.y, tankOffset.z, "Press ~b~[E]~w~ to fuel\nvehicle with jerry can")
                        if IsControlJustReleased(0, 38) then
                            fuelVehicleWithJerryCan(currentWeapon, poolVehicle, tankOffset)
                        end
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

function fuelVehicleWithJerryCan(currentWeapon, poolVehicle, tankOffset)
    local result, message = lib.callback.await('lvrp-gas:useJerryCan', false, currentWeapon.slot, NetworkGetNetworkIdFromEntity(poolVehicle), GetVehicleClass(poolVehicle))
    if result then
        TaskTurnPedToFaceCoord(PlayerPedId(), tankOffset.x, tankOffset.y, tankOffset.z, -1)
        Wait(1000)
        RequestAnimDict("weapons@misc@jerrycan@")
        while not HasAnimDictLoaded("weapons@misc@jerrycan@") do Wait(100) end
        TaskPlayAnim(PlayerPedId(), "weapons@misc@jerrycan@", "fire", 8.0, 1.0, -1, 49, 0, false, false, false)

        CreateThread(function()
            while Entity(PlayerPedId()).state.isFueling do
                DisableAllControlActions(0)
                EnableControlAction(0, 1, true)--look around
                EnableControlAction(0, 2, true)--look around
                EnableControlAction(0, 249, true)-- talk
                EnableControlAction(0, 202, true)--backspace
                displayHelpNoti("Press ~INPUT_FRONTEND_CANCEL~ to stop fueling", true)
                if IsControlJustReleased(0, 202) then
                    Entity(PlayerPedId()).state:set('isFueling', false, true)
                end
                local currentFuelPercent = Entity(poolVehicle).state.fuelLevel
                local formattedFuelPercent = string.format("%.2f", currentFuelPercent)
                local classMaxLiters = GasConfig.vehicleClasses[GetVehicleClass(poolVehicle)].maxLiters
                local currentFuelLiters = (classMaxLiters * (currentFuelPercent / 100))
                local formattedLiters = string.format("%.1f", currentFuelLiters)
                
                DrawText3D(tankOffset.x, tankOffset.y, tankOffset.z, formattedLiters .. "/"..classMaxLiters.." Liters ("..formattedFuelPercent.."%)")

                Wait(0)
            end
            ClearPedTasks(PlayerPedId())
        end)
    else
        lib.notify({position="bottom",type="error",title="Error",description=message})
    end
end