local sf2 = require("sf2")

if not (sf2.input and sf2.input.rumble) then return end

local function slider(id, key, default)
    return sf2.settings.slider {
        id = id,
        label = sf2.text.get(key),
        group = "Hit rumble",
        min = 0, max = 100, step = 5, default = default,
    }
end

local function choice(id, default)
    return sf2.settings.choice {
        id = id,
        label = sf2.text.get("setting." .. id .. ".label"),
        group = "Hit rumble",
        choices = {
            { id = "none", label = sf2.text.get("setting.hits.none") },
            { id = "all", label = sf2.text.get("setting.hits.all") },
            { id = "critical_head", label = sf2.text.get("setting.hits.critical_head") },
        },
        default = default,
    }
end

local player_hits = choice("player_hits", "all")
local opponent_hits = choice("opponent_hits", "critical_head")

local head = slider("head", "setting.head.label", 100)
local critical = slider("critical", "setting.critical.label", 70)
local normal = slider("normal", "setting.normal.label", 30)

local finisher = sf2.settings.toggle {
    id = "finisher",
    label = sf2.text.get("setting.finisher.label"),
    group = "Hit rumble",
    default = true,
}
local finisher_strength = slider("finisher_strength", "setting.finisher_strength.label", 80)

local function strength(handle, fallback)
    local value = sf2.settings.get(handle)
    if type(value) ~= "number" then value = fallback end
    return math.clamp(value, 0, 100) / 100
end

local function rumble(handle, fallback, seconds)
    local value = strength(handle, fallback)
    if value <= 0 then return end
    sf2.input.rumble { strength = value, seconds = seconds }
end

local active, frame = false, 0

sf2.fx.on_hit(function(event)
    if event.ko then active = true end
    if event.blocked then return end
    local mode = sf2.settings.get(event.target == "player" and player_hits or opponent_hits)
    if type(mode) == "table" then mode = mode.id end
    if mode == "none" then return end
    if mode == "critical_head" and not (event.head or event.critical) then return end
    if event.head then
        rumble(head, 100, 0.5)
    elseif event.critical then
        rumble(critical, 70, 0.7)
    else
        rumble(normal, 30, 0.3)
    end
end)

sf2.fx.on_frame(function(view)
    if not active then return end
    if (view.outro or 0) > 0 or not view.round_active then
        active = false
        return
    end
    frame = frame + 1
    if frame % 10 ~= 0 then return end
    if not sf2.settings.get(finisher) then return end
    rumble(finisher_strength, 80, 2)
end, { rate = 10 })
