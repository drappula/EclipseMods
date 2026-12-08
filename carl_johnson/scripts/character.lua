local sf2 = require("sf2")

local label = sf2.mod.id .. ":localization/fighter"
local display_name = sf2.text.get(label)
local empty = sf2.assets.model("models/empty")

local armor = sf2.items.register {
    category = "armor",
    id = "imported_body",
    display_name = display_name,
    icon = sf2.assets.sprite("core:UI/Items/UnknownItems.img_armor_unknown"),
    model = empty,
    initial_stats = { unarmed_damage = 0, body_defense = 0 },
}

local helm = sf2.items.register {
    category = "helm",
    id = "imported_head",
    display_name = display_name,
    icon = sf2.assets.sprite("core:UI/Items/UnknownItems.img_helm_unknown"),
    model = empty,
    initial_stats = { head_defense = 0 },
}

sf2.battles.register {
    id = "character_registry",
    page = sf2.map.get("core:zones/zone_1"),
    type = "hidden",
    fights = {{
        rounds = 1,
        opponents = {{
            id = "authored_character",
            level = 1,
            fighter = "core:warrior-templates/man_kungfu",
            first_name = label,
            last_name = "",
            avatar = sf2.assets.sprite("sprites/cj_portrait"),
            voice = "Male",
            skeleton = "Skeleton",
            items = { sf2.items.get("core:items/weapon/Fists"), armor, helm },
            body_model = sf2.assets.model("models/body"),
            skin_models = { sf2.assets.model("models/skin1") },
            tactic = "Standard",
        }},
    }},
}

return {}
