Config = {}

Config.upgrades = {
    capacity = {
        [1] = 5000,
        [2] = 7500,
        [3] = 10000,
        [4] = 12500,
        [5] = 15000,
    },
    trucks = {
        [1] = {
            truck = "vwe_speedo2",
            prop = "prop_gascyl_01a",
        },
        [2] = {
            truck = "nsandstorm3",
            trailer = "fueltrailer",
        },
        [3] = {
            truck = "hauler",
            trailer = "tanker"
        },
        [4] = {
            truck = "phantom",
            trailer = "tanker"
        }
    }
}

Config.gasRestocks = {
    [1] = {
        price = 2000,
        litres = 1250,
    },
    [2] = {
        price = 4000,
        litres = 2500,
    },
    [3] = {
        price = 8000,
        litres = 5000,
    },
    [4] = {
        price = 8000,
        litres = 5000,
    },
}

--set areas where you want players to go to for gas resupply missions
Config.resupplyAreas = {
    vector4(-1615.0706, -815.7205, 9.8028, 49.4573),
    vector4(-1166.7346, -1767.2480, 3.6309, 305.2957),
    vector4(-742.8144, -1501.3145, 4.7358, 293.4038),
    vector4(-1139.5275, -1977.6848, 12.9047, 269.9163),
    vector4(-438.7111, -2268.8716, 7.3485, 269.1793),
    vector4(-544.6279, -2223.7705, 6.1393, 50.4228),
    vector4(-49.2935, -2224.3040, 7.5511, 0.8824),
    vector4(492.3835, -1970.0945, 24.6387, 124.8191),
    vector4(163.9884, -2194.0037, 5.7727, 269.7486),
    vector4(155.9849, -2402.1396, 5.7382, 180.6938),
    vector4(-280.3731, -2408.5947, 5.7380, 325.2780),
    vector4(-226.8245, -2678.8877, 5.7448, 267.9272),
    vector4(-501.2107, -2760.4565, 5.7462, 312.9763),
    vector4(904.6300, -3131.2234, 5.6426, 180.2110),
    vector4(855.3340, -2306.8938, 30.0858, 175.5926),
    vector4(1091.6698, -2289.9204, 29.8835, 265.5650),
    vector4(1713.4834, -1662.1383, 112.2348, 11.5616),
    vector4(2732.8618, 1708.4988, 24.3256, 89.6569),
    vector4(592.2645, 2793.8826, 41.8500, 6.9104),
    vector4(175.5038, 2742.3379, 43.1689, 280.3382),
    vector4(450.6539, 3558.6406, 32.9789, 349.4048),
    vector4(1349.2522, 3604.2834, 34.6491, 200.6827),
    vector4(2911.7073, 4355.1436, 50.0513, 22.6881),
    vector4(87.5009, 6622.4263, 31.2218, 136.3125),
    vector4(-337.6278, 6069.2896, 31.0430, 224.5584),
    vector4(353.5959, 3416.6458, 36.1427, 111.6068),

}

--define all the gas stations here
----heli = true/false to fuel helicopters
----blip = coords to render a blip at
----menu = where should the menu be located for managers to manage the station
----truckSpawn = vector4 of where the truck will be spawned for gas run missions
----stationPrice = how much does it cost
----doors = an array of door names to provide managers access to !!NEEDS OX_DOORLOCK!!
----buyCoords = a vec3 if the menu is at a different spot than where it should be bought, I did purchase locations typically outside, and menu inside if the station had an int
Config.gasStations = {

    ['349 Heli Fuel'] = {
        heli = true,
        blip = vec3(-705.3217, -1464.9343, 6.6370),
    },

    ['LSIA Airport'] = {
        heli = true,
        blip = vec3(-1160.5909, -2855.1465, 15.5589)
    },

    ['Sandy Airport'] = {
        heli = true,
        blip = vec3(1762.0447, 3237.4866, 43.6849)
    },

    ["644 Gas Station"] = {
        plate = "GAS644",
        blip = vec3(-1437.8364, -276.7154, 46.2077),
        menu = vec3(-1415.5541, -265.5753, 46.3790), 
        truckSpawn = vector4(-1421.3732, -287.6382, 46.3415, 130.6537), 
        stationPrice = 1250000,
        doors = {
            "644_door_1",
            "644_door_2",
        },
        buyCoords = vec3(-1430.5601, -265.5504, 46.2646)
    },
    ["602 Gas Station"] = {
        plate = "GAS602",
        blip = vec3(-2097.2795, -318.0695, 13.1680),
        menu = vec3(-2062.5640, -317.9945, 13.3161),
        truckSpawn = vector4(-2106.6565, -293.6715, 13.1100, 83.3920),
        stationPrice = 1000000,
        buyCoords = vec3(-2072.2339, -314.4176, 13.3168),
        doors = {
            "602_door_1",
            "602_door_2"
        }
    },
    ["366 Gas Station"] = {
        plate = "GAS366",
        blip = vec3(-723.2928, -935.7020, 19.2033),
        menu = vec3(-705.6353, -905.7450, 19.2174),
        truckSpawn = vector4(-729.0206, -912.2487, 19.0858, 179.8481),
        stationPrice = 2500000,
        doors = {
            "366_door_1",
            "366_door_2",
        },
        buyCoords = vec3(-702.8586, -916.7731, 19.2141)
    },
    ["375 Gas Station"] = {
        plate = "GAS375",
        blip = vec3(-526.1467, -1210.0149, 18.1848),
        menu = vec3(-527.9595, -1233.0487, 18.4536),
        truckSpawn = vector4(-530.7042, -1195.5602, 18.4444, 68.9111),
        stationPrice = 1500000,
        buyCoords = vec3(-530.3492, -1221.4813, 18.4550),
        doors = {
            "375_door_1",
            "375_door_2"
        }
    },
    ["385 gas Station"] = {
        plate = "GAS385",
        blip = vec3(-319.6126, -1471.5084, 30.5485),
        menu = vec3(-342.5167, -1475.0344, 30.7488),
        truckSpawn = vector4(-338.0426, -1464.3325, 30.6323, 270.5847),
        stationPrice = 1000000
    },
    ["120 Gas Station"] = {
        plate = "GAS120",
        blip = vec3(-70.9693, -1760.8707, 29.5279),
        menu = vec3(-41.4522, -1752.2260, 29.4228),
        truckSpawn = vector4(-60.7809, -1742.4098, 29.3992, 49.3390),
        stationPrice = 1500000,
        buyCoords = vec3(-50.1914, -1759.9022, 29.4400),
        doors = {
            "120_door_1",
            "120_door_2",
        }
    },
    ["135 Gas Station"] = {
        plate = "GAS135",
        blip = vec3(175.9246, -1562.6123, 29.2667),
        menu = vec3(166.8907, -1553.2898, 29.2619),
        truckSpawn = vector4(199.2029, -1558.2544, 29.3319, 218.0859),
        stationPrice = 1000000
    },
    ["148 Gas Station"] = {
        plate = "GAS148",
        blip = vec3(265.8234, -1261.0924, 29.2495),
        menu = vec3(298.6850, -1256.5732, 29.4124),
        truckSpawn = vector4(293.3872, -1247.4769, 29.3529, 89.8377),
        stationPrice = 1500000,
        buyCoords = vec3(288.9018, -1254.0535, 29.4409),
        doors = {
            "148_door_1",
            "148_door_2"
        }
    },
    ["230 Gas Station"] = {
        plate = "GAS230",
        blip = vec3(818.3043, -1028.4241, 26.4016),
        menu = vec3(818.1091, -1040.8396, 26.7508),
        truckSpawn = vector4(807.9617, -1045.5197, 26.7381, 89.9787),
        stationPrice = 1000000
    },
    ["411 Gas Station"] = {
        plate = "GAS411",
        blip = vec3(1180.6923, -329.9648, 69.3156),
        menu = vec3(1163.7144, -314.9099, 69.2070),
        truckSpawn = vector4(1173.4442, -316.1239, 69.2471, 281.5467),
        stationPrice = 1500000,
        buyCoords = vec3(1163.6270, -326.4902, 69.2392),
        doors = {
            "411_door_1",
            "411_door_2"
        }
    },
    ["596 Gas Station"] = {
        plate = "GAS596",
        blip = vec3(620.9894, 268.7592, 103.0894),
        menu = vec3(642.3527, 260.2997, 103.2955),
        truckSpawn = vector4(632.8598, 253.4304, 103.1694, 59.4748),
        stationPrice = 1500000
    },
    ["403 Gas Station"] = {
        plate = "GAS403",
        blip = vec3(2581.1863, 361.7944, 108.4686),
        menu = vec3(2559.1511, 373.7708, 108.6211),
        truckSpawn = vector4(2548.3450, 342.5341, 108.5325, 266.9852),
        stationPrice = 500000,
        buyCoords = vec3(2559.8376, 381.7421, 108.6212),
        doors = {
            "403_door_1"
        }
    },
    ["960 Gas Station"] = {
        plate = "GAS960",
        blip = vec3(2535.4849, 2617.6711, 37.9520),
        menu = vec3(2533.2600, 2639.4756, 37.9454),
        truckSpawn = vector4(2550.8118, 2635.8518, 38.0455, 269.0152),
        stationPrice = 500000
    },
    ["957 Gas Station"] = {
        plate = "GAS967",
        blip = vec3(2679.2195, 3264.7349, 55.2434),
        menu = vec3(2676.0317, 3281.4856, 52.1290),
        truckSpawn = vector4(2663.0071, 3260.4331, 55.3085, 241.8477),
        stationPrice = 750000,
        buyCoords = vec3(2673.8643, 3267.0566, 55.2407),
        doors = {
            "957_door_1"
        }
    },
    ["2013 Gas Station"] = {
        plate = "GAS2013",
        blip = vec3(1687.1382, 4929.7349, 42.0781),
        menu = vec3(1704.2345, 4917.9976, 42.0654),
        truckSpawn = vector4(1695.9009, 4916.8755, 42.1459, 55.8385),
        stationPrice = 750000,
        buyCoords = vec3(1702.9530, 4935.8926, 42.0781),
        doors = {
            "2013_door_1",
            "2013_door_2"
        }
    },
    ["3030 Gas Station"] = {
        plate = "GAS3030",
        blip = vec3(1701.9218, 6417.1919, 32.7588),
        menu = vec3(1729.8676, 6417.3525, 31.9251),
        truckSpawn = vector4(1693.3359, 6425.7939, 32.6894, 154.7346),
        stationPrice = 750000
    },
    ["3025 Gas Station"] = {
        plate = "GAS3025",
        blip = vec3(179.8962, 6603.0225, 31.8682),
        menu = vec3(169.6479, 6643.6494, 31.6985),
        truckSpawn = vector4(179.0001, 6627.8760, 31.7316, 225.0972),
        stationPrice = 750000
    },
    ["1001 Gas Station"] = {
        plate = "GAS1001",
        blip = vec3(-2555.1633, 2334.4075, 33.0781),
        menu = vec3(-2544.0715, 2315.9805, 33.2161),
        truckSpawn = vector4(-2532.2715, 2344.5046, 33.1273, 211.9965),
        stationPrice = 500000
    },
    ["916 Gas Station"] = {
        plate = "GAS916",
        blip = vec3(49.7639, 2779.4045, 58.0290),
        menu = vec3(46.7878, 2789.6177, 58.0950),
        truckSpawn = vector4(64.3003, 2783.9512, 57.9495, 141.4865),
        stationPrice = 250000
    },
    ["920 Gas Station"] = {
        plate = "GAS920",
        blip = vec3(264.1877, 2606.4998, 44.9814),
        menu = vec3(265.8885, 2598.2141, 44.8452),
        truckSpawn = vector4(259.8440, 2579.1843, 45.1825, 100.2330),
        stationPrice = 500000
    },
    ["937 Gas Station"] = {
        plate = "GAS937",
        blip = vec3(1039.1979, 2671.2981, 39.5510),
        menu = vec3(1039.3492, 2664.2397, 39.5509),
        truckSpawn = vector4(1029.5316, 2658.8069, 39.6180, 358.0478),
        stationPrice = 500000
    },
    ["1036 Gas Station"] = {
        plate = "GAS1036",
        blip = vec3(2005.1320, 3774.1953, 32.4030),
        menu = vec3(2001.3828, 3779.8809, 32.1807),
        truckSpawn = vector4(1984.7328, 3781.2202, 32.2474, 208.4522),
        stationPrice = 1000000
    },
    ["1020 Gas Station"] = {
        plate = "GAS1020",
        blip = vec3(1785.1770, 3330.4976, 41.3728),
        menu = vec3(1769.7272, 3323.6143, 41.4385),
        truckSpawn = vector4(1767.6705, 3340.7468, 41.2694, 301.2552),
        stationPrice = 750000,
    },
    ["817 Gas Station"] = {
        plate = "GAS817",
        blip = vec3(-1800.0450, 802.7871, 138.6511),
        menu = vec3(-1825.1191, 800.2280, 138.1105),
        truckSpawn = vector4(-1815.1746, 797.3829, 138.2331, 222.3757),
        stationPrice = 500000,
        buyCoords = vec3(-1819.0988, 790.5323, 138.1311),
        doors = {
            "817_door_1",
            "817_door_2"
        }
    },
    ["941 Gas Station"] = {
        plate = "GAS941",
        blip = vec3(1207.3013, 2660.0005, 37.8998),
        menu = vec3(1200.5891, 2655.7554, 37.8519),
        truckSpawn = vector4(1206.3197, 2642.2605, 37.9006, 315.8625),
        stationPrice = 1000000
    },
    ["177 Gas Station"] = {
        plate = "GAS177",
        blip = vec3(1208.0813, -1402.6766, 35.2246),
        menu = vec3(1211.1946, -1388.9231, 34.377),
        truckSpawn = vector4(1220.5653, -1389.2772, 35.1789, 187.0751),
        stationPrice = 1000000
    }
}