local sf2 = require("sf2")

require("character")

sf2.assets.replace {
    target = "core:ui/users/avatar_masked",
    replacement = sf2.assets.sprite("sprites/sahur_portrait"),
}

local sahur_character = sf2.mod.id .. ":warriors/authored_character"
local sahur_name = sf2.text.get(sf2.mod.id .. ":localization/fighter")
local avatar_applied = false

sf2.story.on("scene_enter", function(event)
    if not event or event.scene == "fight" then return end
    if sf2.profile.character() == sahur_character then
        if avatar_applied then return end
        avatar_applied = true
        sf2.profile.set_avatar { avatar = "avatar_masked", name = sahur_name }
    elseif avatar_applied then
        avatar_applied = false
        sf2.profile.set_avatar { avatar = "avatar_hero" }
    end
end)

sf2.log.info("Tung Tung Tung Sahur " .. sf2.mod.version .. " loaded")
return {}
