--[[
    KD-Lockpick · Koma Development
    Vehicle lockpicking is decided here: item, distance, cooldown and a
    minimum time between begin and finish, so a client can't skip the game.
]]

local V = Config.Vehicle
local sessions = {}   -- [src] = { netId, started }
local last = {}

local function notify(src, key, kind)
    TriggerClientEvent('kd_lockpick:notify', src, key, kind or 'error')
end

local function hasOx() return GetResourceState('ox_inventory') == 'started' end

local function hasItem(src)
    if not hasOx() then return true end
    return (exports.ox_inventory:Search(src, 'count', V.Item) or 0) > 0
end

local function vehicleNear(src, netId)
    local veh = NetworkGetEntityFromNetworkId(netId)
    if not veh or veh == 0 or GetEntityType(veh) ~= 2 then return nil end
    local ped = GetPlayerPed(src)
    if ped == 0 then return veh end
    if #(GetEntityCoords(ped) - GetEntityCoords(veh)) > V.MaxDistance + 3.5 then return nil end
    return veh
end

-- Shortest time a real player can finish the minigame in
local function minTime()
    local d = Config.Difficulty[V.Difficulty] or Config.Difficulty.medium
    return math.max(1, math.floor(d.pins * 0.5))
end

RegisterNetEvent('kd_lockpick:begin', function(netId)
    local src = source
    if not V.Enabled or type(netId) ~= 'number' then return end
    local now = os.time()
    if last[src] and now - last[src] < V.Cooldown then
        notify(src, 'cooldown')
        return TriggerClientEvent('kd_lockpick:go', src, false)
    end
    if not hasItem(src) then
        notify(src, 'no_item')
        return TriggerClientEvent('kd_lockpick:go', src, false)
    end
    local veh = vehicleNear(src, netId)
    if not veh or GetVehicleDoorLockStatus(veh) < 2 then
        notify(src, 'no_vehicle')
        return TriggerClientEvent('kd_lockpick:go', src, false)
    end
    last[src] = now
    sessions[src] = { netId = netId, started = now }
    TriggerClientEvent('kd_lockpick:go', src, true)
end)

RegisterNetEvent('kd_lockpick:finish', function(netId, success)
    local src = source
    local s = sessions[src]
    sessions[src] = nil
    if not s or s.netId ~= netId then return end
    local veh = vehicleNear(src, netId)
    if not veh then return end

    if success == true and os.time() - s.started >= minTime() then
        SetVehicleDoorsLocked(veh, 1)
        notify(src, 'success', 'success')
        return
    end

    notify(src, 'failed')
    if hasOx() and math.random() < V.BreakChance then
        exports.ox_inventory:RemoveItem(src, V.Item, 1)
        notify(src, 'broke')
    end
    if math.random() < V.AlarmChance then
        TriggerClientEvent('kd_lockpick:alarm', src, netId)
        local ok, err = pcall(Config.OnAlarm, src, GetEntityCoords(veh), GetVehicleNumberPlateText(veh))
        if not ok then print(('^1[kd_lockpick] Config.OnAlarm error: %s^0'):format(err)) end
    end
end)

AddEventHandler('playerDropped', function()
    sessions[source] = nil
    last[source] = nil
end)
