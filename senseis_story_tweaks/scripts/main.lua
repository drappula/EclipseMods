local sf2 = require("sf2")

if not (sf2.settings and sf2.settings.toggle and sf2.settings.get
    and sf2.battles and sf2.battles.patch and sf2.battles.register and sf2.battles.on_prepare
    and sf2.modes and sf2.modes.register
    and sf2.items and sf2.items.get and sf2.perks and sf2.perks.get
    and sf2.fighters and sf2.fighters.get
    and sf2.assets and sf2.assets.sprite
    and sf2.map and sf2.map.get and sf2.map.reveal
    and sf2.story and sf2.story.on and sf2.profile and sf2.profile.fight
    and sf2.text and sf2.text.get) then
    return {}
end

local equipped_weapon = sf2.settings.toggle {
    id = "equipped_weapon",
    label = sf2.text.get("setting.equipped_weapon.label"),
    description = sf2.text.get("setting.equipped_weapon.description"),
    default = true,
    restart = true,
}
local USE_EQUIPPED = sf2.settings.get(equipped_weapon) == true
local use_equipped_armor = sf2.settings.toggle {
    id = "use_equipped_armor",
    label = sf2.text.get("setting.use_equipped_armor.label"),
    description = sf2.text.get("setting.use_equipped_armor.description"),
    default = true,
    restart = true,
}
local USE_EQUIPPED_ARMOR = sf2.settings.get(use_equipped_armor) == true
local use_magic_ranged = sf2.settings.toggle {
    id = "use_magic_ranged",
    label = sf2.text.get("setting.use_magic_ranged.label"),
    description = sf2.text.get("setting.use_magic_ranged.description"),
    default = true,
    restart = true,
}
local USE_MAGIC_RANGED = sf2.settings.get(use_magic_ranged) == true
local use_weapon_enchantments = sf2.settings.toggle {
    id = "use_weapon_enchantments",
    label = sf2.text.get("setting.use_weapon_enchantments.label"),
    description = sf2.text.get("setting.use_weapon_enchantments.description"),
    default = true,
    restart = true,
}
local USE_ENCHANTMENTS = sf2.settings.get(use_weapon_enchantments) == true
local use_armor_enchants = sf2.settings.toggle {
    id = "use_armor_enchants",
    label = sf2.text.get("setting.use_armor_enchants.label"),
    description = sf2.text.get("setting.use_armor_enchants.description"),
    default = true,
    restart = true,
}
local USE_ARMOR_ENCHANTS = sf2.settings.get(use_armor_enchants) == true


local ABILITY_KEYS = {
    "shadow_cloak", "hermit_storm", "earthquake", "wasp_fly", "teleportation",
    "assistants", "rat_wave", "war_whirl", "fear_ray", "lightning_chain",
    "power_field", "grasp_of_darkness",
}
local abilities = {}
for _, key in ipairs(ABILITY_KEYS) do
    abilities[("de128:perks/" .. key):lower()] = true
end
local ARCANE = ("core:perks/PERK_ARCANE_MARTIAL_ART_SET_NEO_WANDERER"):lower()
local NEO_SET = {
    "core:items/weapon/WEAPON_C1_Z4_NEO_WANDERER",
    "core:items/armor/ARMOR_C1_Z4_NEO_WANDERER",
    "core:items/helm/HELM_C1_Z4_NEO_WANDERER",
    "core:items/ranged/RANGED_C1_Z4_NEO_WANDERER",
    "core:items/magic/MAGIC_C1_Z4_NEO_WANDERER",
}
for index, item in ipairs(NEO_SET) do NEO_SET[index] = item:lower() end

local function raid_charge_available()
    if not (sf2.profile and sf2.profile.equipment) then return false end
    local worn = {}
    for _, record in ipairs(sf2.profile.equipment()) do
        if record.owned then
            if record.item then worn[record.item:lower()] = true end
            if record.enchantments then
                for _, perk in ipairs(record.enchantments) do
                    if abilities[perk:lower()] then return true end
                    if record.type == "Weapon" and perk:lower() == ARCANE then return true end
                end
            end
        end
    end
    for _, item in ipairs(NEO_SET) do
        if not worn[item] then return false end
    end
    return true
end

local raid_charge_rule = {
    kind = "behavior", target = "player",
    behavior = {
        on_round_begin = function(_, fighter)
            fighter:set_control_blocked("raid_charge", not raid_charge_available())
        end,
    },
}

local strip_behavior = {
    parameters = { weapon = 0, armor = 0 },
    on_round_begin = function(params, fighter)
        if not (sf2.profile and sf2.profile.equipment) then return end
        for _, record in ipairs(sf2.profile.equipment()) do
            if record.owned and record.enchantments then
                local strip = (record.type == "Weapon" and params.weapon == 1)
                    or ((record.type == "Armor" or record.type == "Helm") and params.armor == 1)
                if strip then
                    for _, perk in ipairs(record.enchantments) do
                        fighter:set_perk_disabled(perk, true)
                    end
                end
            end
        end
    end,
}
local function strip_rule(weapon, armor)
    if not weapon and not armor then return nil end
    return {
        kind = "behavior", target = "player", behavior = strip_behavior,
        parameters = { weapon = weapon and 1 or 0, armor = armor and 1 or 0 },
    }
end
local ORIGINALS_STRIP = strip_rule(true, true)

local function equip(kind, name)
    return { kind = "equip_item", item = sf2.items.get("core:items/" .. kind .. "/" .. name), target = "player" }
end

local NO_MAGIC = equip("magic", "NoMagic")
local ARMOR = equip("armor", "ARMOR_FOREIGN")
local HELM = equip("helm", "HELM_LIGHT")
local WEAPON = equip("weapon", "WEAPON_NINJA_SWORD")
local NO_RANGED = equip("ranged", "NoRanged")
local RANGED = equip("ranged", "RANGED_SHURIKENS")
local ANTI_SHOCK = { kind = "perk", perk = sf2.perks.get("core:perks/PERK_ANTI_SHOCK"), target = "opponent" }
local AVATAR = { kind = "avatar", name = "character_sensei_young", target = "player" }
local NAME_RULE = { kind = "name", name = "characterSensei", target = "player" }
local RONIN_PLAYER = { kind = "attributes", mode = "eclipse", target = "player", values = { DamageFactor = -4000 } }
local RONIN_ENEMY = { kind = "attributes", mode = "eclipse", target = "opponent", values = { DamageFactor = 4000 } }

local function rules_for(act, protected, ronin, include_weapon, include_magic_ranged, strip, include_armor)
    local rules = {}
    if include_magic_ranged then rules[#rules + 1] = NO_MAGIC end
    if include_armor then rules[#rules + 1] = ARMOR end
    rules[#rules + 1] = HELM
    if include_weapon then rules[#rules + 1] = WEAPON end
    if include_magic_ranged then rules[#rules + 1] = act == 1 and NO_RANGED or RANGED end
    if protected then rules[#rules + 1] = ANTI_SHOCK end
    rules[#rules + 1] = AVATAR
    rules[#rules + 1] = NAME_RULE
    rules[#rules + 1] = raid_charge_rule
    if ronin then
        rules[#rules + 1] = RONIN_PLAYER
        rules[#rules + 1] = RONIN_ENEMY
    end
    if strip then rules[#rules + 1] = strip end
    return rules
end

if USE_EQUIPPED or USE_EQUIPPED_ARMOR then
    for act = 1, 6 do
        local count = act == 6 and 2 or 3
        for fight = 1, count do
            sf2.battles.patch {
                fight = "de128:fights/sensei_act_" .. act .. "_normal_" .. fight,
                rules = rules_for(act, act == 6 or fight == 3, act == 2 and fight == 2, not USE_EQUIPPED, true, ORIGINALS_STRIP, not USE_EQUIPPED_ARMOR),
            }
        end
        sf2.battles.patch {
            fight = "de128:fights/sensei_act_" .. act .. "_eclipse_1",
            rules = rules_for(act, act >= 2, false, not USE_EQUIPPED, true, ORIGINALS_STRIP, not USE_EQUIPPED_ARMOR),
        }
    end
else
    for act = 1, 6 do
        local count = act == 6 and 2 or 3
        for fight = 1, count do
            sf2.battles.patch {
                fight = "de128:fights/sensei_act_" .. act .. "_normal_" .. fight,
                append_rules = { ORIGINALS_STRIP },
            }
        end
        sf2.battles.patch {
            fight = "de128:fights/sensei_act_" .. act .. "_eclipse_1",
            append_rules = { ORIGINALS_STRIP },
        }
    end
end

local OWNED_PORTRAITS = {
    boss_hermit_young = true, boss_butcher_young = true, boss_wasp_young = true,
    boss_widow_young = true, boss_shogun_young = true, character_pirate = true,
    character_sensei = true,
}
local function avatar(name)
    if OWNED_PORTRAITS[name] then return sf2.assets.sprite("core:de128/sprites/sensei/" .. name) end
    return name
end
local function preview(name)
    if name:find("^act%d$") then return sf2.assets.sprite("core:de128/sprites/sensei/" .. name) end
    return name
end

local DEFAULT_FIGHTER = sf2.fighters.get("core:warrior-templates/default")
local function item(path) return sf2.items.get("core:items/" .. path) end
local function attrs() return { WeaponDamage = 10, UnarmedDamage = 0, BodyDefense = 8, HeadDefense = 2 } end
local function align(shift)
    return { { factor = 1, shift = shift, priority = 1 }, { factor = 1, shift = shift, priority = 1 } }
end
local function ench(name, fields)
    local entry = { perk = sf2.perks.get("core:perks/" .. name) }
    if fields then for key, value in pairs(fields) do entry[key] = value end end
    return entry
end

local function guard(id, voice, avatar_name, first_name, item_paths, with_attributes, shift)
    local items = {}
    for _, path in ipairs(item_paths) do items[#items + 1] = item(path) end
    return {
        id = "replay_" .. id, fighter = DEFAULT_FIGHTER, voice = voice, tactic = "Standard",
        first_name = first_name, avatar = avatar(avatar_name), items = items, perks = {},
        attributes = with_attributes and attrs() or nil,
        attribute_alignments = align(shift or 6),
    }
end

local function boss(id, fighter, tactic, first_name, avatar_name, ranged_path, perks)
    return {
        id = "replay_" .. id, fighter = fighter, tactic = tactic, first_name = first_name,
        avatar = avatar(avatar_name), attributes = attrs(), items = { item(ranged_path) },
        perks = perks, attribute_alignments = align(6),
    }
end

local prince_perks = {
    ench("PERK_ITEM_SPECIAL_LIFESTEAL_WEAPON", { aspect = 100000, chance = 0.25 }),
    ench("PERK_ITEM_SPECIAL_LIFESTEAL_RANGED", { aspect = 100000, chance = 0.25 }),
    ench("PERK_ITEM_SPECIAL_MAGIC_PAIN_RECHARGE_ARMOR", { aspect = 100000, chance = 0.25 }),
    ench("PERK_ITEM_SPECIAL_MAGIC_PAIN_RECHARGE_HELM", { aspect = 100000, chance = 0.25 }),
}
local prince_items = {
    item("armor/ARMOR_SUPER_CLOAK"), item("weapon/WEAPON_KEEN_KATANA"), item("helm/HELM_CLOSED"),
    sf2.items.get("de128:items/magic/minor_charge_of_darkness"),
}
local prince = {
    id = "replay_sensei_act_6_guard_2_normal", fighter = DEFAULT_FIGHTER, voice = "Male",
    tactic = "Standard", first_name = "NAME_PRINCE_EVIL", avatar = avatar("character_prince_evil"),
    items = prince_items, perks = prince_perks, attributes = attrs(),
    attribute_alignments = align(8),
}

local ACT_OPPONENTS = {
    {
        guard("sensei_act_1_guard_1_normal", "Female", "character_savage", "character_Savage",
            { "weapon/WEAPON_TRIANGLE_KNIVES", "armor/ARMOR_WOMAN_GREEN", "helm/HEAD_KENJI" }, true),
        guard("sensei_act_1_guard_2_normal", "Male", "character_philosopher", "character_Philosopher",
            { "armor/ARMOR_OLD_LEATHER", "weapon/WEAPON_KNUCKLES", "helm/HELM_GREEN_MASK" }, true),
        boss("sensei_act_one_lynx", "core:warrior-templates/lynx_claws", "Lynx_Ranged", "BOSS_LYNX",
            "boss_lynx_young", "ranged/RANGED_SHURIKENS", {
                ench("PERK_ITEM_SPECIAL_TIME_BOMB_WEAPON", { aspect = 100000, chance_factor = 2.69 }),
                ench("PERK_ITEM_SPECIAL_TIME_BOMB_RANGED", { aspect = 100000, chance_factor = 2.69 }),
                ench("PERK_ITEM_SPECIAL_INTOXICATION_WEAPON", { aspect = 100000, chance_factor = 2.75 }),
                ench("PERK_ITEM_SPECIAL_INTOXICATION_RANGED", { aspect = 100000, chance_factor = 2.75 }),
            }),
    },
    {
        guard("sensei_act_2_guard_1_normal", "Female", "character_asian", "character_Asian",
            { "weapon/WEAPON_SUPER_FANS", "armor/BODY_WOMAN", "helm/HEAD_NIGHT" }, false),
        guard("sensei_act_2_guard_2_normal", "Male", "character_ronin", "character_Ronin",
            { "weapon/WEAPON_NINJA_SWORD", "armor/ARMOR_ROBE", "helm/HELM_CONICAL_HAT" }, true),
        boss("sensei_act_2_boss_normal", "core:warrior-templates/hermit_swords", "Lynx_Ranged", "BOSS_HERMIT",
            "boss_hermit_young", "ranged/RANGED_NEEDLE", {
                ench("PERK_HERMITSTORM", { frames = 300 }),
                ench("PERK_ITEM_SPECIAL_MAGIC_PAIN_RECHARGE_ARMOR", { aspect = 100000, chance = 0.42 }),
                ench("PERK_ITEM_SPECIAL_MAGIC_PAIN_RECHARGE_HELM", { aspect = 100000, chance = 0.42 }),
                ench("PERK_ITEM_SPECIAL_ENFEEBLE_WEAPON", { aspect = 100000, chance = 0.26 }),
                ench("PERK_ITEM_SPECIAL_ENFEEBLE_RANGED", { aspect = 100000, chance = 0.26 }),
            }),
    },
    {
        guard("sensei_act_3_guard_1_normal", "Female", "character_sadist", "character_Sadist",
            { "weapon/WEAPON_SICKLES", "armor/BODY_WOMAN", "helm/HELM_SPIKE" }, false),
        guard("sensei_act_3_guard_2_normal", "Male", "character_fanatic", "character_Fanatic",
            { "weapon/WEAPON_MACHETE", "armor/ARMOR_STRONG_BARBARIAN", "helm/HELM_LEGIONER" }, true),
        boss("sensei_act_3_boss_normal", "core:warrior-templates/butcher_backswords", "Standard", "BOSS_BUTCHER",
            "boss_butcher_young", "ranged/RANGED_CHAKRAM", {
                ench("PERK_ITEM_SPECIAL_FRENZY_DEFENSE_ARMOR", { aspect = 100000, chance = 0.21 }),
                ench("PERK_ITEM_SPECIAL_FRENZY_DEFENSE_HELM", { aspect = 100000, chance = 0.21 }),
                ench("PERK_ITEM_SPECIAL_BLEEDING_WEAPON", { aspect = 100000, chance_factor = 2.06 }),
                ench("PERK_ITEM_SPECIAL_BLEEDING_RANGED", { aspect = 100000, chance_factor = 2.06 }),
            }),
    },
    {
        guard("sensei_act_4_guard_1_normal", "Male", "character_pirate", "character_Pirate",
            { "weapon/WEAPON_CHINESE_SABERS", "helm/HELM_MANTIS", "armor/ARMOR_ROBE" }, false),
        guard("sensei_act_4_guard_2_normal", "Female", "character_indean", "character_Indean",
            { "weapon/WEAPON_KUSARIGAMA", "armor/ARMOR_WOMAN_BARBARIAN", "helm/HEAD_KENJI" }, true),
        boss("sensei_act_4_boss_normal", "core:warrior-templates/wasp_naginata", "Standard", "BOSS_WASP",
            "boss_wasp_young", "ranged/RANGED_SHURIKEN_OF_DARKNESS", {
                ench("PERK_ITEM_SPECIAL_DAMAGE_RETURN_ARMOR", { aspect = 100000, chance = 0.2 }),
                ench("PERK_ITEM_SPECIAL_DAMAGE_RETURN_HELM", { aspect = 100000, chance = 0.2 }),
                ench("PERK_ITEM_SPECIAL_PRECISION_WEAPON", { aspect = 100000, chance = 0.167 }),
                ench("PERK_ITEM_SPECIAL_PRECISION_RANGED", { aspect = 100000, chance = 0.167 }),
            }),
    },
    {
        guard("sensei_act_5_guard_1_normal", "Female", "character_sister", "character_Sister",
            { "weapon/WEAPON_YARI", "armor/BODY_WOMAN", "helm/HELM_ASSASSIN" }, false),
        guard("sensei_act_5_guard_2_normal", "Male", "character_blind", "character_Blind",
            { "weapon/WEAPON_DADAO", "armor/ARMOR_MANTLE_OF_NIGHT", "helm/Head" }, true),
        boss("sensei_act_5_boss_normal", "core:warrior-templates/huntress_fan", "Standard", "BOSS_HUNTRESS",
            "boss_widow_young", "ranged/RANGED_ASSASSINS_DAGGER", {
                ench("PERK_ITEM_SPECIAL_REGENERATION_ARMOR", { aspect = 100000, chance_factor = 1.375 }),
                ench("PERK_ITEM_SPECIAL_REGENERATION_HELM", { aspect = 100000, chance_factor = 1.375 }),
                ench("PERK_ITEM_SPECIAL_LIFESTEAL_WEAPON", { aspect = 100000, chance = 0.25 }),
                ench("PERK_ITEM_SPECIAL_LIFESTEAL_RANGED", { aspect = 100000, chance = 0.25 }),
            }),
    },
    {
        boss("sensei_act_6_boss_normal", "core:warrior-templates/shogun_katana", "Standard", "NAME_SHOGUN",
            "boss_shogun_young", "ranged/RANGED_CHAKRAM_OF_MASTER", {
                ench("PERK_ITEM_SPECIAL_DAMAGE_ABSORPTION_HEAD_HELM", { aspect = 100000, chance = 0.33 }),
                ench("PERK_ITEM_SPECIAL_DAMAGE_ABSORPTION_BODY_ARMOR", { aspect = 100000, chance = 0.33 }),
                ench("PERK_ITEM_SPECIAL_OVERHEAT_WEAPON", { aspect = 100000, chance_factor = 4.16 }),
                ench("PERK_ITEM_SPECIAL_OVERHEAT_RANGED", { aspect = 100000, chance_factor = 4.16 }),
            }),
        prince,
    },
}

local PLACES = {
    { x = 190, y = -115, location = "core:locations/statue", preview = "act1", music = "fight34_halls_of_the_dead_heroes" },
    { x = 265, y = -85, location = "core:locations/stone_dragon", preview = "act2", music = "the_stone_dragon" },
    { x = -345, y = 90, location = "core:locations/village", preview = "act3", music = "fight6_sparring" },
    { x = -340, y = 90, location = "core:locations/ships", preview = "act4", music = "fight14_ship_battle" },
    { x = -360, y = 125, location = "core:locations/flooded_village", preview = "act5", music = "fight38_sakura_forest" },
    { x = -340, y = 70, location = "core:locations/magic_rocks", preview = "act6", music = "fight28_flying_rocks" },
}

local replay_battles = {}
local final_fights = {}
for act = 1, 6 do
    local fights = {}
    for index, opponent in ipairs(ACT_OPPONENTS[act]) do
        fights[index] = {
            opponents = { opponent }, rounds = 2, round_time = 150,
            rules = rules_for(act, act == 6 or index == 3, act == 2 and index == 2, not USE_EQUIPPED, not USE_MAGIC_RANGED, strip_rule(not USE_ENCHANTMENTS, not USE_ARMOR_ENCHANTS), not USE_EQUIPPED_ARMOR),
        }
    end
    local place = PLACES[act]
    local battle = sf2.battles.register {
        id = "replay_act_" .. act, page = sf2.map.get("core:zones/zone_" .. act), type = "story",
        x = place.x, y = place.y, location = place.location,
        preview = preview(place.preview), music = place.music, icon = "sensei",
        alias = sf2.text.get("battle.replay_act" .. act .. ".title"),
        title = sf2.text.get("battle.replay_act" .. act .. ".title"),
        description = sf2.text.get("battle.replay_act" .. act .. ".description"),
        fights = fights,
    }
    replay_battles[act] = battle
    final_fights[act] = "de128:fights/sensei_act_" .. act .. "_normal_" .. (act == 6 and 2 or 3)
    sf2.modes.register { id = "replay_act_" .. act, fights = battle.fights, repeatable = true }
end

sf2.battles.on_prepare(function(fight)
    local act, index = tostring(fight.id):match("^senseis_story_tweaks:battles/replay_act_(%d+)|(%d+)$")
    if not act then return nil end
    local shift = (act == "6" and index == "2") and 8 or 6
    return { strength = 2 ^ (-2 * shift / 10) }
end)

local revealed = {}
sf2.story.on("scene_enter", function(event)
    if not event or event.scene ~= "map" then return end
    for act = 1, 6 do
        if not revealed[act] and replay_battles[act]
            and sf2.profile.fight(final_fights[act]).wins >= 1 then
            if sf2.map.reveal { battle = replay_battles[act], locked = false } then
                revealed[act] = true
            end
        end
    end
end)

sf2.log.info("Sensei's Story Tweaks: equipped weapon "
    .. (USE_EQUIPPED and "on" or "off")
    .. ", equipped armor " .. (USE_EQUIPPED_ARMOR and "on" or "off")
    .. "; registered 6 replay battles")

return {}
