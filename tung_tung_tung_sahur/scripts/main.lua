local sf2 = require("sf2")

require("character")

sf2.assets.replace {
    target = "core:ui/users/avatar_hero",
    replacement = sf2.assets.sprite("sprites/sahur_portrait"),
}

if sf2.text and sf2.text.patch and sf2.text.languages and sf2.text.read then
    local sahur_name_handle = sf2.text.get(sf2.mod.id .. ":localization/fighter")
    local sahur_name = sf2.text.read(sahur_name_handle) or sf2.text.read(sahur_name_handle, "eng")
    if type(sahur_name) == "string" and sahur_name ~= "" then
        for _, language in ipairs(sf2.text.languages()) do
            sf2.text.patch {
                target = "core:localization/NAME_SHADOW",
                language = language,
                value = sahur_name,
            }
        end
    end
end

sf2.log.info("Tung Tung Tung Sahur " .. sf2.mod.version .. " loaded")
return {}
