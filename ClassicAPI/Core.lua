--[[
    - Spell IDs are resolved through GetSpellInfo() to build lowercase names shared by all ranks.
    - StartAttack() isnt a toggle, so no state handling needed.
    - We still hook UseAction().
    - We lowercase spell names for action and macro matching.
]]

local _, class = UnitClass("player")
if ( class == "MAGE" or class == "PRIEST" or class == "WARLOCK" ) then return end

local pairs                     = pairs

local GetMacroInfo              = GetMacroInfo

local spells_by_class           = {
    ---rank 1 IDs
    WARRIOR = {
        78,    ---Heroic Strike
        845,   ---Cleave
        772,   ---Rend
        1715,  ---Hamstring
        7386,  ---Sunder Armor
        12294, ---Mortal Strike
        23881, ---Bloodthirst
        1680,  ---Whirlwind
        5308,  ---Execute
        7384,  ---Overpower
        6572,  ---Revenge
        1464,  ---Slam
        23922, ---Shield Slam
        72,    ---Shield Bash
        6552,  ---Pummel
        6343,  ---Thunder Clap
        694,   ---Mocking Blow
        676,   ---Disarm
        12809, ---Concussion Blow
        355,   ---Taunt
        100,   ---Charge
        20252, ---Intercept
    },
    ROGUE = {
        1752,  ---Sinister Strike
        53,    ---Backstab
        2098,  ---Eviscerate
        16511, ---Hemorrhage
        1766,  ---Kick
        14278, ---Ghostly Strike
        14251, ---Riposte
        1943,  ---Rupture
        408,   ---Kidney Shot
        8647,  ---Expose Armor
        1966,  ---Feint
    },
    PALADIN = {
        20271, ---Judgement
        853,   ---Hammer of Justice
    },
    SHAMAN = {
        17364, ---Stormstrike
        8042,  ---Earth Shock
        8050,  ---Flame Shock
        8056,  ---Frost Shock
    },
    DRUID = {
        1082,  ---Claw
        1822,  ---Rake
        5221,  ---Shred
        6807,  ---Maul
        779,   ---Swipe
        1079,  ---Rip
        22568, ---Ferocious Bite
        5211,  ---Bash
        16979, ---Feral Charge
        6795,  ---Growl
    },
    HUNTER = {
        2973,  ---Raptor Strike
        1495,  ---Mongoose Bite
        2974,  ---Wing Clip
        19306, ---Counterattack
    },
}

local pretty_addon_name         = "Hook: |cFFFFD100StartMelee|r:"
local class_spells              = spells_by_class[class]
local is_attack_spell           = {}

---Enable macro support by default
HookStartMelee_Config 			= true

---Build lowercase spell-name keys so all ranks share the same lookup entry
for _, spell_id in ipairs(class_spells) do
    is_attack_spell[GetSpellInfo(spell_id):lower()] = true
end

---Check whether macro text contains an attack spell
local function is_attack_macro(macro_slot)
    local _, _, body = GetMacroInfo(macro_slot)
    body = body:lower()

    for spell_name in pairs(is_attack_spell) do
        if body:find(spell_name, 1, true) then
            return true
        end
    end
end

---Hook
hooksecurefunc("UseAction", function(action_slot)
    local action_type, action_id = GetActionInfo(action_slot)
    if action_type == "spell" and is_attack_spell[GetSpellInfo(action_id):lower()] then
        StartAttack()
    elseif action_type == "macro" and HookStartMelee_Config and is_attack_macro(action_id) then
        StartAttack()
    end
end)

---Toggle macro support
SLASH_HOOKSTARTMELEE1 = "/hsm"
---@diagnostic disable-next-line: duplicate-set-field
SlashCmdList["HOOKSTARTMELEE"] = function(message)
    if message:lower() == "list" then
        local spell_names = {}
        for index, spell_id in ipairs(class_spells) do
            spell_names[index] = GetSpellInfo(spell_id)
        end
        print(pretty_addon_name .. " Supported abilities: " .. table.concat(spell_names, ", "))
        return
    elseif message:lower() == "macro" then
        HookStartMelee_Config = not HookStartMelee_Config
        local state = HookStartMelee_Config and "|cFF00FF00ON|r" or "|cFFFF0000OFF|r"
        print(pretty_addon_name .. " Macro support: " .. state)
        return
    end

    print(pretty_addon_name .. " /hsm macro - Toggle macro recognition.")
    print(pretty_addon_name .. " /hsm list - List recognized abilities.")
end

print(pretty_addon_name .. " loaded. Type /hsm for help.")
