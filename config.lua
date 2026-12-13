--[[
    KD-Lockpick · Koma Development
    https://komadev.dk · discord.gg/komadev
]]

Config = {}

Config.Locale = 'da'      -- 'da' or 'en'
Config.Notify = 'auto'    -- 'auto' | 'ox' | 'native'

-- Minigame presets. pins = how many pins to set, zone = size of the sweet spot in degrees,
-- speed = degrees per second, misses = mistakes allowed before the pick breaks.
Config.Difficulty = {
    easy   = { pins = 3, zone = 46, speed = 150, misses = 2 },
    medium = { pins = 4, zone = 34, speed = 200, misses = 1 },
    hard   = { pins = 5, zone = 24, speed = 260, misses = 0 },
}

-- Vehicle lockpicking
Config.Vehicle = {
    Enabled      = true,
    Item         = 'lockpick',  -- checked with ox_inventory if it's running
    Command      = 'lockpick',  -- set to false to only use the item
    Difficulty   = 'medium',
    MaxDistance  = 2.5,         -- metres to the driver door
    BreakChance  = 0.35,        -- chance the pick breaks when you fail (removes 1 item)
    AlarmChance  = 0.6,         -- chance the alarm goes off when you fail
    Cooldown     = 6,           -- seconds between attempts
    Blacklist    = { [18] = true, [15] = true, [16] = true }, -- vehicle classes: emergency, helicopters, planes
    Anim = { dict = 'veh@break_in@0h@p_m_one@', name = 'low_force_entry_ds' },
}

-- Called on the server when an alarm goes off. Hook your dispatch script in here.
-- coords is a vector3, plate is the vehicle plate.
Config.OnAlarm = function(src, coords, plate)
    -- exports['ps-dispatch']:CarJacking(...)
end
