local sf2 = require("sf2")

require("character")

local hurt_trigger_setting = sf2.settings.choice {
    id = "hurt_trigger",
    label = sf2.text.get("setting.hurt_trigger.label"),
    description = sf2.text.get("setting.hurt_trigger.description"),
    group = sf2.text.get("group.cj"),
    choices = {
        { id = "crit_or_head", label = sf2.text.get("setting.hurt_trigger.crit_or_head") },
        { id = "all_hits", label = sf2.text.get("setting.hurt_trigger.all_hits") },
        { id = "none", label = sf2.text.get("setting.hurt_trigger.none") },
    },
    default = "all_hits",
}

local volume_setting = sf2.settings.slider {
    id = "voice_volume",
    label = sf2.text.get("setting.voice_volume.label"),
    min = 0,
    max = 100,
    default = 90,
}

local function voice_volume(scale)
    local percent = sf2.settings.get(volume_setting)
    if type(percent) ~= "number" then percent = 90 end
    return (percent / 100) * scale
end

local fight_start_sfx = sf2.assets.audio("audio/fight_start")
local hurt_sfx = {}
for i = 1, 9 do
    hurt_sfx[i] = sf2.assets.audio(string.format("audio/hurt_%02d", i))
end

local active_start = nil
local active_hurt = nil
local last_hurt_idx = 0

local function stop_audio(handle)
    if not handle then return end
    if pcall then
        pcall(sf2.audio.stop, handle)
    end
end

local play_logged = 0

local function play_random_hurt()
    local count = #hurt_sfx
    if count == 0 then return end
    local idx = math.random(count)
    if count > 1 and idx == last_hurt_idx then
        idx = (idx % count) + 1
    end
    last_hurt_idx = idx
    local handle, err = sf2.audio.try_play(hurt_sfx[idx], {
        volume = voice_volume(0.9),
        clock = "real",
    })
    active_hurt = handle
    if play_logged < 6 then
        play_logged = play_logged + 1
        sf2.log.info("try_play idx=" .. tostring(idx) ..
            " ok=" .. tostring(handle ~= nil) ..
            " playing=" .. tostring(handle ~= nil and sf2.audio.is_playing(handle)) ..
            " err=" .. tostring(err))
    end
end

local shape_logged = false
local hurt_logged = false

local function choice_id(value)
    if type(value) == "table" and value.id ~= nil then return value.id end
    return value
end

local debug_left = 4

local function handle_hurt(event)
    if type(event) ~= "table" then return end
    if not (event.target == "self" or event.target == "player") or event.blocked then return end
    local mode = choice_id(sf2.settings.get(hurt_trigger_setting))
    if mode == "none" then return end
    local wanted = mode == "all_hits" or event.critical or event.head
    if debug_left > 0 then
        debug_left = debug_left - 1
        sf2.log.info("hit: mode=" .. tostring(mode) ..
            " crit=" .. tostring(event.critical) ..
            " head=" .. tostring(event.head) ..
            " vol=" .. tostring(voice_volume(0.9)) ..
            " play=" .. tostring(wanted))
    end
    if wanted then
        if not hurt_logged then
            hurt_logged = true
            sf2.log.info("hurt sound: target=" .. tostring(event.target) ..
                " critical=" .. tostring(event.critical))
        end
        play_random_hurt()
    end
end

sf2.fx.on_hit(function(event)
    if type(event) ~= "table" then return end
    if not shape_logged then
        shape_logged = true
        local names = {}
        for key in pairs(event) do names[#names + 1] = tostring(key) end
        table.sort(names)
        sf2.log.info("on_hit payload: " .. table.concat(names, ",") ..
            " target=" .. tostring(event.target))
    end
    handle_hurt(event)
end)

local voice_behavior = {
    on_fight_begin = function()
            stop_audio(active_start)
        active_start = sf2.audio.try_play(fight_start_sfx, {
            volume = voice_volume(0.85),
            clock = "real",
        })
    end,
    on_fight_end = function()
        stop_audio(active_start)
        active_start = nil
    end,
}

sf2.story.on("scene_enter", function(event)
    if event and event.scene ~= "fight" then
        stop_audio(active_start)
        stop_audio(active_hurt)
        active_start = nil
        active_hurt = nil
    end
end)

sf2.assets.replace {
    target = "core:ui/users/avatar_human",
    replacement = sf2.assets.sprite("sprites/cj_portrait"),
}

local cj_character = sf2.mod.id .. ":warriors/authored_character"
local cj_name = sf2.text.get(sf2.mod.id .. ":localization/fighter")
local avatar_applied = false

sf2.story.on("scene_enter", function(event)
    if not event or event.scene == "fight" then return end
    if sf2.profile.character() == cj_character then
        if avatar_applied then return end
        avatar_applied = true
        sf2.profile.set_avatar { avatar = "avatar_human", name = cj_name }
    elseif avatar_applied then
        avatar_applied = false
        sf2.profile.set_avatar { avatar = "avatar_hero" }
    end
end)

sf2.battles.register {
    id = "cj_voice_carrier",
    page = sf2.map.get("core:zones/zone_1"),
    type = "hidden",
    fights = {{
        opponents = {{ fighter = "core:warrior-templates/default", level = 1 }},
        rules = {{
            kind = "behavior",
            every_fight = true,
            target = "player",
            behavior = voice_behavior,
        }},
    }},
}

sf2.log.info("Carl Johnson " .. sf2.mod.version .. " loaded")
return {}
