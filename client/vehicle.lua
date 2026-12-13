--[[
    Vehicle lockpicking: find the closest locked car, kneel at the door,
    play the minigame and let the server unlock it.
]]

if not Config.Vehicle.Enabled then return end
local V = Config.Vehicle
local waiting

RegisterNetEvent('kd_lockpick:go', function(ok)
    local p = waiting
    waiting = nil
    if p then p:resolve(ok == true) end
end)

local function closestLocked()
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local best, bestDist
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        local dist = #(GetEntityCoords(veh) - pos)
        if dist < 6.0 and (not bestDist or dist < bestDist) then
            local door = GetWorldPositionOfEntityBone(veh, GetEntityBoneIndexByName(veh, 'door_dside_f'))
            if #(door - pos) <= V.MaxDistance and GetVehicleDoorLockStatus(veh) >= 2 then
                best, bestDist = veh, dist
            end
        end
    end
    return best
end

local function attempt()
    if KD.Busy() then return KD.Notify(L('busy'), 'error') end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then return end
    local veh = closestLocked()
    if not veh then return KD.Notify(L('no_vehicle'), 'error') end
    if V.Blacklist[GetVehicleClass(veh)] then return KD.Notify(L('blacklist'), 'error') end
    if not NetworkGetEntityIsNetworked(veh) then return KD.Notify(L('blacklist'), 'error') end

    -- Ask the server first (item, distance, cooldown). It answers with kd_lockpick:go.
    local netId = NetworkGetNetworkIdFromEntity(veh)
    local p = promise.new()
    waiting = p
    TriggerServerEvent('kd_lockpick:begin', netId)
    SetTimeout(3000, function() if waiting == p then waiting = nil p:resolve(false) end end)
    local allowed = Citizen.Await(p)
    waiting = nil
    if not allowed then return end

    -- Face the door and work the lock
    local door = GetWorldPositionOfEntityBone(veh, GetEntityBoneIndexByName(veh, 'door_dside_f'))
    local dx, dy = door.x - GetEntityCoords(ped).x, door.y - GetEntityCoords(ped).y
    SetEntityHeading(ped, math.deg(math.atan(-dx, dy)) % 360)
    RequestAnimDict(V.Anim.dict)
    local limit = GetGameTimer() + 2000
    while not HasAnimDictLoaded(V.Anim.dict) and GetGameTimer() < limit do Wait(0) end
    TaskPlayAnim(ped, V.Anim.dict, V.Anim.name, 3.0, 3.0, -1, 17, 0.0, false, false, false)

    local ok = KD.Start(V.Difficulty)
    StopAnimTask(ped, V.Anim.dict, V.Anim.name, 1.5)
    RemoveAnimDict(V.Anim.dict)
    TriggerServerEvent('kd_lockpick:finish', netId, ok)
end

exports('useLockpick', function() attempt() end)   -- ox_inventory client export
if V.Command then RegisterCommand(V.Command, attempt, false) end

-- The server asks the client that failed to sound the alarm (it may own the car)
RegisterNetEvent('kd_lockpick:alarm', function(netId)
    local veh = NetworkGetEntityFromNetworkId(netId)
    if veh == 0 then return end
    NetworkRequestControlOfEntity(veh)
    SetVehicleAlarm(veh, true)
    SetVehicleAlarmTimeLeft(veh, 30000)
    StartVehicleAlarm(veh)
end)
