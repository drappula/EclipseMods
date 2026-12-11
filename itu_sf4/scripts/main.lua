local sf2 = require("sf2")

require("character")

sf2.assets.replace {
    target = "core:ui/users/avatar_hero",
    replacement = sf2.assets.sprite("sprites/itu_portrait"),
}

if sf2.text and sf2.text.patch and sf2.text.languages and sf2.text.read then
    local name_handle = sf2.text.get(sf2.mod.id .. ":localization/fighter")
    local itu_name = sf2.text.read(name_handle) or sf2.text.read(name_handle, "eng")
    if type(itu_name) ~= "string" or itu_name == "" then
        itu_name = "ITU"
    end
    for _, language in ipairs(sf2.text.languages()) do
        sf2.text.patch {
            target = "core:localization/NAME_SHADOW",
            language = language,
            value = itu_name,
        }
    end
end

sf2.log.info("Itu " .. sf2.mod.version .. " loaded")
return {}
