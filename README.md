# lvrp-gas
## Description 
This was a script created for LVRP to manage gas for both player owned vehicles, and temporary ped vehicles.
## Features
- Players can purchase all gas stations:
  - Owners can give keys to other players to assist with management of the station. If the gas station has an interior players are given keys to the locked doors for access.
  - Managers & owners can adjust the price of gas at their station (fuel cost is shown on the map and at pumps).
  - Managers and owners can purchase fuel capacity, truck, and relationship upgrades for discounts and convenience.
- Blips are shown on the map of owned, empty, and for sale gas stations with updated prices.
- Players can bring empty jerry cans to gas stations to be filled with gas.
  - Jerry cans can be used to fuel vehicles on the go with a max capacity of 25 liters.
- Vehicles will have different tank capacities varying by class.
  - For example a truck will hold ~140 liters of fuel while a sedan might only hold ~64.
  - Vehicles will also have different fuel consumption rates varying by class.
  - A truck might hold more fuel, but will burn through it faster compared to a sedan that will hold less fuel, but be more fuel efficient.
- Electric cars don't need gas to run.
- Vehicles fuel level is now saved regardless if the owned vehicle is stored in a garage or not.
- Ped vehicles will have a rng amount of gas set in them the first time a player enters the vehicle.
## Dependencies
- ox_lib
- ox_doorlock (if you want owners/managers to access locked doors within the store they manage)
- esx (can port to your own framework if you'd like)
## Additional Information
Its not likely the resource will work without making a few adjustments to fit your servers needs. 
1. The script was built around ESX, which is not as common anymore. If you use ESX then you've been doing this for a while, if you don't then you'll need to port over the framework player management to your own system.
2. This was designed so when a player vehicle is created from the garage resource its assigned a `vin` and `fuelLevel` state bag. The vin could be replaced with a plate, or some other identifier to your needs, however the fuelLevel is somewhat necessary or every player owned vehicle will be given a random amount of gas every time their vehicle is created.
3. A rate limiting system was built into my ESX build to prevent mass network events. In server.lua this is referenced with `ESX.CanTriggerEvent`. You can remove this entirely (not recommended unless you really trust your players), or replace with a different rate limiting system.
4. The script assumes player money is stored in an `accounts` field within the `users` database table. This is the way ESX did it which _works_, however if your system manages player funds differently you'll need to adjust this for offline money management.
5. The script assumes owned vehicles are stored in a database table called `owned_vehicles` and the vehicle properties are stored within `vehicle` (no idea why ESX did it this way, weird naming), obviously at this point if this is not the case for you adjust to your system.
## Preview
<img width="384" height="210" alt="image" src="https://github.com/user-attachments/assets/ee64214a-419a-4609-9a3c-ea5ff8f8e9cb" />
<img width="384" height="210" alt="image" src="https://github.com/user-attachments/assets/2a0b7ae7-e7a6-4feb-a43a-e0e9b439568d" />
<img width="384" height="210" alt="image" src="https://github.com/user-attachments/assets/14026a9c-7a88-4786-9685-c954f104761e" />
<img width="384" height="210" alt="image" src="https://github.com/user-attachments/assets/7043f4c9-eb49-44a4-a540-37b8bfe14919" />
