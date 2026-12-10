local sf2 = require("sf2")

local victory_sfx = sf2.assets.audio("audio/victory")

local VOLUME_STEPS = { 0, 20, 40, 60, 80, 100 }
local VOLUME_BY_CHOICE = {}
local volume_choices = {}
for _, pct in ipairs(VOLUME_STEPS) do
    local id = "v" .. pct
    VOLUME_BY_CHOICE[id] = pct / 100
    volume_choices[#volume_choices + 1] = {
        id = id,
        label = sf2.text.get("setting.volume." .. id),
    }
end

local volume_setting = sf2.settings.choice {
    id = "volume",
    label = sf2.text.get("setting.volume.label"),
    description = sf2.text.get("setting.volume.description"),
    group = sf2.text.get("group.nya"),
    choices = volume_choices,
    default = "v80",
}

local function current_volume()
    local choice_id = sf2.settings.get(volume_setting)
    local vol = VOLUME_BY_CHOICE[choice_id]
    if vol == nil then
        return 0.8
    end
    return vol
end

local victory_voice = nil
local game_sounds_muted = false

local function stop_victory()
    if victory_voice and sf2.audio.is_playing(victory_voice) then
        sf2.audio.stop(victory_voice)
    end
    victory_voice = nil
    if game_sounds_muted then
        sf2.audio.set_game_volume { sounds = 1, music = 1 }
        game_sounds_muted = false
    end
end

local behavior = {
    on_fight_begin = function()
        stop_victory()
    end,
    on_fight_end = function(_, _, event)
        if event.player_result == "win" then
            stop_victory()
            local volume = current_volume()
            if volume > 0 then
                victory_voice = sf2.audio.try_play(victory_sfx, {
                    volume = volume,
                    loop = true,
                    clock = "real",
                })
                if victory_voice then
                    sf2.audio.set_game_volume { sounds = 0, music = 0 }
                    game_sounds_muted = true
                end
            end
        end
    end,
}

sf2.story.on("scene_enter", function(event)
    if event.scene ~= "fight" then
        stop_victory()
    end
end)

sf2.battles.register {
    id = "nya_head_hit_carrier",
    page = sf2.map.get("core:zones/zone_1"),
    type = "hidden",
    fights = {{
        opponents = {{ fighter = "core:warrior-templates/default", level = 1 }},
        rules = {{
            kind = "behavior",
            every_fight = true,
            target = "player",
            behavior = behavior,
        }},
    }},
}

sf2.log.info("Nya Head Hit " .. sf2.mod.version .. " loaded")
return {}
