local sf2 = require("sf2")

if not (sf2.ui and sf2.world and sf2.world.select_dojo and sf2.story) then return {} end

local LOCATIONS = require("locations")

local DE128_DOJOS = {
    dojo = true, new_year_china_dojo = true, dojo_indian_event = true,
    dojo_indian_event_22 = true, dojo_india24 = true, dojo_india25 = true,
    haloween_dojo = true, haloween_dojo_2019 = true, dojo_hw21 = true,
    whisper_raid = true, dojo_american_event = true, dojo_american_event_22 = true,
    dojo_american_event_26 = true, dojo_new_year_22 = true, dojo_hw22 = true,
    dojo_8_march = true, ritual_battle_raid = true,
}

local function pretty(id)
    local out = ""
    for word in id:gmatch("[^_]+") do
        if out ~= "" then out = out .. " " end
        out = out .. word:sub(1, 1):upper() .. word:sub(2)
    end
    return out
end

-- Every location now ships its own preview under sprites/previews/
-- (extracted dedicated preview textures; DE128_DOJOS above only marks
-- the name label suffix).
local preview_cache = {}
local function preview_sprite(loc)
    local handle = preview_cache[loc]
    if handle then return handle end
    handle = sf2.assets.sprite("sprites/previews/" .. loc)
    preview_cache[loc] = handle
    return handle
end

local button = sf2.ui.dojo_button {
    id = "any_dojo",
    image = sf2.assets.sprite("sprites/any_dojo_button"),
    pressed_image = sf2.assets.sprite("sprites/any_dojo_button_pressed"),
}

local view = nil
local index = 1
local pending_enter = false

local function show(v)
    local loc = LOCATIONS[index]
    local suffix = DE128_DOJOS[loc] and " - de128 dojo" or ""
    sf2.ui.update(v, "preview", { sprite = preview_sprite(loc) })
    sf2.ui.update(v, "locname", { text = pretty(loc) .. suffix })
    sf2.ui.update(v, "counter", { text = index .. " / " .. #LOCATIONS .. " - core:locations/" .. loc })
end

local function step(v, delta)
    index = ((index - 1 + delta) % #LOCATIONS) + 1
    show(v)
end

local function apply_current(v)
    local loc = LOCATIONS[index]
    sf2.world.select_dojo("core:locations/" .. loc)
    sf2.ui.update(v, "status", { text = "Dojo set to core:locations/" .. loc
        .. " - applies on dojo/shop entry." })
    sf2.log.info("Any Dojo: selected core:locations/" .. loc)
    return loc
end

local function open_carousel()
    index = 1
    local selected = sf2.world.selected_dojo()
    local selected_id = selected and selected:match("^core:locations/(.+)$") or nil
    for i, loc in ipairs(LOCATIONS) do
        if loc == selected_id or loc == "dojo" then index = i end
        if loc == selected_id then break end
    end

    local style = { text_color = "#04333D", font_size = 17 }
    view = sf2.ui.open {
        mount = "modal",
        root = { kind = "column", width = 1040, height = 656, gap = 6,
            style = { background_color = "#07272F" },
            children = {
                { id = "title", kind = "text", width = 1000, height = 36,
                    text = "ANY DOJO - carousel",
                    style = { text_color = "#8FF5E6", font_size = 27, text_align = "center" } },
                { id = "preview", kind = "image", width = 640, height = 362,
                    sprite = preview_sprite(LOCATIONS[index]) },
                { id = "locname", kind = "text", width = 1000, height = 30,
                    text = pretty(LOCATIONS[index]),
                    style = { text_color = "#E6FFFB", font_size = 24, text_align = "center" } },
                { id = "counter", kind = "text", width = 1000, height = 24,
                    text = "",
                    style = { text_color = "#BDEBE4", font_size = 16, text_align = "center" } },
                { id = "filter", kind = "text_input", width = 1000, height = 38,
                    placeholder = "Jump to: type part of a location name...",
                    style = { text_color = "#E6FFFB", font_size = 17 },
                    on_change = function(v, value)
                        local needle = (value or ""):lower()
                        if needle == "" then return end
                        for i, loc in ipairs(LOCATIONS) do
                            if loc:find(needle, 1, true) or pretty(loc):lower():find(needle, 1, true) then
                                index = i
                                show(v)
                                break
                            end
                        end
                    end },
                { kind = "row", width = 980, height = 42, gap = 12, children = {
                    { id = "prev", kind = "button", width = 320, height = 42, text = "Previous",
                        style = style, on_click = function(v) step(v, -1) end },
                    { id = "next", kind = "button", width = 320, height = 42, text = "Next",
                        style = style, on_click = function(v) step(v, 1) end },
                } },
                { kind = "row", width = 980, height = 42, gap = 12, children = {
                    { id = "set", kind = "button", width = 300, height = 42, text = "Set as Dojo",
                        style = style, on_click = function(v) apply_current(v) end },
                    { id = "enter", kind = "button", width = 300, height = 42, text = "Enter Dojo",
                        style = style, on_click = function(v)
                            apply_current(v)
                            pending_enter = true
                            if sf2.world.open_scene("map") then
                                view = nil
                            else
                                pending_enter = false
                                sf2.ui.update(v, "status", { text = "Could not navigate - selection saved; re-enter the dojo manually." })
                            end
                        end },
                    { id = "close", kind = "button", width = 220, height = 42, text = "Close",
                        style = style, on_click = function(v) sf2.ui.close(v) view = nil end },
                } },
                { id = "status", kind = "text", width = 1000, height = 24,
                    text = "Previous/Next only previews - Enter Dojo applies and opens the dojo.",
                    style = { text_color = "#BDEBE4", font_size = 15, text_align = "center" } },
            } },
    }
    show(view)
end

sf2.story.on("dojo_button", function(event)
    if not event or event.button ~= button then return end
    if view and sf2.ui.is_open(view) then
        sf2.ui.close(view)
        view = nil
    else
        open_carousel()
    end
end)

sf2.story.on("scene_enter", function(event)
    if pending_enter and event and event.scene == "map" then
        pending_enter = false
        local ok = sf2.world.open_scene("dojo")
        sf2.log.info("Any Dojo: enter-dojo hop open_scene(dojo)=" .. tostring(ok))
    end
end)

sf2.log.info("Any Dojo: loaded carousel (" .. #LOCATIONS .. " locations)")

return {}
