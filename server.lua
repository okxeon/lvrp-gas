local ESX
ESX = exports['es_extended']:getSharedObject()
local gasStationData = {}
local canManageStation = true
local gasStationResupplies = {}

--some server info
--this script will create a table to track the gas station info and will only save itself 60s before a tx admin server restart / shutdown
--the script assumes players have their money in an accounts dict within the users table of the database, if this is not the case you'll need to adjust this
--the script assumes player owned vehicles are stored in a table called owned_vehicles, and the properties of the vehicle are stored in `vehicle`. This is for saving vehicle fuel even if they dont store their car

function createTable()
    MySQL.update.await([[CREATE TABLE IF NOT EXISTS `gas_stations` (`name` VARCHAR(50) NOT NULL COLLATE 'utf8mb3_general_ci', `data` TEXT NOT NULL DEFAULT '{}' COLLATE 'utf8mb3_general_ci', PRIMARY KEY (`name`) USING BTREE) COLLATE='utf8mb3_general_ci' ENGINE=InnoDB;]])
end

function loadGasStationOwners()
    Wait(1000)
    createTable()
    local gasDb = MySQL.prepare.await('SELECT * FROM `gas_stations`')
    if gasDb then
        if #gasDb == 0 then
            gasDb = {gasDb}
        end
        for index, indexData in ipairs(gasDb) do
            gasStationData[indexData.name] = json.decode(indexData.data)
            if gasStationData[indexData.name].owner and gasStationData[indexData.name].litresAvailable <= 0.0 then
                if gasStationData[indexData.name].dateEmpty and gasStationData[indexData.name].dateEmpty + 604800 < os.time() then
                    local salePrice = math.floor(Config.gasStations[indexData.name].stationPrice * 0.5)
                    local oldOwner = gasStationData[indexData.name].owner
                    gasStationData[indexData.name].owned = false
                    gasStationData[indexData.name].owner = nil
                    gasStationData[indexData.name].keys = {}
                    gasStationData[indexData.name].bankAccount = 0
                    gasStationData[indexData.name].upgrades = {truck = 1, relationship = 1, capacity = 1}

                    local oldOwnersAccounts = MySQL.prepare.await('SELECT `accounts` FROM `users` WHERE `identifier` = ?', {oldOwner})
                    oldOwnersAccounts = json.decode(oldOwnersAccounts)
                    oldOwnersAccounts.bank += salePrice
                    MySQL.update.await('UPDATE `users` SET `accounts` = ? WHERE `identifier` = ?', {
                        json.encode(oldOwnersAccounts),
                        oldOwner
                    })
                    print('removed ' .. indexData.name .. " from " .. oldOwner)
                elseif not gasStationData[indexData.name].dateEmpty then
                    gasStationData[indexData.name].dateEmpty = os.time()
                end
            end
        end
    end
    for gasStation, stationData in pairs(Config.gasStations) do
        if not gasStationData[gasStation] then
            if stationData.heli then
                print('loaded heli gas station', gasStation)
                gasStationData[gasStation] = {heli = true, owned = false, owner = nil, keys = {}, upgrades = {truck = 1, relationship = 1, capacity = 1}, gasPrice = 25.0, litresAvailable = 99999999.0, capacity = 99999999.0, bankAccount = 0, upgradeCost = 0.0}
            else
                gasStationData[gasStation] = {owned = false, owner = nil, keys = {}, upgrades = {truck = 1, relationship = 1, capacity = 1}, gasPrice = 10.0, litresAvailable = 0.0, capacity = 5000.0, bankAccount = 0, upgradeCost = math.floor(stationData.stationPrice * 0.1)}
                local r1 = MySQL.update.await('INSERT INTO `gas_stations` (`name`, `data`) VALUES (?, ?)', {gasStation, json.encode(gasStationData[gasStation])})
            end
        end
    end
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, true)
end

loadGasStationOwners()

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    if not xPlayer then
        return
    end
    TriggerClientEvent('lvrp-gas:syncStationData', playerId, gasStationData, true)
    if gasStationResupplies[xPlayer.identifier] then
        TriggerClientEvent('lvrp-gas:reconnectAndResumeGasRun', playerId, gasStationResupplies[xPlayer.identifier])
    end
end)

--the script only saves itself before a schedules restart
AddEventHandler('txAdmin:events:scheduledRestart', function(eventData)
    if eventData.secondsRemaining == 60 then
        canManageStation = false
        CreateThread(function()
            for gasStation, stationData in pairs(gasStationData) do
                local r1 = MySQL.update.await('UPDATE `gas_stations` SET `data` = ? WHERE `name` = ?', {json.encode(stationData), gasStation})
            end
        end)
    end
end)

lib.callback.register('lvrp-gas:purchaseGasStation', function(source, gasStation)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:purchaseGasStation', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if gasStationData[gasStation].owned then
        return false, "This gas station already has an owner"
    end
    local playersBank = xPlayer.getAccount('bank').money
    if Config.gasStations[gasStation].stationPrice > playersBank then
        return false, "You dont have enough money to buy this gas station."
    end
    xPlayer.removeAccountMoney('bank', Config.gasStations[gasStation].stationPrice)
    gasStationData[gasStation].owned = true
    gasStationData[gasStation].owner = xPlayer.identifier

    if Config.gasStations[gasStation].doors then
        for index, doorName in ipairs(Config.gasStations[gasStation].doors) do
            local doorConfig = exports.ox_doorlock:getDoorFromName(doorName)
            if doorConfig then
                local characters = doorConfig.characters or {}
                table.insert(characters, xPlayer.identifier)
                doorConfig.characters = characters
                exports.ox_doorlock:editDoor(doorConfig.id, doorConfig)
            end
        end
    end

    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, true)
    return true
end)

lib.callback.register('lvrp-gas:updateFuelPrice', function(source, gasStation, newPrice)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:updateFuelPrice', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier and not gasStationData[gasStation].keys[xPlayer.identifier] then
        return false, "You can not manage this gas station."
    end
    if type(newPrice) ~= "number" then
        return false, "Invalid "
    end
    if newPrice > 25 or newPrice < 0 then
        return false, "Gas must be within 0 and 25 dollars per liter."
    end
    gasStationData[gasStation].gasPrice = newPrice
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, true, gasStation)
    return true
end)

lib.callback.register('lvrp-gas:purchaseUpgrade', function(source, gasStation, upgradeName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:purchaseUpgrade', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier and not gasStationData[gasStation].keys[xPlayer.identifier] then
        return false, "You can not manage this gas station."
    end
    if upgradeName == "truck" then
        if gasStationData[gasStation].upgrades.truck == 4 then
            return false, "You already have the max truck upgrade available."
        end
        if gasStationData[gasStation].bankAccount < gasStationData[gasStation].upgradeCost then
            return false, "There is not enough money in the gas stations bank account to purchase this upgrade."
        end
        gasStationData[gasStation].bankAccount -= gasStationData[gasStation].upgradeCost
        gasStationData[gasStation].upgrades.truck += 1
        TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
        return true
    elseif upgradeName == "relationship" then
        if gasStationData[gasStation].upgrades.relationship == 5 then
            return false, "You already have the max relationship upgrade available."
        end
        if gasStationData[gasStation].bankAccount < gasStationData[gasStation].upgradeCost then
            return false, "There is not enough money in the gas stations bank account to purchase this upgrade."
        end
        gasStationData[gasStation].bankAccount -= gasStationData[gasStation].upgradeCost
        gasStationData[gasStation].upgrades.relationship += 1
        TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
        return true
    elseif upgradeName == "capacity" then
        if gasStationData[gasStation].upgrades.relationship == 10 then
            return false, "You already have the max capacity upgrade available."
        end
        if gasStationData[gasStation].bankAccount < gasStationData[gasStation].upgradeCost then
            return false, "There is not enough money in the gas stations bank account to purchase this upgrade."
        end
        gasStationData[gasStation].bankAccount -= gasStationData[gasStation].upgradeCost
        gasStationData[gasStation].upgrades.capacity += 1
        gasStationData[gasStation].capacity = Config.upgrades.capacity[gasStationData[gasStation].upgrades.capacity]
        TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
        return true
    else
        return false, "Invalid upgrade"
    end
end)

lib.callback.register('lvrp-gas:giveStationKey', function(source, gasStation, targetId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:giveStationKey', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier then
        return false, "You are not the owner."
    end
    local tPlayer = ESX.GetPlayerFromId(targetId)
    if not tPlayer then
        return false, "There is no player with ID " .. targetId .. ' online currently.'
    end
    if gasStationData[gasStation].keys[tPlayer.identifier] then
        return true, "This player already has keys to the gas station."
    end
    gasStationData[gasStation].keys[tPlayer.identifier] = tPlayer.getName()
    if Config.gasStations[gasStation].doors then
        for index, doorName in ipairs(Config.gasStations[gasStation].doors) do
            local doorConfig = exports.ox_doorlock:getDoorFromName(doorName)
            if doorConfig then
                local characters = doorConfig.characters or {}
                table.insert(characters, tPlayer.identifier)
                doorConfig.characters = characters
                exports.ox_doorlock:editDoor(doorConfig.id, doorConfig)
            end
        end
    end
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
    TriggerClientEvent('ox_lib:notify', targetId, {
        title = 'Info',
        description = 'You have been given keys to ' .. gasStation,
        type = 'info'
    })
    return true
end)

lib.callback.register('lvrp-gas:takeStationKey', function(source, gasStation, identifier)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:takeStationKey', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier then
        return false, "You are not the owner."
    end
    if not gasStationData[gasStation].keys[identifier] then
        return true, "This player dosent seem to have keys"
    end
    gasStationData[gasStation].keys[identifier] = nil
    if Config.gasStations[gasStation].doors then
        for index, doorName in ipairs(Config.gasStations[gasStation].doors) do
            local doorConfig = exports.ox_doorlock:getDoorFromName(doorName)
            if doorConfig then
                local characters = doorConfig.characters or {}
                for _index, charIdentifier in ipairs(characters) do
                    if charIdentifier == identifier then
                        table.remove(characters, _index)
                    end
                end
                doorConfig.characters = characters
                exports.ox_doorlock:editDoor(doorConfig.id, doorConfig)
            end
        end
    end
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
    return true
end)

lib.callback.register('lvrp-gas:depositFunds', function(source, gasStation, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:depositFunds', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier and not gasStationData[gasStation].keys[xPlayer.identifier] then
        return false, "You can not manage this gas station."
    end
    local playersBank = xPlayer.getAccount('bank').money
    if playersBank < amount then
        return false, "You dont have $" ..amount .. " to deposit."
    end
    xPlayer.removeAccountMoney('bank', amount)
    gasStationData[gasStation].bankAccount += amount
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
    return true
end)

lib.callback.register('lvrp-gas:withdrawFunds', function(source, gasStation, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:withdrawFunds', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier then
        return false, "Only the owner can withdraw gas station funds."
    end
    if gasStationData[gasStation].bankAccount < amount then
        return false, "The bank account dosent have $" ..amount .. " to withdraw."
    end
    xPlayer.addAccountMoney('bank', amount)
    gasStationData[gasStation].bankAccount -= amount
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
    return true
end)

lib.callback.register('lvrp-gas:startDelivery', function(source, gasStation, level)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not ESX.CanTriggerEvent('lvrp-gas:startDelivery', source, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier and not gasStationData[gasStation].keys[xPlayer.identifier] then
        return false, "You can not manage this gas station."
    end
    if level > 4 or level < 1 then
        return false, "Invalid level"
    end
    if gasStationResupplies[xPlayer.identifier] then
        return false, "You are already on a resupply mission."
    end
    local restockCost = (Config.gasRestocks[level].price - ((gasStationData[gasStation].upgrades.relationship * 0.05) * Config.gasRestocks[level].price))
    if gasStationData[gasStation].bankAccount < restockCost then
        return false, "The gas station does not have $" .. restockCost .. " to start this restock."
    end

    local restockAreaIndex
    for i = 1, #Config.resupplyAreas do
        local rng = math.random(#Config.resupplyAreas)
        local flag = false
        for _identifier, resupplyData in pairs(gasStationResupplies) do
            if resupplyData.restockAreaIndex == rng then
                flag = true
                break
            end
        end
        if not flag then
            restockAreaIndex = rng
            break
        end
    end
    if not restockAreaIndex then
        return false, "No supplier has gas available right now. Try again later."
    end
    gasStationData[gasStation].bankAccount -= restockCost
    gasStationResupplies[xPlayer.identifier] = {gasStation = gasStation, level = level, restockAreaIndex = restockAreaIndex}
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
    return true, "", gasStationResupplies[xPlayer.identifier]
end)

lib.callback.register('lvrp-gas:syncDeliveryTruck', function(source, vehNet)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStationResupplies[xPlayer.identifier] then
        return false, "You are not on a resupply mission."
    end
    local vehicle = NetworkGetEntityFromNetworkId(vehNet)
    if not DoesEntityExist(vehicle) then
        return false, "This vehicle does not exist"
    end
    gasStationResupplies[xPlayer.identifier].sVehicle = vehicle
    gasStationResupplies[xPlayer.identifier].sVehicleNet = vehNet
    exports['lvrp-carkeys']:giveKey(source, Config.gasStations[gasStationResupplies[xPlayer.identifier].gasStation].plate, nil)
    return true
end)

lib.callback.register('lvrp-gas:syncDeliveryTrailer', function(source, tNet)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStationResupplies[xPlayer.identifier] then
        return false, "You are not on a resupply mission."
    end
    if tNet then
        local trailer = NetworkGetEntityFromNetworkId(tNet)
        if not DoesEntityExist(trailer) then
            return false, "This trailer does not exist"
        end
        gasStationResupplies[xPlayer.identifier].sTrailer = trailer
        gasStationResupplies[xPlayer.identifier].sTrailerNet = tNet
    else
        gasStationResupplies[xPlayer.identifier].prop = true
    end
    return true
end)

lib.callback.register('lvrp-gas:finishDelivery', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not ESX.CanTriggerEvent('lvrp-gas:finishDelivery', source, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not gasStationResupplies[xPlayer.identifier] then
        return false, "You are not on a resupply mission."
    end
    if not gasStationResupplies[xPlayer.identifier].sTrailer and not gasStationResupplies[xPlayer.identifier].prop then
        return false, "You havent picked up the shipment yet"
    end
    local playerPed = GetPlayerPed(source)
    local playerPos = GetEntityCoords(playerPed)
    local distance = #(playerPos - vec3(Config.gasStations[gasStationResupplies[xPlayer.identifier].gasStation].truckSpawn))
    if distance > 25 then
        return false, "You are not close enough to your gas station"
    end
    if DoesEntityExist(gasStationResupplies[xPlayer.identifier].sTrailer) then
        DeleteEntity(gasStationResupplies[xPlayer.identifier].sTrailer)
    end
    if DoesEntityExist(gasStationResupplies[xPlayer.identifier].sVehicle) then
        DeleteEntity(gasStationResupplies[xPlayer.identifier].sVehicle)
    end
    local gasStation = gasStationResupplies[xPlayer.identifier].gasStation
    local gasDeliveryAmount = Config.gasRestocks[gasStationResupplies[xPlayer.identifier].level].litres
    if gasStationData[gasStation].litresAvailable + gasDeliveryAmount > gasStationData[gasStation].capacity then --delivering more than what the station can hold
        gasStationData[gasStation].litresAvailable = gasStationData[gasStation].capacity --set to max can hold
    else
        gasStationData[gasStation].litresAvailable += gasDeliveryAmount
    end
    gasStationData[gasStation].dateEmpty = nil
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, true, gasStation)
    exports['lvrp-carkeys']:takeKey(source, Config.gasStations[gasStationResupplies[xPlayer.identifier].gasStation].plate, nil)
    gasStationResupplies[xPlayer.identifier] = nil
    return true
end)

lib.callback.register('lvrp-gas:cancelDelivery', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStationResupplies[xPlayer.identifier] then
        return false, "You are already on a resupply mission."
    end
    gasStationResupplies[xPlayer.identifier] = nil
    return true
end)

lib.callback.register('lvrp-gas:startPumpingGas', function(source, gasStation, vehicleNet, vehicleClass)
    local xPlayer = ESX.GetPlayerFromId(source)
    local playerPed = GetPlayerPed(source)
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    local isHeliGasStation = false
    if Config.gasStations[gasStation].heli then
        isHeliGasStation = true
    end
    if gasStationData[gasStation].litresAvailable <= 0 then
        return false, "This gas station has no gas available"
    end
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNet)
    if not DoesEntityExist(vehicle) then
        return false, "Invalid vehicle"
    end
    local vehiclePos = GetEntityCoords(vehicle)
    if Entity(playerPed).state.isFueling then
        return false, "You are already pumping gas"
    end
    if not Entity(vehicle).state.fuelLevel then
        return false, "Invalid vehicle fuel level"
    end
    local currentFuelPercent = Entity(vehicle).state.fuelLevel
    if math.ceil(currentFuelPercent) == 100 then
        return false, "This vehicle cannot hold any more gas"
    end

    Entity(playerPed).state:set('isFueling', true, true)
    Entity(vehicle).state:set('isFueling', true, true)

    local classMaxLiters = GasConfig.vehicleClasses[vehicleClass].maxLiters
    local vehiclesFuelInLiters = (classMaxLiters * (currentFuelPercent / 100))
    local pricePerLiter = gasStationData[gasStation].gasPrice
    local totalGasCost = 0

    local function stopPumpingGas(reason)
        Entity(playerPed).state:set('isFueling', false, true)
        if DoesEntityExist(vehicle) then
            Entity(vehicle).state:set('isFueling', false, true)
            local netOwner = NetworkGetEntityOwner(vehicle)
            if netOwner then
                TriggerClientEvent('lvrp-gas:updateVehiclesGasAmount', netOwner, vehicleNet, ((vehiclesFuelInLiters / classMaxLiters) * 100))
                Entity(vehicle).state:set('fuelLevel', ((vehiclesFuelInLiters / classMaxLiters) * 100), true)
            end
        end
        TriggerClientEvent('lvrp-gas:updateGasPumpingStatus', source, totalGasCost, true, gasStation)
        if gasStationData[gasStation].litresAvailable <= 0 then
            gasStationData[gasStation].dateEmpty = os.time()
            TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, true, gasStation)
        else
            TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, false, gasStation)
        end
    end

    CreateThread(function()
        while Entity(playerPed).state.isFueling do

            if not DoesEntityExist(vehicle) then
                stopPumpingGas("Gas pumping stopped - the vehicle went missing.")
                return
            end

            if #(GetEntityCoords(vehicle) - vehiclePos) > 4.0 then
                stopPumpingGas("Gas pumping stopped - the vehicle moved too far from the pump.")
                return
            end

            local gasAvailableThisCycle = 1.0
            if gasStationData[gasStation].litresAvailable < gasAvailableThisCycle then
                gasAvailableThisCycle = gasStationData[gasStation].litresAvailable
            end

            if gasAvailableThisCycle <= 0 then
                stopPumpingGas("Gas pumping stopped - the station ran out of gas.")
                return
            end
            
            if vehiclesFuelInLiters + gasAvailableThisCycle <= classMaxLiters then --needs at least 1 liter for this cycle
                if xPlayer.getAccount('bank').money < math.floor(pricePerLiter * gasAvailableThisCycle) then
                    stopPumpingGas("Gas pumping stopped - you dont have enough money.")
                    return
                else
                    xPlayer.removeAccountMoney('bank', math.floor(pricePerLiter * gasAvailableThisCycle))
                    totalGasCost += math.floor(pricePerLiter * gasAvailableThisCycle)
                    vehiclesFuelInLiters += gasAvailableThisCycle
                    if not isHeliGasStation then
                        gasStationData[gasStation].litresAvailable -= gasAvailableThisCycle
                        gasStationData[gasStation].bankAccount += math.floor(pricePerLiter * gasAvailableThisCycle)
                    end
                    local netOwner = NetworkGetEntityOwner(vehicle)
                    if netOwner then
                        TriggerClientEvent('lvrp-gas:updateVehiclesGasAmount', netOwner, vehicleNet, ((vehiclesFuelInLiters / classMaxLiters) * 100))
                        Entity(vehicle).state:set('fuelLevel', ((vehiclesFuelInLiters / classMaxLiters) * 100), true)
                    end
                    TriggerClientEvent('lvrp-gas:updateGasPumpingStatus', source, totalGasCost, false, gasStation)
                end
            else --needs less than a liter for this cycle
                local gasNeededToFinishFueling = classMaxLiters - vehiclesFuelInLiters

                if xPlayer.getAccount('bank').money < math.floor(pricePerLiter * gasNeededToFinishFueling) then
                    stopPumpingGas("Gas pumping stopped - you dont have enough money.")
                    return
                end

                if gasAvailableThisCycle > gasNeededToFinishFueling then
                    xPlayer.removeAccountMoney('bank', math.floor(pricePerLiter * gasNeededToFinishFueling))
                    totalGasCost += math.floor(pricePerLiter * gasNeededToFinishFueling)
                    vehiclesFuelInLiters += gasNeededToFinishFueling
                    if not isHeliGasStation then
                        gasStationData[gasStation].litresAvailable -= gasNeededToFinishFueling
                        gasStationData[gasStation].bankAccount += math.floor(pricePerLiter * gasNeededToFinishFueling)
                    end
                    stopPumpingGas("Gas pumping stopped - your car is filled.")
                    return
                else
                    xPlayer.removeAccountMoney('bank', math.floor(pricePerLiter * gasAvailableThisCycle))
                    totalGasCost += math.floor(pricePerLiter * gasAvailableThisCycle)
                    vehiclesFuelInLiters += gasAvailableThisCycle
                    if not isHeliGasStation then
                        gasStationData[gasStation].litresAvailable -= gasAvailableThisCycle
                        gasStationData[gasStation].bankAccount += math.floor(pricePerLiter * gasAvailableThisCycle)
                    end
                    stopPumpingGas("Gas pumping stopped - the station is out of gas.")
                    return
                end
            end

            Wait(500)
        end
        TriggerClientEvent('lvrp-gas:updateGasPumpingStatus', source, totalGasCost, true, gasStation)
        if DoesEntityExist(vehicle) then
            Entity(vehicle).state:set('isFueling', false, true)
        end
    end)
    return true
end)

lib.callback.register('lvrp-gas:sellGasStation', function(source, gasStation)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:sellGasStation', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier then
        return false, "You are not the owner."
    end
    local salePrice = math.floor(Config.gasStations[gasStation].stationPrice * 0.8)
    gasStationData[gasStation].owned = false
    gasStationData[gasStation].owner = nil
    gasStationData[gasStation].keys = {}
    gasStationData[gasStation].bankAccount = 0
    gasStationData[gasStation].upgrades = {truck = 1, relationship = 1, capacity = 1}
    xPlayer.addAccountMoney('bank', salePrice)
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, true, gasStation)
    return true, "You sold the gas station for $"..salePrice
end)

lib.callback.register('lvrp-gas:transferGasStation', function(source, gasStation, identifier)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "Invalid gas station"
    end
    if not ESX.CanTriggerEvent('lvrp-gas:transferGasStation', gasStation, 1000) then
        return false, "You are trying to access this resource too quickly."
    end
    if not canManageStation then
        return false, "You cannot perform this action right now."
    end
    if not Config.gasStations[gasStation] then
        return false, "Invalid gas station"
    end
    if not gasStationData[gasStation].owner == xPlayer.identifier then
        return false, "You are not the owner."
    end
    local tPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if not tPlayer then
        return false, "The key holder selected is not in city."
    end
    local playerPed = GetPlayerPed(source)
    local tPlayerPed = GetPlayerPed(tPlayer.source)
    local distance = #(GetEntityCoords(playerPed) - GetEntityCoords(tPlayerPed))
    if distance > 100 then
        return false, "The key holder you are trying to transfer the gas station to is too far away. They need to be with you."
    end
    gasStationData[gasStation].owner = tPlayer.identifier
    gasStationData[gasStation].keys[xPlayer.identifier] = xPlayer.getName()
    gasStationData[gasStation].keys[tPlayer.identifier] = nil
    TriggerClientEvent('lvrp-gas:syncStationData', -1, gasStationData, true, gasStation)
    return true
end)

lib.callback.register('lvrp-gas:useJerryCan', function(source, slotId, vehicleNet, vehicleClass)
    local xPlayer = ESX.GetPlayerFromId(source)
    local playerPed = GetPlayerPed(source)
    if not slotId then 
        return false, "No jerry can"
    end
    local slotData = exports.ox_inventory:GetSlot(source, slotId)
    if not slotData or slotData.name ~= "WEAPON_PETROLCAN" then
        return false, "Invalid jerry can"
    end
    if not slotData.metadata or not slotData.metadata.durability then
        return false, "This jerry can is empty"
    end
    if slotData.metadata.durability <= 0 then
        return false, "This jerry can is empty"
    end
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNet)
    if not DoesEntityExist(vehicle) then
        return false, "The vehicle does not exist"
    end
    if Entity(vehicle).state.isFueling then
        return false, "This vehicle is already being fueled"
    end
    if Entity(playerPed).state.isFueling then
        return false, "You are already fueling a vehicle"
    end
    if GasConfig.electricVehicles[GetEntityModel(vehicle)] then
        return false, "Electric vehicles cannot be fueled with gas."
    end
    local currentFuelPercent = Entity(vehicle).state.fuelLevel or 0.0
    Entity(playerPed).state:set('isFueling', true, true)
    Entity(vehicle).state:set('isFueling', true, true)

    local classMaxLiters = GasConfig.vehicleClasses[vehicleClass].maxLiters
    local vehiclesFuelInLiters = (classMaxLiters * (currentFuelPercent / 100))

    local function stopPumpingGas(reason)
        Entity(playerPed).state:set('isFueling', false, true)
        if DoesEntityExist(vehicle) then
            Entity(vehicle).state:set('isFueling', false, true)
            local netOwner = NetworkGetEntityOwner(vehicle)
            if netOwner then
                TriggerClientEvent('lvrp-gas:updateVehiclesGasAmount', netOwner, vehicleNet, ((vehiclesFuelInLiters / classMaxLiters) * 100))
                Entity(vehicle).state:set('fuelLevel', ((vehiclesFuelInLiters / classMaxLiters) * 100), true)
            end
        end
        TriggerClientEvent('ox_lib:notify', source, {
            title = 'Info',
            description = reason,
            type = 'info'
        })
    end

    CreateThread(function()
        while Entity(playerPed).state.isFueling do

            if not DoesEntityExist(vehicle) then
                stopPumpingGas("Fueling stopped - the vehicle went missing.")
                return
            end

            if #(GetEntityCoords(vehicle) - GetEntityCoords(playerPed)) > 4.0 then
                stopPumpingGas("Fueling stopped - the vehicle moved too far from you.")
                return
            end

            local slotData = exports.ox_inventory:GetSlot(source, slotId)
            if not slotData or slotData.name ~= "WEAPON_PETROLCAN" then
                stopPumpingGas("Jerry can has moved slots.")
                return
            end
            if not slotData.metadata or not slotData.metadata.durability then
                stopPumpingGas("Jerry can is empty.")
                return
            end
            if slotData.metadata.durability <= 0 then
                stopPumpingGas("Jerry can is empty.")
                return
            end

            local jerryCanLitersLeft = (25.0 * (slotData.metadata.durability / 100))
            local gasAvailableThisCycle = 0.5
            if jerryCanLitersLeft < gasAvailableThisCycle then
                gasAvailableThisCycle = jerryCanLitersLeft
            end

            if gasAvailableThisCycle <= 0 then
                stopPumpingGas("Fueling stopped - the jerry can is empty.")
                return
            end
            
            if vehiclesFuelInLiters + gasAvailableThisCycle <= classMaxLiters then --needs at least half a liter for this cycle
                vehiclesFuelInLiters += gasAvailableThisCycle
                jerryCanLitersLeft -= gasAvailableThisCycle
                exports.ox_inventory:SetDurability(source, slotId, math.floor((jerryCanLitersLeft / 25.0) * 100))
                local netOwner = NetworkGetEntityOwner(vehicle)
                if netOwner then
                    TriggerClientEvent('lvrp-gas:updateVehiclesGasAmount', netOwner, vehicleNet, ((vehiclesFuelInLiters / classMaxLiters) * 100))
                    Entity(vehicle).state:set('fuelLevel', ((vehiclesFuelInLiters / classMaxLiters) * 100), true)
                end
            else --needs less than a liter for this cycle
                local gasNeededToFinishFueling = classMaxLiters - vehiclesFuelInLiters

                if gasAvailableThisCycle > gasNeededToFinishFueling then
                    vehiclesFuelInLiters += gasNeededToFinishFueling
                    jerryCanLitersLeft -= gasNeededToFinishFueling
                    exports.ox_inventory:SetDurability(source, slotId, math.floor((jerryCanLitersLeft / 25.0) * 100))
                    stopPumpingGas("Fueling stopped - your car is filled.")
                    return
                else
                    xPlayer.removeAccountMoney('bank', math.floor(pricePerLiter * gasAvailableThisCycle))
                    vehiclesFuelInLiters += gasAvailableThisCycle
                    jerryCanLitersLeft -= gasAvailableThisCycle
                    exports.ox_inventory:SetDurability(source, slotId, math.floor((jerryCanLitersLeft / 25.0) * 100))
                    stopPumpingGas("Fueling stopped - the jerry can is out of gas.")
                    return
                end
            end

            Wait(1000)
        end
        if DoesEntityExist(vehicle) then
            Entity(vehicle).state:set('isFueling', false, true)
            Entity(playerPed).state:set('isFueling', false, true)
        end
    end)
    return true
end)

lib.callback.register('lvrp-gas:fillUpJerryCan', function(source, gasStation, slotId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not gasStation then
        return false, "need a gas station"
    end
    if not slotId then
        return false, "need a slot"
    end
    local slotData = exports.ox_inventory:GetSlot(source, slotId)
    if not slotData or slotData.name ~= "WEAPON_PETROLCAN" then
        return false, "passed item is not a jerry can"
    end
    if not slotData.metadata or not slotData.metadata.durability then
        return false, "Invalid jerry can"
    end

    local jerryCanLitersLeft = (25.0 * (slotData.metadata.durability / 100))
    local jerryCanLitersToFull = 25.0 - jerryCanLitersLeft
    local playersBank = xPlayer.getAccount('bank').money
    if gasStationData[gasStation].litresAvailable >= jerryCanLitersToFull then
        local price = jerryCanLitersToFull * gasStationData[gasStation].gasPrice
        if price > playersBank then
            return false, "You do not have $"..price.." to refil this jerry can."
        end
        xPlayer.removeAccountMoney('bank', price)
        exports.ox_inventory:SetDurability(source, slotId, 100.0)
        gasStationData[gasStation].bankAccount += price
        gasStationData[gasStation].litresAvailable -= jerryCanLitersToFull
        return true, "You spent $" .. price .. " at " .. gasStation
    else
        local gasAvailable = jerryCanLitersToFull - gasStationData[gasStation].litresAvailable
        local price = gasAvailable * gasStationData[gasStation].gasPrice
        if price > playersBank then
            return false, "You do not have $"..price.." to refil this jerry can."
        else
            jerryCanLitersLeft += gasAvailable
            local newPercent = (jerryCanLitersLeft / 25.0) * 100
            xPlayer.removeAccountMoney('bank', price)
            exports.ox_inventory:SetDurability(source, slotId, newPercent)
            gasStationData[gasStation].bankAccount += price
            gasStationData[gasStation].litresAvailable -= gasAvailable
            return true, "You spent $" .. price .. " at " .. gasStation
        end
    end
end)


--this saves vehicles fuel to the database so all gas is tracked even if a vehicle is stored or not
local cachedVehicleFuel = {}

CreateThread(function()
    Wait(1000)
    while true do
        for index, vehicle in ipairs(GetGamePool("CVehicle")) do
            local vin = Entity(vehicle).state.vin
            local vehiclesFuelLevel = Entity(vehicle).state.fuelLevel
            if DoesEntityExist(vehicle) and vin and vehiclesFuelLevel then
                print(vin, vehiclesFuelLevel)
                local save = false
                if cachedVehicleFuel[vin] and cachedVehicleFuel[vin] ~= vehiclesFuelLevel then
                    save = true
                else
                    save = true
                end

                if save then
                    cachedVehicleFuel[vin] = vehiclesFuelLevel
                    local dbProps = MySQL.prepare.await('SELECT `vehicle` FROM `owned_vehicles` WHERE `vin` = ?', {vin})
                    if dbProps then
                        dbProps = json.decode(dbProps)
                        dbProps.fuelLevel = vehiclesFuelLevel
                        local r1 = MySQL.update.await('UPDATE `owned_vehicles` SET `vehicle` = ? WHERE `vin` = ?', {json.encode(dbProps), vin})
                        print('saved vin '..vin..' fuel level to the DB')
                    end
                end
            end
        end
        Wait(600000)
    end
end)

function doesPlayerManageGasStation(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if not xPlayer then return true end
    local playerPed = GetPlayerPed(xPlayer.source)
    local playerPos = GetEntityCoords(playerPed)

    for gasStation, stationData in pairs(gasStationData) do
        local cc = Config.gasStations[gasStation].menu or Config.gasStations[gasStation].blip
        local distance = #(cc - playerPos)
        if distance < 50.0 then
            if stationData.owned and stationData.owner == identifier then
                return true
            end
            if stationData.keys[identifier] then
                return true
            end
        end
    end
    return false
end