local sf2 = require("sf2")

if not (sf2.profile and sf2.profile.set_avatar) then return {} end

local shadow_name = sf2.text and sf2.text.get and sf2.text.get("core:localization/NAME_SHADOW") or nil
local reset_done = false

sf2.story.on("session", function()
    reset_done = false
end)

sf2.story.on("scene_enter", function(event)
    if reset_done or not event or event.scene == "fight" then return end
    reset_done = true
    if shadow_name ~= nil then
        sf2.profile.set_avatar { avatar = "avatar_hero", name = shadow_name }
    else
        sf2.profile.set_avatar { avatar = "avatar_hero" }
    end
    sf2.log.info("Reset Avatar: restored default Shadow avatar and name")
end)

return {}
