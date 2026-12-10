local sf2 = require("sf2")
local label = sf2.mod.id .. ":localization/fighter"
local halo_label = sf2.mod.id .. ":localization/fighter_halo"
local no_halo_label = sf2.mod.id .. ":localization/fighter_no_halo"
local display_name = sf2.text.get(label)
local empty = sf2.assets.model("models/empty")
local armor = sf2.items.register {
    category = "armor", id = "imported_body", display_name = display_name,
    icon = sf2.assets.sprite("core:UI/Items/UnknownItems.img_armor_unknown"), model = empty,
    initial_stats = { unarmed_damage = 0, body_defense = 0 },
}
local helm = sf2.items.register {
    category = "helm", id = "imported_head", display_name = display_name,
    icon = sf2.assets.sprite("core:UI/Items/UnknownItems.img_helm_unknown"), model = empty,
    initial_stats = { head_defense = 0 },
}
local function look(id, name_label, skin)
    return {
        id = id, level = 1,
        fighter = "core:warrior-templates/man_kungfu",
        first_name = name_label, last_name = "", voice = "Male",
        avatar = sf2.assets.sprite("sprites/goku_portrait"),
        skeleton = "Skeleton",
        items = { sf2.items.get("core:items/weapon/Fists"), armor, helm },
        body_model = sf2.assets.model("models/body"),
        skin_models = { sf2.assets.model(skin) },
        tactic = "Standard",
    }
end
sf2.battles.register {
    id = "character_registry",
    page = sf2.map.get("core:zones/zone_1"),
    type = "hidden",
    fights = {
        { rounds = 1, opponents = { look("halo", halo_label, "models/skin_halo") } },
        { rounds = 1, opponents = { look("no_halo", no_halo_label, "models/skin_no_halo") } },
    },
}
return {}
