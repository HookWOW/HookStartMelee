--[[
    - Differences to modern WoW API:
    - GetActionInfo() is missing -> read the spell name from tooltip (needs localizations).
    - hooksecurefunc() is missing -> use monkey patch.
    - StartAttack() is missing -> use AttackTarget() (it toggles, so need state tracking).
    - We must lowercase the spell names for macro matching, because macros are CASE-INSENSITIVE!
]]

local pretty_addon_name = "Hook: |cFFFFD100StartMelee|r:"

local locale = GetLocale()
if ( locale ~= "deDE" and locale ~= "frFR" and locale ~= "esES" and locale ~= "enUS" ) then
    DEFAULT_CHAT_FRAME:AddMessage(pretty_addon_name .. " |cFFFF0000Warning:|r Unsupported locale: " .. locale)
    return
end

local _, class = UnitClass("player")
if ( class == "MAGE" or class == "PRIEST" or class == "WARLOCK" ) then return end

local pairs                     = pairs
local strlower                  = string.lower
local strfind                   = string.find

local WorldFrame                = WorldFrame
local GetMacroInfo              = GetMacroInfo
local AttackTarget              = AttackTarget
local GetActionText             = GetActionText
local GetMacroIndexByName       = GetMacroIndexByName

local spells_by_class           = {
    ---Untested AI generated localizations as of 29/12/2026
    WARRIOR = {
        enUS = { "Heroic Strike", "Cleave", "Rend", "Hamstring", "Sunder Armor", "Mortal Strike", "Bloodthirst", "Whirlwind", "Execute", "Overpower", "Revenge", "Slam", "Shield Slam", "Shield Bash", "Pummel", "Thunder Clap", "Mocking Blow", "Disarm", "Concussion Blow", "Taunt", "Charge", "Intercept" },
        deDE = { "Heldenhafter Stoß", "Spalten", "Verwunden", "Kniesehne", "Rüstung zerreißen", "Tödlicher Stoß", "Blutdurst", "Wirbelwind", "Hinrichten", "Überwältigen", "Rache", "Zerschmettern", "Schildschlag", "Schildhieb", "Zuschlagen", "Donnerknall", "Spöttischer Schlag", "Entwaffnen", "Erschütternder Schlag", "Spott", "Sturmangriff", "Abfangen" },
        frFR = { "Frappe héroïque", "Enchaînement", "Pourfendre", "Brise-genou", "Fracasser armure", "Frappe mortelle", "Sanguinaire", "Tourbillon", "Exécution", "Fulgurance", "Vengeance", "Heurtoir", "Heurt de bouclier", "Coup de bouclier", "Volée de coups", "Coup de tonnerre", "Coup railleur", "Désarmement", "Bourrasque", "Provocation", "Charge", "Interception" },
        esES = { "Golpe heroico", "Rajar", "Desgarrar", "Seccionar", "Hender armadura", "Golpe mortal", "Sed de sangre", "Huracán", "Ejecutar", "Abrumar", "Revancha", "Embate", "Embate con escudo", "Azote de escudo", "Zurrar", "Trueno", "Golpe burlón", "Desarmar", "Golpe conmocionador", "Provocar", "Cargar", "Interceptar" },
    },
    ROGUE = {
        enUS = { "Sinister Strike", "Backstab", "Eviscerate", "Hemorrhage", "Kick", "Ghostly Strike", "Riposte", "Rupture", "Kidney Shot", "Expose Armor", "Feint" },
        deDE = { "Finsterer Stoß", "Meucheln", "Ausweiden", "Blutsturz", "Tritt", "Geisterhafter Stoß", "Riposte", "Blutung", "Nierenhieb", "Rüstung schwächen", "Finte" },
        frFR = { "Attaque pernicieuse", "Attaque sournoise", "Eviscération", "Hémorragie", "Coup de pied", "Frappe fantomatique", "Riposte", "Rupture", "Aiguillon perfide", "Exposer l'armure", "Feinte" },
        esES = { "Golpe siniestro", "Puñalada", "Eviscerar", "Hemorragia", "Patada", "Golpe fantasmal", "Estocada", "Ruptura", "Golpe en los riñones", "Golpe a los riñones", "Exponer armadura", "Amago" },
    },
    PALADIN = {
        enUS = { "Judgement", "Hammer of Justice" },
        deDE = { "Richturteil", "Hammer der Gerechtigkeit" },
        frFR = { "Jugement", "Marteau de la justice" },
        esES = { "Sentencia", "Martillo de justicia" },
    },
    SHAMAN = {
        enUS = { "Stormstrike", "Earth Shock", "Flame Shock", "Frost Shock" },
        deDE = { "Sturmschlag", "Erdschock", "Flammenschock", "Frostschock" },
        frFR = { "Frappe-tempête", "Horion de terre", "Horion de flammes", "Horion de givre" },
        esES = { "Golpe de tormenta", "Choque de tierra", "Choque de llamas", "Choque de Escarcha" },
    },
    DRUID = {
        enUS = { "Claw", "Rake", "Shred", "Maul", "Swipe", "Rip", "Ferocious Bite", "Bash", "Feral Charge", "Growl" },
        deDE = { "Klaue", "Krallenhieb", "Schreddern", "Zermalmen", "Prankenhieb", "Zerfetzen", "Wilder Biss", "Hieb", "Wilde Attacke", "Knurren" },
        frFR = { "Griffe", "Griffure", "Lambeau", "Mutiler", "Balayage", "Déchirure", "Morsure féroce", "Sonner", "Charge farouche", "Grondement" },
        esES = { "Zarpa", "Arañazo", "Triturar", "Magullar", "Flagelo", "Destripar", "Mordedura feroz", "Azote", "Carga feral", "Bramido" },
    },
    HUNTER = {
        enUS = { "Raptor Strike", "Mongoose Bite", "Wing Clip", "Counterattack" },
        deDE = { "Raptorstoß", "Mungobiss", "Zurechtstutzen", "Gegenangriff" },
        frFR = { "Attaque du raptor", "Morsure de la mangouste", "Coupure d'ailes", "Contre-attaque" },
        esES = { "Golpe de raptor", "Mordedura de mangosta", "Cortar alas", "Contraataque" },
    },
}

local FALLBACK_LOCALE           = "enUS"

local is_attack_spell           = {}
local class_spells_by_locale    = spells_by_class[class]
local tracker                   = CreateFrame("Frame")
local scanner                   = CreateFrame("GameTooltip", "HookStartMeleeTooltipScanner", nil, "GameTooltipTemplate")
local is_attacking              = false

---Enable macro support by default
HookStartMelee_Config           = true

---Map original spell names to lowercase values for tooltip and macro matching
for _, name in ipairs(class_spells_by_locale[locale] or class_spells_by_locale[FALLBACK_LOCALE]) do
    is_attack_spell[name] = strlower(name)
end

---Check whether macro text contains an attack spell
local function is_attack_macro(macro_name)
    local _, _, body = GetMacroInfo(GetMacroIndexByName(macro_name))
    body = strlower(body)

    for _, name in pairs(is_attack_spell) do
        if strfind(body, name, 1, true) then
            return true
        end
    end
end

---Check whether an action slot should start auto attack
local function is_attack_action(action_slot)
    local macro_name = GetActionText(action_slot)
    if macro_name then
        return HookStartMelee_Config and is_attack_macro(macro_name)
    end

    scanner:SetOwner(WorldFrame, "ANCHOR_NONE")
    scanner:SetAction(action_slot)
    ---@diagnostic disable-next-line: undefined-global
    return is_attack_spell[HookStartMeleeTooltipScannerTextLeft1:GetText()] ~= nil
end

---Hook UseAction
local original_UseAction = UseAction
function UseAction(action_slot, check_cursor, on_self)
    original_UseAction(action_slot, check_cursor, on_self)

    if not is_attacking and is_attack_action(action_slot) then
        AttackTarget()
    end
end

---Track combat state
tracker:RegisterEvent("PLAYER_ENTER_COMBAT")
tracker:RegisterEvent("PLAYER_LEAVE_COMBAT")
tracker:SetScript("OnEvent", function()
    is_attacking = event == "PLAYER_ENTER_COMBAT"
end)

---Toggle macro support
SLASH_HOOKSTARTMELEE1 = "/hsm"
---@diagnostic disable-next-line: duplicate-set-field
SlashCmdList["HOOKSTARTMELEE"] = function(message)
    if strlower(message) == "list" then
        local available_spells = class_spells_by_locale[locale] or class_spells_by_locale[FALLBACK_LOCALE]
        DEFAULT_CHAT_FRAME:AddMessage(pretty_addon_name .. " Supported abilities: " .. table.concat(available_spells, ", "))
        return
    elseif strlower(message) == "macro" then
        HookStartMelee_Config = not HookStartMelee_Config
        local state = HookStartMelee_Config and "|cFF00FF00ON|r" or "|cFFFF0000OFF|r"
        DEFAULT_CHAT_FRAME:AddMessage(pretty_addon_name .. " Macro support: " .. state)
        return
    end

    DEFAULT_CHAT_FRAME:AddMessage(pretty_addon_name .. " /hsm macro - Toggle macro recognition.")
    DEFAULT_CHAT_FRAME:AddMessage(pretty_addon_name .. " /hsm list - List recognized abilities.")
end

DEFAULT_CHAT_FRAME:AddMessage(pretty_addon_name .. " loaded. Type /hsm for help.")
