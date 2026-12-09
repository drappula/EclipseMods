local sf2 = require("sf2")
local label = sf2.mod.id .. ":localization/fighter"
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
sf2.battles.register {
    id = "character_registry",
    page = sf2.map.get("core:zones/zone_1"),
    type = "hidden",
    fights = {{
        rounds = 1,
        opponents = {{
            id = "authored_character", level = 1,
            fighter = "core:warrior-templates/man_kungfu",
            first_name = label, last_name = "", voice = "Male",
            avatar = sf2.assets.sprite("sprites/sahur_portrait"),
            skeleton = "Skeleton",
            items = { sf2.items.get("core:items/weapon/Fists"), armor, helm },
            body_model = sf2.assets.model("models/body"),
            skin_models = { sf2.assets.model("models/skin1") },
            tactic = "Standard",
        }},
    }},
}

local walk_start_stance = sf2.moves.register {
    id = "walk_start_stance",
    animation = sf2.assets.binary("animations/walk_intro"),
    inherit = { "StageStance", "Stance" },
    events = { { round_stage = "start_stance" } },
    ends_stage = true,
    face = "enemy",
    last_sample = 167,
    frames_per_sample = 1,
    priority = 200,
    no_wall_repulsion = true,
    align = {
        axes = { "x", "z" },
        pivot = { node = "right_heel" },
        position = { pivot = "self", x = -499 },
    },
    when = {
        player_number = 1,
        stage = "start_stance",
    },
    only_for = {
        screen = "fight",
        rig = "Skeleton",
    },
    windows = {
        uninterruptible = true,
    },
}
return {}
