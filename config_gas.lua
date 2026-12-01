GasConfig = {}

--this is to set a random gas value in ped cars, this value is set when a player enters a car for the first time without the fuelLevel state bag
GasConfig.pedCarGasRngMin = 15 --min rng value to give ped cars
GasConfig.pedCarGasRngMax = 90  --max rng value to give ped cars

--for each vehicle class set the amount of fuel the vehicle should be able to hold (bigger number = more) and how fast it should consume the fuel (bigger number = uses gas faster)
GasConfig.vehicleClasses = {
    [0] = {label = "Compacts", maxLiters = 45.0, consumptionRate = 22.5},
    [1] = {label = "Sedans", maxLiters = 64.0, consumptionRate = 16.0},
    [2] = {label = "SUVs", maxLiters = 100.0, consumptionRate = 12.0},
    [3] = {label = "Coups", maxLiters = 58.0, consumptionRate = 18.0},
    [4] = {label = "Muscle", maxLiters = 70.0, consumptionRate = 17.0},
    [5] = {label = "Sports Classics", maxLiters = 58.0, consumptionRate = 19.0},
    [6] = {label = "Sports", maxLiters = 75.0, consumptionRate = 17.0},
    [7] = {label = "Super", maxLiters = 73.0, consumptionRate = 20.0},
    [8] = {label = "Motorcycles", maxLiters = 15.0, consumptionRate = 12.0},
    [9] = {label = "Off-Road", maxLiters = 110.0, consumptionRate = 13.0},
    [10] = {label = "Industrial", maxLiters = 140.0, consumptionRate = 10.0},
    [11] = {label = "Utility", maxLiters = 140.0, consumptionRate = 10.0},
    [12] = {label = "Vans", maxLiters = 68.0, consumptionRate = 15.0},
    [13] = {label = "Cycles", maxLiters = 0.0, consumptionRate = 0.0, gasExempt = true},
    [14] = {label = "Boats", maxLiters = 220.0, consumptionRate = 6.0},
    [15] = {label = "Helicopters", maxLiters = 140.0, consumptionRate = 64.0},
    [16] = {label = "Planes", maxLiters = 140.0, consumptionRate = 32.0},
    [17] = {label = "Service", maxLiters = 68.0, consumptionRate = 18.0},
    [18] = {label = "Emergency", maxLiters = 68.0, consumptionRate = 6.0},
    [19] = {label = "Military", maxLiters = 68.0, consumptionRate = 18.0},
    [20] = {label = "Commercial", maxLiters = 240.0, consumptionRate = 10.0},
    [21] = {label = "Trains", maxLiters = 68.0, consumptionRate = 18.0},
    [22] = {label = "Open Wheel", maxLiters = 68.0, consumptionRate = 18.0},
}

--define electric vehicles by model name
GasConfig.electricVehicles = {
    [GetHashKey("raiden")] = true,
    [GetHashKey("cyclone")] = true,
    [GetHashKey("voltic")] = true,
    [GetHashKey("mache")] = true,
    [GetHashKey("xplaid24")] = true,
    [GetHashKey("teslaroad")] = true,
    [GetHashKey("taycanani")] = true,
    [GetHashKey("gstetrk1")] = true,
    [GetHashKey("eva")] = true,
    [GetHashKey("iak_wheelchair")] = true,
    [GetHashKey("omnisegt")] = true,
    [GetHashKey("buffalo5")] = true,
    [GetHashKey("pipistrello")] = true,
    [GetHashKey("powersurge")] = true,
    [GetHashKey("caddy2")] = true,
    [GetHashKey("caddy3")] = true,
    [GetHashKey("surge")] = true,
    [GetHashKey("envisage")] = true,
    [GetHashKey("coureur")] = true,
    [GetHashKey("neon")] = true,
    [GetHashKey("iwagen")] = true,
    [GetHashKey("onx_sunsetter")] = true,
    [GetHashKey("taxi5")] = true
}

GasConfig.pumpModels = {
	`prop_gas_pump_old2`,
	`prop_gas_pump_1a`,
	`prop_vintage_pump`,
	`prop_gas_pump_old3`,
	`prop_gas_pump_1c`,
	`prop_gas_pump_1b`,
	`prop_gas_pump_1d`,
}
