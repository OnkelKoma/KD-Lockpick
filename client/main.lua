--[[
    KD-Lockpick · Koma Development
    The minigame. Any script can use it:

        local ok = exports.kd_lockpick:Start('medium')
        local ok = exports.kd_lockpick:Start({ pins = 4, zone = 30, speed = 220, misses = 1 })

    Start blocks the calling thread until the player wins, fails or cancels.
]]

KD = {}

local active

function KD.Notify(msg, kind)
    local ox = Config.Notify == 'ox' or (Config.Notify == 'auto' and GetResourceState('ox_lib') == 'started')
    if ox then return TriggerEvent('ox_lib:notify', { description = msg, type = kind or 'inform' }) end
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

RegisterNetEvent('kd_lockpick:notify', function(key, kind) KD.Notify(L(key), kind) end)

function KD.Busy() return active ~= nil end

local function start(opts)
    if active then return false end
    if type(opts) ~= 'table' then opts = Config.Difficulty[opts or 'medium'] or Config.Difficulty.medium end
    local d = Config.Difficulty.medium
    local game = {
        pins   = math.max(1, math.min(8, tonumber(opts.pins) or d.pins)),
        zone   = math.max(8, math.min(120, tonumber(opts.zone) or d.zone)),
        speed  = math.max(40, math.min(600, tonumber(opts.speed) or d.speed)),
        misses = math.max(0, math.min(5, tonumber(opts.misses) or d.misses)),
    }
    active = promise.new()
    SetNuiFocus(true, false)
    SendNUIMessage({ action = 'start', game = game, locale = Config.Locale })
    local ok = Citizen.Await(active)
    active = nil
    return ok == true
end

KD.Start = start
exports('Start', start)

RegisterNUICallback('done', function(data, cb)
    SetNuiFocus(false, false)
    if active then active:resolve(data and data.success == true) end
    cb(1)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    SetNuiFocus(false, false)
end)
