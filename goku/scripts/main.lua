local sf2 = require("sf2")

require("character")

sf2.assets.replace {
    target = "core:ui/users/avatar_hero",
    replacement = sf2.assets.sprite("sprites/goku_portrait"),
}

if sf2.text and sf2.text.patch and sf2.text.languages and sf2.text.read then
    local goku_name_handle = sf2.text.get(sf2.mod.id .. ":localization/fighter")
    local goku_name = sf2.text.read(goku_name_handle) or sf2.text.read(goku_name_handle, "eng")
    local langs = sf2.text.languages()
    sf2.log.info("name read=" .. tostring(goku_name) .. " langs=" .. tostring(#langs) .. " portrait=" .. tostring(sf2.assets.sprite("sprites/goku_portrait")))
    if type(goku_name) ~= "string" or goku_name == "" then
        goku_name = "GOKU"
    end
    for _, language in ipairs(langs) do
        sf2.text.patch {
            target = "core:localization/NAME_SHADOW",
            language = language,
            value = goku_name,
        }
    end
end

sf2.log.info("Goku " .. sf2.mod.version .. " loaded")
return {}
